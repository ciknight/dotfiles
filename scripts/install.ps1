#Requires -Version 5.1
<#
.SYNOPSIS
    Windows 软件安装，对应 scripts/install.sh 的 Windows 分支。
    统一使用 winget，幂等：已安装的包会被跳过。
#>
$ErrorActionPreference = 'Stop'

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget 不存在。请从 Microsoft Store 安装 "App Installer" 或升级 Windows。' -ForegroundColor Red
    exit 1
}

$packages = @(
    'Git.Git',
    'Microsoft.PowerShell',
    'Microsoft.WindowsTerminal',
    'ajeetdsouza.zoxide',
    'Neovim.Neovim',      # gitconfig editor = 'nvim'；不装 vim，profile.ps1 里 vi/vim 均指向 nvim
    'JesseDuffield.lazygit',
    'junegunn.fzf',
    'BurntSushi.ripgrep.MSVC',  # rg，替代 ag（the_silver_searcher 上游停更）
    'Helvesec.RMUX'
)

$failed = @()
foreach ($pkg in $packages) {
    Write-Host "==> winget install $pkg" -ForegroundColor Cyan
    winget install --id $pkg --exact --silent --disable-interactivity `
        --accept-source-agreements --accept-package-agreements
    # winget 是原生 exe，ErrorActionPreference='Stop' 拦不住非零退出码，需手动检查。
    # "已安装"的退出码随版本不同，不可靠；用 winget list 二次确认是否真的没装上。
    if ($LASTEXITCODE -ne 0) {
        winget list --id $pkg --exact --disable-interactivity *> $null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    already installed: $pkg" -ForegroundColor Yellow
        }
        else {
            $failed += $pkg
        }
    }
}

if ($failed.Count -gt 0) {
    Write-Host "  以下软件安装失败: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}

# PSFzf 模块（profile.ps1 的 fzf 集成依赖，winget 装不到）
if (-not (Get-Module -ListAvailable PSFzf)) {
    Write-Host '==> Install-Module PSFzf' -ForegroundColor Cyan
    Install-Module PSFzf -Scope CurrentUser -Force
}

# npm 全局包（Claude Code 及其 LSP 功能所需的语言服务器，winget 装不到）。
# Claude Code 本机走 npm 安装而非 winget，避免与已有 npm 版本产生 PATH 冲突。
if (Get-Command npm -ErrorAction SilentlyContinue) {
    $npmPackages = @(
        '@anthropic-ai/claude-code',
        'pyright',                       # Python LSP
        'typescript-language-server',    # TS/JS LSP
        'vscode-langservers-extracted',  # html/css/json/eslint LSP
        'yaml-language-server',
        'bash-language-server'
    )
    $installed = npm ls -g --depth=0 --parseable 2>$null | ForEach-Object {
        Split-Path $_ -Leaf
    }
    foreach ($pkg in $npmPackages) {
        # scoped 包（@scope/name）取最后一段，与 npm ls 输出的目录名一致
        $name = ($pkg -split '/')[-1]
        if ($installed -contains $name) {
            Write-Host "    already installed: $pkg" -ForegroundColor Yellow
        }
        else {
            Write-Host "==> npm install -g $pkg" -ForegroundColor Cyan
            npm install -g $pkg
            if ($LASTEXITCODE -ne 0) { $failed += $pkg }
        }
    }
}
else {
    Write-Host '  npm 不存在，跳过 npm 全局包安装（需先安装 Node.js）' -ForegroundColor Yellow
}

Write-Host '  software installed.'
