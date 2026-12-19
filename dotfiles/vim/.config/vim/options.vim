filetype plugin indent on
syntax on
packadd comment
set nocompatible
set background=dark
set number relativenumber
set shiftwidth=8
set softtabstop=8
set tabstop=8
set smartindent
set clipboard=unnamedplus

let g:vimtex_view_method = 'zathura'

" Keep swap files out of the working directory.
call mkdir(expand('~/.local/state/vim/swap'), 'p')
set directory=~/.local/state/vim/swap//
