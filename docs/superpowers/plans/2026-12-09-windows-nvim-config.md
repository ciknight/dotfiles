# Windows nvim 配置重写 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 让 Windows 上的 nvim 在零插件依赖的前提下，获得与 `config/nvim/init.vim` 一致的基础编辑体验。

**Architecture:** 重写 `config/nvim/windows/init.vim`，按 Unix 配置的章节顺序重排非插件设置；把 `spell/`、`syntax/`、`autoload/utils.vim` 三个纯脚本资源复制进 `config/nvim/windows/`，使该目录自包含。Unix 配置一字不改。

**Tech Stack:** Neovim 0.12.6（Windows 原生）、Vim script、PowerShell 的 `bootstrap.ps1`（无需修改，链接目标不变）。

**Spec:** 本次会话中已获批准的设计（方案 A / habamax / 不设 fileformat 与 shell）。

## Global Constraints

- 零插件依赖：文件中不得出现 `plug#`、`Plug '`、`coc`、`easymotion`、`miniyank`、`gitgutter`、`fzf`、`rainbow`、`floaterm`、`nerdcommenter`、`gruvbox`、`NeoSolarized`、`<Plug>(`。
- 不得改动 `config/nvim/init.vim` 及 `config/nvim/` 下除 `windows/` 外的任何文件。
- 不得出现 `set termencoding`（nvim 0.12 报 E519）；注释中提及该选项名是允许的。
- 必须保留 `fileencodings=ucs-bom,utf-8,gb18030,latin1`，顺序不可调整。
- 不得设置 `shell`、`fileformat`。
- 路径一律用 `stdpath()` 或 `~` 表达，不得写 `/bin/zsh` 一类的 Unix 绝对路径。
- 每个 task 结束前，`nvim --headless -u <windows/init.vim> -c 'qa'` 必须零输出。

## Review Focus

- **选项名拼写错误 / 已被移除的选项** → headless 加载报 E518/E519。由 Task 2 Step 4 的全量加载验证覆盖。
- **引用了已删除的函数**（`utils#TabBar`、`utils#showToggles`、`ToggleBreakPoint`）→ 打开文件或按键时报 E117。由 Task 2 Step 4 的 grep 断言 + Task 2 Step 5 的映射加载验证覆盖。
- **GBK 旧文件乱码** → `fileencodings` 顺序被改动或丢失。由 Task 2 Step 5 的选项断言覆盖。
- **undodir 目录不存在** → 首次写文件时报 E484。由 Task 2 中 `mkdir(..., 'p')` 与 Step 5 的 `stdpath` 断言覆盖。
- **spell/syntax 资源路径写错** → spellfile 失效、json/python 语法增强不加载。由 Task 1 的文件落位检查与 Task 2 Step 5 的 `&spellfile` 断言覆盖。

---

### Task 1: 复制自包含的脚本资源

**Files:**
- Create: `config/nvim/windows/spell/dictionary.utf-8.add`（从 `config/nvim/spell/dictionary.utf-8.add` 原样复制）
- Create: `config/nvim/windows/syntax/json.vim`（从 `config/nvim/syntax/json.vim` 原样复制）
- Create: `config/nvim/windows/syntax/python.vim`（从 `config/nvim/syntax/python.vim` 原样复制）
- Create: `config/nvim/windows/autoload/utils.vim`（复制后裁剪）

**Interfaces:**
- Produces: 供 Task 2 引用的四个运行时资源。`autoload/utils.vim` 必须提供 `utils#intelligentCycling()`、`utils#profile()`、`utils#retabToFourSpaces()`、`utils#retabToTwoSpaces()` 四个全局函数；不得提供 `utils#TabBar()` 与 `utils#showToggles()`。

- [ ] **Step 1: 复制 spell 与 syntax 资源**

```bash
mkdir -p config/nvim/windows/spell config/nvim/windows/syntax config/nvim/windows/autoload
cp config/nvim/spell/dictionary.utf-8.add config/nvim/windows/spell/
cp config/nvim/syntax/json.vim config/nvim/windows/syntax/
cp config/nvim/syntax/python.vim config/nvim/windows/syntax/
```

- [ ] **Step 2: 复制并裁剪 autoload/utils.vim**

从 `config/nvim/autoload/utils.vim` 复制，删除以下两个函数及其注释块：`g:utils#showToggles()`（第 1-6 行）、`g:utils#TabBar()`（第 42-48 行的 Third Party 段）。保留 `intelligentCycling` 中针对 `nerdtree` 的判断（该 filetype 不存在时分支永不触发，无副作用）。

- [ ] **Step 3: 验证复制结果与裁剪正确性**

```bash
diff config/nvim/spell/dictionary.utf-8.add config/nvim/windows/spell/dictionary.utf-8.add   # 无输出
diff config/nvim/syntax/json.vim   config/nvim/windows/syntax/json.vim                        # 无输出
diff config/nvim/syntax/python.vim config/nvim/windows/syntax/python.vim                      # 无输出
grep -cE '^function! g:utils#' config/nvim/windows/autoload/utils.vim                          # 期望 4
grep -nE 'showToggles|TabBar|Tagbar' config/nvim/windows/autoload/utils.vim                    # 期望无输出
```

- [ ] **Step 4: 提交**

```bash
git add config/nvim/windows/spell config/nvim/windows/syntax config/nvim/windows/autoload
git commit -m "feat(nvim): add self-contained spell/syntax/autoload resources for Windows config"
```

---

### Task 2: 重写 config/nvim/windows/init.vim

**Files:**
- Modify: `config/nvim/windows/init.vim`（整体重写）

**Interfaces:**
- Consumes: Task 1 产出的 `spell/dictionary.utf-8.add`、`syntax/json.vim`、`syntax/python.vim`、`autoload/utils.vim`。

**内容决策（逐条落实，不多不少）：**

1. 文件头注释：说明这是 Windows 专用配置、由 `scripts/bootstrap.ps1` 链接、参考 Unix 配置但去掉插件。
2. **编码段**：`set encoding=utf-8`、`set fileencodings=ucs-bom,utf-8,gb18030,latin1`、`set fileencoding=utf-8`、`scriptencoding utf-8`；注释保留"为何要 gb18030 回退"和"termencoding 已移除"。
3. **基础设置**（照搬 Unix §2.0 中不涉及插件的全部项）：`showmode showcmd cc=100 nowrap linebreak cmdheight=1 pumheight=10 pumblend=10 winblend=0 hidden clipboard^=unnamed,unnamedplus lazyredraw showmatch matchtime=2 nostartofline virtualedit=block nojoinspaces scrolloff=5 updatetime=300 suffixesadd+=.js,.rb synmaxcol=200 expandtab smarttab autoindent smartindent cindent mouse= viminfo+=! softtabstop=4 shiftwidth=4 tabstop=4 shiftround tabpagemax=15 shortmess+=c signcolumn=yes whichwrap+=<,>,h,l backspace=eol,start,indent title laststatus=2 showtabline=2 display=lastline diffopt+=internal,algorithm:patience number numberwidth=1 ruler relativenumber`；加 `cursorline cursorcolumn`；保留 `relative_numbser` 与 `auto_highlight_cursor` 两个 augroup（必须带 `autocmd!`）。
4. **split / timeout**：`splitbelow splitright notimeout ttimeout ttimeoutlen=10 timeoutlen=400`。
5. **spell**：`let &spellfile = stdpath('config') . '/spell/dictionary.utf-8.add'`、`set spelllang=en_us`、`set nospell`。
6. **search**：`ignorecase smartcase wrapscan incsearch hlsearch`。
7. **persistent undo**：`if has('persistent_undo')` 中 `let &undodir = stdpath('data') . '/undo//'`、`call mkdir(&undodir, 'p')`、`set undofile`。
8. **空白字符**：`set list`、`set listchars=tab:»·,trail:·`、`set iskeyword+=_,$,@,%,#,-`。
9. **filetype / syntax**：`filetype plugin on`、`filetype indent on`、`syntax on`。
10. **folding**：`foldenable foldmethod=marker foldlevel=2`、`set fillchars=fold:\ ,eob:\ `（正确语法，不带引号）、`nofoldenable`。
11. **补全与命令行**：`completeopt-=preview nocompatible wildmenu wildignorecase wildmode=longest,full`、`wildignore` 全部条目、`cpoptions+=I`、`nrformats=bin,hex,octal,alpha`、`shada='20,<50,s10`、`inccommand=nosplit`、`wildoptions+=pum`。
12. **provider 关闭**：`loaded_node_provider=0`、`loaded_ruby_provider=0`、`loaded_perl_provider=0`、`loaded_python_provider=0`、`python_host_skip_check=1`、`python3_host_skip_check=1`。**不设** `pyxversion`、`python3_host_prog`。
13. **termguicolors**：`if has('termguicolors') | set termguicolors | endif`。
14. **文件设置**：`nobackup noswapfile confirm autowrite autoread nowritebackup autowriteall`。**不设** `fileformat`。**不保留** `cmap w!! w !sudo tee`。
15. **按 filetype 缩进**：python/go 4 空格；javascript,typescript,sql,json,html,css,xml,yaml,yml,vim,shell,markdown,proto 2 空格；markdown 额外 `fo-=t wrap`。
16. **映射（仅保留无插件依赖项）**：
    - `let mapleader=","`
    - F1/Q/方向键 NOP（不含 `C-w C-w`→utils 的除外，见下）
    - `nmap <silent> <C-w><C-w> :call utils#intelligentCycling()<CR>`（utils.vim 已复制）
    - `<C-h/j/k/l>` 窗口切换
    - `j/k`→`gj/gk`、`gj/gk`→`5j/5k`（n 与 v）
    - `n/N` 居中（n 与 v）
    - `C-u/C-d/C-f/C-b` 加 `zz`（n 与 v）
    - `H/L`、`Y y$`、`c`→`"xc`（n 与 x）
    - `inoremap <C-u>` 大写单词、`C-c`/`Esc`→`C-[`、`xnoremap < >` 加 `gv`、`vnoremap zf`、`nnoremap <space> za`
    - `<leader>w/q/Q`、`<leader>o/O`、`]t/[t`、`]l/[l`、`]e/[e`、`gp`、`J`、`S`、`inoremap <C-l>` 拼写修正、`<leader>/` 清空搜索
    - F4 切换拼写、F7 切换 list
    - `+`→`:bn`、`_`→`:bp`、`<leader>,`→`C-^`
    - `command! Profile`、`command! Retab`、`command! Retab2`
    - **必须删除**：F2（coc explorer）、F3（utils#TabBar）、F12（utils#showToggles）、`autocmd FileType python nnoremap <leader>b`（ToggleBreakPoint 未定义）
17. **配色与高亮**：`colorscheme habamax`、`set background=dark`、`match ErrorMsg '^\(<\|=\|>\)\{7\}\([^=].\+\)\?$'`、`autocmd FileType json syntax match Comment +\/\/.\+$+`、`hi PmenuSel blend=0`。**不保留** BufTabLine 系列链接。
18. **autocmd 段**：`vim_man`（`keywordprg=:help`）、`auto_spellcheck`（txt 开 spell）、`resize_improvements`（`wincmd =`）、`line_return`（回到上次行号）、`prevent_q_colon`（`getcmdwintype()==''` 时 `checktime`）。

- [ ] **Step 1: 写文件**

按上述 1-18 条重写 `config/nvim/windows/init.vim`，章节用与 Unix 配置一致的注释分隔线，便于日后对照。

- [ ] **Step 2: 静态断言——不得残留插件符号**

```bash
grep -nE "plug#|Plug '|coc|easymotion|miniyank|gitgutter|fzf|rainbow|floaterm|nerdcommenter|gruvbox|NeoSolarized|<Plug>" config/nvim/windows/init.vim
grep -nE "^\s*set\s+termencoding" config/nvim/windows/init.vim
```
期望：两条都无输出。注释里提到 "termencoding 已移除" 是允许的，所以第二条只匹配真正的 `set` 语句。

- [ ] **Step 3: 静态断言——不得引用未定义函数**

```bash
grep -nE "utils#TabBar|utils#showToggles|ToggleBreakPoint" config/nvim/windows/init.vim
```
期望：无输出。

- [ ] **Step 4: 动态验证——全量加载零报错**

```bash
nvim --headless -u F:/code/dotfiles/config/nvim/windows/init.vim -c 'qa' 2>&1
```
期望：无输出。若出现 `Error detected while processing`，按行号修正。

- [ ] **Step 5: 动态验证——关键选项生效**

```bash
nvim --headless -u F:/code/dotfiles/config/nvim/windows/init.vim \
  -c 'lua local want={fileencodings="ucs-bom,utf-8,gb18030,latin1",fileencoding="utf-8",expandtab=true,tabstop=4,shiftwidth=4,softtabstop=4,ignorecase=true,smartcase=true,scrolloff=5,updatetime=300,signcolumn="yes",list=true,number=true,relativenumber=true,termguicolors=true,hidden=true,lazyredraw=true};local bad={};for k,v in pairs(want) do if vim.o[k]~=v then bad[#bad+1]=k.."="..tostring(vim.o[k]) end end;print(#bad==0 and "OPTS OK" or "MISMATCH: "..table.concat(bad,", "))' \
  -c 'lua print("colors="..tostring(vim.g.colors_name))' \
  -c 'lua print("spellfile="..vim.o.spellfile)' \
  -c 'lua print("undodir="..vim.o.undodir)' \
  -c 'lua print("fileformat="..vim.o.fileformat)' \
  -c 'lua print("shell="..vim.o.shell)' \
  -c 'qa' 2>&1
```
期望全部满足：`OPTS OK`；`colors=habamax`；`spellfile` 指向 `...\AppData\Local\nvim\spell\dictionary.utf-8.add`；`undodir` 指向 `...nvim-data\undo//` 且目录已创建；`fileformat` 为 `dos`（未被强制 unix）；`shell` 为 Windows 默认（`cmd.exe`）。

- [ ] **Step 6: 动态验证——映射与自定义命令可解析**

```bash
nvim --headless -u F:/code/dotfiles/config/nvim/windows/init.vim \
  -c 'lua local bad={}; for _,m in ipairs({"<C-w><C-w>","<C-h>",",w","<F4>","<F7>"}) do local r=vim.fn.maparg(m,"n"); if r=="" then bad[#bad+1]=m end end; print(#bad==0 and "MAPS OK" or "MISSING: "..table.concat(bad,","))' \
  -c 'lua local ok={}; for _,c in ipairs({"Profile","Retab","Retab2"}) do if vim.fn.exists(":"..c)==2 then ok[#ok+1]=c end end; print("CMDS="..table.concat(ok,","))' \
  -c 'qa' 2>&1
```
期望：`MAPS OK`、`CMDS=Profile,Retab,Retab2`。

- [ ] **Step 7: 端到端验证——链接后实际开一次**

确认 `~/AppData/Local/nvim` 仍指向该目录（`bootstrap.ps1` 无需重跑），然后：

```bash
nvim --headless -c 'lua print("MYVIMRC="..vim.env.MYVIMRC)' -c 'lua print("colors="..tostring(vim.g.colors_name))' -c 'qa' 2>&1
```
期望：`MYVIMRC` 指向 `C:\Users\ci_kn\AppData\Local\nvim\init.vim`，`colors=habamax`。

- [ ] **Step 8: 提交**

```bash
git add config/nvim/windows/init.vim
git commit -m "feat(nvim): rewrite Windows config from Unix settings without plugin deps"

---

## 执行后修正（review 阶段）

- `.gitignore` 增加 `config/nvim/windows/spell/*.spl`，避免 `zg` 生成的二进制文件入库
- `set viminfo+=!` 与 `set shada` 合并为 `set shada='20,<50,s10,!`（nvim 中二者是同一选项）
- python provider 变量由 `g:loaded_python_provider` 改为 `g:loaded_python3_provider`
- FileType 缩进与 JSON 高亮 autocmd 收进 augroup，避免重复 source 叠加
- `syntax/json.vim`、`syntax/python.vim` 改用 `setlocal synmaxcol`，并删除 `verbose set` 回显噪音
- 新增 `scripts/verify-nvim-windows.ps1` 作为可重复的回归校验
- `bootstrap.ps1` 的 `Link-File` 在目标已是符号链接时校验指向，指向不符会告警
```
