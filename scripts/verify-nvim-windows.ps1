#Requires -Version 5.1
<#
.SYNOPSIS
    校验 Windows nvim 配置（config/nvim/windows）是否按预期生效。
    零插件依赖；可重复运行。
.EXAMPLE
    pwsh -File .\scripts\verify-nvim-windows.ps1
#>
$ErrorActionPreference = 'Stop'

$root  = Split-Path -Parent $PSScriptRoot
$cfg   = Join-Path $root 'config\nvim\windows\init.vim'
$files = @(
    $cfg,
    (Join-Path $root 'config\nvim\windows\autoload\utils.vim'),
    (Join-Path $root 'config\nvim\windows\syntax\json.vim'),
    (Join-Path $root 'config\nvim\windows\syntax\python.vim'),
    (Join-Path $root 'config\nvim\windows\spell\dictionary.utf-8.add')
)

$failures = [System.Collections.Generic.List[string]]::new()
function Check([bool]$Condition, [string]$Message) {
    if (-not $Condition) { $script:failures.Add($Message) }
}

# 1. 所有配置/资源文件以 LF 结尾
foreach ($f in $files) {
    $bytes = [System.IO.File]::ReadAllBytes($f)
    Check ($bytes.Length -gt 0 -and $bytes[-1] -eq 10) "缺少末尾换行: $f"
}

# 2. 静态约束：无插件符号、无已删除函数、无 termencoding
$text = Get-Content $cfg -Raw
Check (-not ($text -match "plug#|Plug '|coc|easymotion|miniyank|gitgutter|fzf|rainbow|floaterm|nerdcommenter|gruvbox|NeoSolarized|<Plug>")) '配置中残留插件符号'
Check (-not ($text -match 'utils#TabBar|utils#showToggles|ToggleBreakPoint')) '配置引用了已删除的函数'
Check (-not ($text -match '(?m)^\s*set\s+termencoding')) '配置设置了 termencoding'

function Invoke-Nvim([string[]]$CmdArgs) {
    $out = & nvim --headless -u $cfg @CmdArgs -c 'qa' 2>&1
    return ($out | Out-String)
}

# 3. 零报错加载
$loadOut = Invoke-Nvim @()
Check ([string]::IsNullOrWhiteSpace($loadOut)) "加载时产生输出或错误: $loadOut"

# 4. 选项与状态
$optsOut = Invoke-Nvim @(
    '-c', 'lua local w={fileencodings="ucs-bom,utf-8,gb18030,latin1",expandtab=true,tabstop=4,shiftwidth=4,softtabstop=4,ignorecase=true,smartcase=true,scrolloff=5,updatetime=300,signcolumn="yes",list=true,number=true,relativenumber=true,termguicolors=true,hidden=true,lazyredraw=true}; local bad={}; for k,v in pairs(w) do if vim.o[k]~=v then bad[#bad+1]=k end end; print("OPTS="..(#bad==0 and "OK" or table.concat(bad,",")))',
    '-c', 'lua print("COLORS="..tostring(vim.g.colors_name))',
    '-c', 'lua print("SHADA="..vim.o.shada)',
    '-c', 'lua print("PY3_PROVIDER="..tostring(vim.g.loaded_python3_provider))',
    '-c', 'lua print("SPELL_READABLE="..vim.fn.filereadable(vim.o.spellfile))'
)
Check ($optsOut -match 'OPTS=OK') '关键选项值不符合预期'
Check ($optsOut -match 'COLORS=habamax') '配色不是 habamax'
Check ($optsOut -match 'SHADA=.*!') 'shada 未包含 !（全局变量不会保存）'
Check ($optsOut -match 'PY3_PROVIDER=0') 'python3 provider 未禁用'
Check ($optsOut -match 'SPELL_READABLE=1') 'spellfile 不可读'

# 5. 行为：语法增强、autoload、映射；且打开 JSON 无回显噪音
$behavOut = Invoke-Nvim @(
    '-c', 'lua local f=vim.fn.tempname()..".json"; vim.fn.writefile({"{\"a\":1} // c"},f); vim.cmd("edit "..vim.fn.fnameescape(f)); print("JSON_SYNMAXCOL="..vim.o.synmaxcol); vim.cmd("bwipeout!")',
    '-c', 'lua print("GLOBAL_SYNMAXCOL="..vim.o.synmaxcol)',
    '-c', 'lua print("UTILS_CALL="..tostring(pcall(vim.fn["utils#retabToTwoSpaces"])))',
    '-c', 'lua print("MAP_J="..vim.fn.maparg("j","n"))'
)
Check ($behavOut -match 'JSON_SYNMAXCOL=5000') 'windows/syntax/json.vim 未加载'
Check ($behavOut -match 'GLOBAL_SYNMAXCOL=200') 'syntax 文件污染了全局 synmaxcol'
Check ($behavOut -match 'UTILS_CALL=true') 'autoload utils 函数不可调用'
Check ($behavOut -match 'MAP_J=gj') 'j 映射不正确'
Check (-not ($behavOut -match 'conceallevel')) '打开 JSON 时有 conceallevel 回显噪音'

# 6. spell 生成物不得入库
& git -C $root check-ignore -q config/nvim/windows/spell/dictionary.utf-8.add.spl
Check ($LASTEXITCODE -eq 0) '.gitignore 未忽略 spell 的 .spl 生成物'

if ($failures.Count -gt 0) {
    Write-Host "FAIL ($($failures.Count))" -ForegroundColor Red
    $failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}
Write-Host 'PASS: Windows nvim 配置校验全部通过' -ForegroundColor Green
