" Windows 专用最小 nvim 配置
" 由 scripts/bootstrap.ps1 链接到 ~/AppData/Local/nvim
" Unix 的完整配置（config/nvim/init.vim）依赖 zsh/coc/python venv，不适用 Windows

set encoding=utf-8                          " 内部/显示编码
set fileencodings=ucs-bom,utf-8,gb18030,latin1
" ^ 关键：本机系统代码页为 65001(UTF-8)，nvim 默认 fileencodings 里没有 GBK 回退，
"   打开 GBK/ANSI 编码的中文旧文件会按 latin1 解码成乱码。
"   gb18030 是 GBK/GB2312 的超集；必须排在 utf-8 之后，避免合法 UTF-8 被误判。
set fileencoding=utf-8                      " 新建文件统一存 UTF-8（已有文件保持检测到的编码）
scriptencoding utf-8
" 注：新版 Neovim 已移除 termencoding（终端 I/O 恒为 UTF-8），勿再加回
