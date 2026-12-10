" Pluggins
call plug#begin('~/.vim/plugged')
Plug 'scrooloose/nerdtree'
Plug 'jiangmiao/auto-pairs'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'neoclide/coc.nvim', { 'branch': 'release' }
call plug#end()

" Settings
set nocompatible
set nu
set rnu
set laststatus=2
set t_Co=256        " 256 color for Ghostty

let &t_SI = "\e[5 q" " Insert - line
let &t_SR = "\e[3 q" " Replace)- underscore
let &t_EI = "\e[2 q" " Normal - squire

" Ghostty/xterm
if exists('$GHOSTTY_RESOURCES_DIR') || &term =~ 'xterm'
    au VimEnter,VimResume * silent !echo -ne "\e[2 q"
    au VimLeave,VimSuspend * silent !echo -ne "\e[2 q"
endif

set signcolumn=auto
set clipboard=unnamedplus

let &fillchars = 'vert: '
highlight VertSplit guifg=bg guibg=bg

" General Keymaps
imap jk <Esc>
nmap jk <Esc>
nmap <Space> :

" NerdTree Keymaps
nnoremap qw <C-w>w
nnoremap qe <C-w>l
nnoremap <F2> :NERDTreeToggle<CR>

let g:airline_theme='dark'

function! s:ApplyCocColors() abort
  highlight CocFloating cterm=NONE ctermfg=255 ctermbg=235 gui=NONE guifg=#eeeeee guibg=#262626
  highlight CocMenuSel cterm=bold ctermfg=231 ctermbg=24 gui=bold guifg=#ffffff guibg=#005f87
  highlight CocPumSearch cterm=bold ctermfg=159 gui=bold guifg=#afffff
  highlight CocPumDetail ctermfg=253 guifg=#dadada
  highlight! link CocPumShortcut CocPumDetail
endfunction

augroup coc_popup_colors
  autocmd!
  autocmd ColorScheme * call <SID>ApplyCocColors()
augroup END
call s:ApplyCocColors()

augroup coc_language_keys
  autocmd!
  autocmd FileType go,python,rust nmap <buffer> gd <Plug>(coc-definition)
  autocmd FileType go,python,rust nmap <buffer> gr <Plug>(coc-references)
  autocmd FileType go,python,rust nmap <buffer> <Leader>rn <Plug>(coc-rename)
  autocmd FileType go,python,rust nmap <buffer> [g <Plug>(coc-diagnostic-prev)
  autocmd FileType go,python,rust nmap <buffer> ]g <Plug>(coc-diagnostic-next)
  autocmd FileType go,python,rust inoremap <buffer> <silent><expr> <C-y> coc#pum#visible() ? coc#pum#confirm() : "\<C-y>"
  autocmd FileType go,python,rust inoremap <buffer> <silent><expr> <Tab> coc#pum#visible() ? coc#pum#confirm() : "\<Tab>"
augroup END
