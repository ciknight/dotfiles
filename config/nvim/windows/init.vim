" ######################################################################################################################
" ### Windows 专用 nvim 配置                                                                                           ###
" ### 由 scripts/bootstrap.ps1 链接到 ~/AppData/Local/nvim                                                             ###
" ### 参考 Unix 完整配置 config/nvim/init.vim，移除了全部插件依赖                                                      ###
" ######################################################################################################################

" ======================================================================================================================
" 1.0 编码设置 {{{
" ======================================================================================================================
set encoding=utf-8                          " 内部/显示编码
set fileencodings=ucs-bom,utf-8,gb18030,latin1
" ^ 关键：本机系统代码页为 65001(UTF-8)，nvim 默认 fileencodings 里没有 GBK 回退，
"   打开 GBK/ANSI 编码的中文旧文件会按 latin1 解码成乱码。
"   gb18030 是 GBK/GB2312 的超集；必须排在 utf-8 之后，避免合法 UTF-8 被误判。
set fileencoding=utf-8                      " 新建文件统一存 UTF-8（已有文件保持检测到的编码）
scriptencoding utf-8
" 注：新版 Neovim 已移除 termencoding（终端 I/O 恒为 UTF-8），勿再加回
"}}}

" ======================================================================================================================
" 2.0 基础设置 {{{
" ======================================================================================================================
set showmode                                " Always show mode
set showcmd                                 " Show commands as you type them
set cc=100                                  " hit 100 characters, alias cc=colorcolumn
set nowrap                                  " 不自动折行
set linebreak
set cmdheight=1                             " Command line height
set pumheight=10                            " Completion window max size
set pumblend=10
set winblend=0
set hidden                                  " 切换 buffer 时保留 undo 历史
set clipboard^=unnamed,unnamedplus          " Allow to use system clipboard
set lazyredraw
set showmatch
set matchtime=2
set nostartofline
set virtualedit=block
set nojoinspaces
set scrolloff=5
set updatetime=300
set suffixesadd+=.js,.rb
set synmaxcol=200
set expandtab                               " Tab 转换为空格
set smarttab
set autoindent
set smartindent
set cindent
set mouse=                                  " 鼠标禁用
set softtabstop=4
set shiftwidth=4
set tabstop=4
set shiftround
set tabpagemax=15
set shortmess+=c
set signcolumn=yes
set whichwrap+=<,>,h,l
set backspace=eol,start,indent
set title
set laststatus=2
set showtabline=2
set display=lastline
set diffopt+=internal,algorithm:patience
set number
set numberwidth=1
set ruler
set relativenumber
set cursorline cursorcolumn

augroup relative_numbser                    " 插入模式下用绝对行号, 普通模式下用相对
  autocmd!
  autocmd InsertEnter * :set norelativenumber number
  autocmd InsertLeave * :set relativenumber
augroup END

augroup auto_highlight_cursor               " 只在当前窗口高亮光标行
  autocmd!
  autocmd WinEnter * set cursorline cursorcolumn
  autocmd WinLeave * set nocursorline nocursorcolumn
augroup END
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.1 Split settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set splitbelow
set splitright
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.2 Timeout / leader {{{
" ---------------------------------------------------------------------------------------------------------------------
set notimeout
set ttimeout
set ttimeoutlen=10
set timeoutlen=400                          " wait leader
let mapleader=","
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.3 Spelling settings {{{
" ---------------------------------------------------------------------------------------------------------------------
let &spellfile = stdpath('config') . '/spell/dictionary.utf-8.add'
set spelllang=en_us
set nospell                                 " 默认关闭，用 <F4> 切换
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.4 Search settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set ignorecase
set smartcase
set wrapscan
set incsearch
set hlsearch
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.5 Persistent undo settings {{{
" ---------------------------------------------------------------------------------------------------------------------
if has('persistent_undo')
  let &undodir = stdpath('data') . '/undo//'
  call mkdir(stdpath('data') . '/undo', 'p')
  set undofile
endif
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.6 White characters settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set list
set listchars=tab:»·,trail:·
set iskeyword+=_,$,@,%,#,-
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.7 Filetype settings {{{
" ---------------------------------------------------------------------------------------------------------------------
filetype plugin on
filetype indent on
syntax on
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.8 Folding settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set foldenable
set foldmethod=marker
set foldlevel=2
let &fillchars = 'fold: ,eob: '
set nofoldenable                            " 启动时关闭折叠代码
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.9 Completion / command window settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set completeopt-=preview
set nocompatible
set wildmenu
set wildignorecase
set wildmode=longest,full
set wildignore=*.o,*.obj,*~
set wildignore+=*.so,*.swp,*.zip,*.png,*.jpg,*.gif
set wildignore+=*vim/backups*
set wildignore+=*.pyc,__pycache__,
set wildignore+=*DS_Store*
set wildignore+=tmp/**,*/tmp/*
set cpoptions+=I
set nrformats=bin,hex,octal,alpha
set shada='20,<50,s10,!                     " ! 保存全局变量（viminfo 是 shada 的别名，不能分开设置）
set inccommand=nosplit
set wildoptions+=pum
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.10 Neovim specific settings {{{
" ---------------------------------------------------------------------------------------------------------------------
if has('nvim')
  let g:loaded_node_provider = 0
  let g:loaded_ruby_provider = 0
  let g:loaded_perl_provider = 0
  let g:loaded_python3_provider = 0
endif
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.11 True colors settings {{{
" ---------------------------------------------------------------------------------------------------------------------
if has('termguicolors')
  set termguicolors
endif
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.13 File settings {{{
" ---------------------------------------------------------------------------------------------------------------------
set nobackup
set noswapfile
set confirm
set autowrite
set autoread
set nowritebackup
set autowriteall
"}}}

" ---------------------------------------------------------------------------------------------------------------------
" 2.14 Indent settings by filetype {{{
" ---------------------------------------------------------------------------------------------------------------------
augroup windows_filetype
  autocmd!
  autocmd FileType python setlocal shiftwidth=4 tabstop=4 fo-=t nowrap
  autocmd FileType go setlocal shiftwidth=4 tabstop=4
  autocmd FileType javascript,typescript,sql,json,html,css,xml,yaml,yml,vim,shell,markdown,proto setlocal shiftwidth=2 tabstop=2
  autocmd FileType markdown setlocal fo-=t wrap
augroup END
"}}}

" ======================================================================================================================
" 3.0 Mapping settings {{{
" ======================================================================================================================

" -----------------------------------------------------
" 3.1 Disabling F1 / Q / arrow keys {{{
" -----------------------------------------------------
inoremap <F1> <NOP>
nnoremap <F1> <NOP>
nnoremap Q <NOP>

nnoremap <up> <NOP>
nnoremap <down> <NOP>
nnoremap <left> <NOP>
nnoremap <right> <NOP>

vnoremap <up> <NOP>
vnoremap <down> <NOP>
vnoremap <left> <NOP>
vnoremap <right> <NOP>
"}}}

" -----------------------------------------------------
" 3.2 Vim defaults overriding {{{
" -----------------------------------------------------
" Easier window switching
nmap <silent> <C-w><C-w> :call utils#intelligentCycling()<CR>
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Visual linewise up and down by default (and use gj gk to go quicker)
nnoremap j gj
nnoremap k gk
nnoremap gj 5j
nnoremap gk 5k
vnoremap j gj
vnoremap k gk
vnoremap gj 5j
vnoremap gk 5k

" When jump to next match also center screen
nnoremap <silent> n :norm! nzz<CR>
nnoremap <silent> N :norm! Nzz<CR>
vnoremap <silent> n :norm! nzz<CR>
vnoremap <silent> N :norm! Nzz<CR>

" Same when moving up and down
nnoremap <C-u> <C-u>zz
nnoremap <C-d> <C-d>zz
nnoremap <C-f> <C-f>zz
nnoremap <C-b> <C-b>zz
vnoremap <C-u> <C-u>zz
vnoremap <C-d> <C-d>zz
vnoremap <C-f> <C-f>zz
vnoremap <C-b> <C-b>zz

" Remap H and L
nnoremap H ^
nnoremap L $
vnoremap H ^
vnoremap L g_

" More logical Y
nnoremap Y y$

" Don't yank to default register when changing something
nnoremap c "xc
xnoremap c "xc

" Uppercase word in insert mode
inoremap <C-u> <ESC>mzgUiw`za

" CTRL-C doesn't trigger the InsertLeave autocmd
inoremap <C-c> <C-[>
inoremap <Esc> <C-[>
nnoremap <C-c> <C-[>
nnoremap <Esc> <C-[>

" Don't cancel visual select when shifting
xnoremap <  <gv
xnoremap >  >gv

" Stay down after creating fold
vnoremap zf mzzf`zzz

" Easier fold toggling
nnoremap <space> za
"}}}

" -----------------------------------------------------
" 3.3 Common tasks {{{
" -----------------------------------------------------
nnoremap <leader>w :w<CR>
nnoremap <silent> <leader>q :q<CR>
nnoremap <Leader>Q :qa!<CR>

nnoremap <leader>o o<Esc>
nnoremap <leader>O o<Esc>o<Esc>

" Tab navigation
nnoremap ]t :tabn<CR>
nnoremap [t :tabp<CR>

" Location list navigation
nnoremap ]l :lnext<CR>
nnoremap [l :lprevious<CR>

" Error mnemonic
nnoremap ]e :lnext<CR>
nnoremap [e :lprevious<CR>

" Reselect last-pasted text
nnoremap gp `[v`]

" Keep the cursor in place while joining lines
nnoremap J mzJ`z

" [S]plit line
nnoremap S mzi<CR><ESC>`z

" Fix spelling error on the go
inoremap <C-l> <C-g>u<ESC>[s1z=`]a<C-g>u

" Toggle search highlight
nnoremap <leader>/ :let @/=""<CR>
"}}}

" -----------------------------------------------------
" 3.4 F-key actions {{{
" -----------------------------------------------------
" Toggle spelling
nnoremap <silent> <F4> :set spell!<CR> :set spell?<CR>
" Toggle white characters visibility
nnoremap <silent> <F7> :set list!<CR> :set list?<CR>
"}}}

" -----------------------------------------------------
" 3.5 Window / Buffer management {{{
" -----------------------------------------------------
nnoremap <silent> + :bn<CR>
nnoremap <silent> _ :bp<CR>
nnoremap <silent> <leader>, <C-^>
"}}}

" -----------------------------------------------------
" 3.6 Custom commands {{{
" -----------------------------------------------------
command! Profile :call utils#profile()
command! Retab :call utils#retabToFourSpaces()
command! Retab2 :call utils#retabToTwoSpaces()
"}}}

" ======================================================================================================================
" 4.0 Color and highlighting settings {{{
" ======================================================================================================================
set background=dark
colorscheme habamax

" Highlight VCS conflict markers
match ErrorMsg '^\(<\|=\|>\)\{7\}\([^=].\+\)\?$'

" Fix jsonc comment highlight
augroup windows_json
  autocmd!
  autocmd FileType json syntax match Comment +\/\/.\+$+
augroup END

" opaque popup
hi PmenuSel blend=0
"}}}

" ======================================================================================================================
" 5.0 Autocommands {{{
" ======================================================================================================================
augroup vim_man
  autocmd!
  autocmd FileType vim setlocal keywordprg=:help
augroup END

augroup auto_spellcheck
  autocmd!
  autocmd BufNewFile,BufRead *.txt setlocal spell
augroup END

augroup resize_improvements
  autocmd!
  autocmd VimResized * :wincmd =
augroup END

augroup line_return
  autocmd!
  autocmd BufReadPost *
        \ if line("'\"") > 0 && line("'\"") <= line("$") |
        \     execute 'normal! g`"zvzz' |
        \ endif
augroup END

augroup prevent_q_colon
  autocmd!
  autocmd CursorHold * if getcmdwintype() == '' | checktime | endif
augroup END
"}}}
