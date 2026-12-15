let g:mapleader = ' '

call plug#begin('~/.vim/plugged')
Plug 'scrooloose/nerdtree'
Plug 'liuchengxu/vim-which-key'
Plug '/opt/homebrew/opt/fzf'
Plug 'junegunn/fzf.vim'
Plug 'airblade/vim-gitgutter'
Plug 'tpope/vim-fugitive'
Plug 'jiangmiao/auto-pairs'
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'neoclide/coc.nvim', { 'branch': 'release' }
call plug#end()

" Settings
set nocompatible
set hidden
set timeoutlen=400
set ttimeout ttimeoutlen=50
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

let &fillchars = "vert:\u00a0"
highlight! link VertSplit Normal

" General Keymaps
imap jk <Esc>
nmap jk <Esc>

function! s:ToggleTree(project) abort
  if exists('b:NERDTree') && !b:NERDTree.isTabTree()
    enew
  endif
  if a:project
    NERDTreeToggleVCS
  else
    NERDTreeToggle .
  endif
endfunction

function! s:FocusEditor() abort
  if &filetype ==# 'nerdtree' && winnr('$') > 1
    wincmd p
  endif
endfunction

nnoremap qw <C-w>w
nnoremap qe <C-w>l
nnoremap <F2> :NERDTreeToggle<CR>
nnoremap <silent> <Leader>e :call <SID>ToggleTree(1)<CR>
nnoremap <silent> <Leader>E :call <SID>ToggleTree(0)<CR>
nmap <silent> <Leader>fe <Leader>e
nmap <silent> <Leader>fE <Leader>E

nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <silent> <Leader>- :call <SID>FocusEditor()<Bar>belowright split<CR>
nnoremap <silent> <Leader><Bar> :call <SID>FocusEditor()<Bar>belowright vsplit<CR>
nnoremap <silent> <Leader>wd :close<CR>
nnoremap <silent> <C-s> :write<CR>
inoremap <silent> <C-s> <C-o>:write<CR>

function! s:ProjectRoot() abort
  let root = trim(system('git rev-parse --show-toplevel'))
  return v:shell_error ? getcwd() : root
endfunction

function! s:Terminal(scope) abort
  let active = get(t:, 'terminal_buffer', -1)
  let window = bufwinid(active)
  if a:scope ==# 'toggle' && window != -1
    call win_execute(window, 'hide')
    return
  endif

  call s:FocusEditor()
  if !exists('t:terminals')
    let t:terminals = {}
  endif
  if a:scope ==# 'toggle' && term_getstatus(active) =~# 'running'
    let buffer = active
  else
    let dir = resolve(a:scope ==# 'cwd' ? getcwd() : s:ProjectRoot())
    let buffer = get(t:terminals, dir, -1)
    if term_getstatus(buffer) !~# 'running'
      let buffer = term_start([&shell], {'cwd': dir, 'hidden': 1, 'term_finish': 'close'})
      if !buffer
        echoerr 'Cannot start the terminal.'
        return
      endif
      let t:terminals[dir] = buffer
    endif
  endif

  if window != -1 && active != buffer
    call win_execute(window, 'hide')
  endif
  let t:terminal_buffer = buffer
  if win_gotoid(bufwinid(buffer))
    return
  endif
  silent execute 'botright sbuffer ' . buffer
  resize 12
  setlocal winfixheight nobuflisted nonumber norelativenumber signcolumn=no
  tnoremap <buffer> <silent> <C-/> <C-w>:hide<CR>
  tnoremap <buffer> <silent> <Char-31> <C-w>:hide<CR>
  tnoremap <buffer> <silent> <Char-23>k <C-w>p
endfunction

nnoremap <silent> <C-/> :call <SID>Terminal('toggle')<CR>
nnoremap <silent> <Char-31> :call <SID>Terminal('toggle')<CR>
nnoremap <silent> <Leader>ft :call <SID>Terminal('project')<CR>
nnoremap <silent> <Leader>fT :call <SID>Terminal('cwd')<CR>

function! s:SearchProject(target) abort
  call s:FocusEditor()
  let root = s:ProjectRoot()
  if a:target ==# 'files'
    call fzf#vim#files(root, fzf#vim#with_preview())
  else
    let options = fzf#vim#with_preview({'dir': root})
    call fzf#vim#grep2('rg --column --line-number --no-heading --color=always --smart-case --', '', options)
  endif
endfunction

let g:fzf_vim = {'buffers_jump': 1}
nnoremap <silent> <Leader><Space> :call <SID>SearchProject('files')<CR>
nmap <silent> <Leader>ff <Leader><Space>
nnoremap <silent> <Leader>fF :call <SID>FocusEditor()<Bar>Files<CR>
nnoremap <silent> <Leader>fr :call <SID>FocusEditor()<Bar>History<CR>
nnoremap <silent> <Leader>/ :call <SID>SearchProject('text')<CR>
nmap <silent> <Leader>sg <Leader>/
nnoremap <silent> <Leader>sG :call <SID>FocusEditor()<Bar>RG<CR>
nnoremap <silent> <Leader>sk :Maps<CR>
nnoremap <silent> <Leader>, :call <SID>FocusEditor()<Bar>Buffers<CR>
nmap <silent> <Leader>fb <Leader>,
nnoremap <silent> <Leader>bb :call <SID>FocusEditor()<Bar>buffer #<CR>
nnoremap <silent> H :call <SID>FocusEditor()<Bar>bprevious<CR>
nnoremap <silent> L :call <SID>FocusEditor()<Bar>bnext<CR>
nmap <silent> [b H
nmap <silent> ]b L

nmap <silent> <Leader>ca <Plug>(coc-codeaction-cursor)
nmap <silent> <Leader>cf <Plug>(coc-format)
nmap <silent> <Leader>cr <Plug>(coc-rename)
nnoremap <silent> <Leader>sd :CocList diagnostics<CR>

set updatetime=300
set diffopt+=vertical,foldcolumn:0
let g:gitgutter_map_keys = 0
let g:gitgutter_sign_priority = 5
let g:gitgutter_preview_win_floating = 1
let g:gitgutter_close_preview_on_escape = 1
let g:gitgutter_floating_window_options = {
      \ 'line': 'cursor+1', 'col': 'cursor', 'moved': 'any',
      \ 'highlight': 'GitPreview', 'padding': [0, 1, 0, 1],
      \ }

function! s:ToggleGitDiff() abort
  if get(t:, 'git_diff', 0) && &diff && winnr('$') == 2 && tabpagenr('$') > 1
    tabclose
    return
  endif
  call s:FocusEditor()
  if &buftype !=# '' || empty(expand('%')) || empty(FugitiveGitDir())
    echo 'Open a file in a Git repository first.'
    return
  endif
  if FugitiveExecute(['cat-file', '-e', 'HEAD:' . FugitivePath(@%, '')]).exit_status
    echo 'This file has no version in HEAD.'
    return
  endif
  tab split
  Gvdiffsplit! HEAD
  let t:git_diff = 1
endfunction

nnoremap <silent> <Leader>gd :call <SID>ToggleGitDiff()<CR>
nmap <silent> <Leader>gv <Leader>gd
nnoremap <silent> <Leader>gp :call <SID>FocusEditor()<Bar>GitGutterPreviewHunk<CR>
nnoremap <silent> <Leader>gs :call <SID>FocusEditor()<Bar>Git<CR>
nnoremap <silent> <Leader>gh :call <SID>FocusEditor()<Bar>BCommits<CR>
nmap [c <Plug>(GitGutterPrevHunk)
nmap ]c <Plug>(GitGutterNextHunk)

function! s:ApplyGitColors() abort
  highlight SignColumn ctermbg=NONE guibg=NONE
  highlight GitPreview ctermfg=252 ctermbg=235 guifg=#d0d0d0 guibg=#262626
  highlight DiffAdd cterm=NONE ctermbg=22 gui=NONE guibg=#163a28
  highlight DiffDelete cterm=NONE ctermfg=95 ctermbg=52 gui=NONE guifg=#88555c guibg=#3b2025
  highlight DiffChange cterm=NONE ctermbg=236 gui=NONE guibg=#252e3a
  highlight DiffText cterm=bold ctermfg=231 ctermbg=24 gui=bold guifg=#ffffff guibg=#285576
  highlight GitGutterAdd ctermfg=114 guifg=#7dd99b
  highlight GitGutterChange ctermfg=75 guifg=#69b5ff
  highlight GitGutterDelete ctermfg=203 guifg=#ff747e
  highlight diffAdded ctermfg=114 guifg=#7dd99b
  highlight diffRemoved ctermfg=203 guifg=#ff747e
  highlight GitGutterAddIntraLine cterm=bold ctermfg=194 ctermbg=22 gui=bold guifg=#dcffe5 guibg=#215534
  highlight GitGutterDeleteIntraLine cterm=bold ctermfg=224 ctermbg=52 gui=bold guifg=#ffe0e0 guibg=#672c34
endfunction

augroup git_diff_view
  autocmd!
  autocmd ColorScheme * call <SID>ApplyGitColors()
  autocmd BufEnter fugitive://* GitGutterBufferDisable
augroup END
call s:ApplyGitColors()

let g:which_key_timeout = 60
let g:which_key_map = {
      \ 'e': 'Project tree', 'E': 'Directory tree',
      \ '<Space>': 'Find files', '/': 'Search text', ',': 'Buffers',
      \ '-': 'Split below', '|': 'Split right',
      \ 'b': {'name': '+buffer', 'b': 'Alternate buffer'},
      \ 'c': {'name': '+code', 'a': 'Code actions', 'f': 'Format', 'r': 'Rename'},
      \ 'f': {'name': '+file', 'e': 'Project tree', 'E': 'Directory tree',
      \       'f': 'Find files', 'F': 'Find in directory', 'b': 'Buffers', 'r': 'Recent files',
      \       't': 'Project terminal', 'T': 'Directory terminal'},
      \ 'g': {'name': '+git', 'd': 'Toggle diff with HEAD', 'v': 'Toggle diff with HEAD',
      \       'p': 'Preview unstaged hunk', 's': 'Status', 'h': 'File history'},
      \ 's': {'name': '+search', 'g': 'Project text', 'G': 'Directory text',
      \       'd': 'Diagnostics', 'k': 'Key mappings'},
      \ 'w': {'name': '+window', 'd': 'Close window'},
      \ }
if !empty(globpath(&runtimepath, 'autoload/which_key.vim'))
  call which_key#register('<Space>', 'g:which_key_map', 'n')
  nnoremap <silent> <Leader> :<C-u>WhichKey '<Space>'<CR>
endif

let g:airline_theme='dark'

augroup airline_split
  autocmd!
  autocmd User AirlineAfterTheme highlight! link StatusLine Normal
  autocmd User AirlineAfterTheme highlight! link StatusLineNC Normal
augroup END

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
  autocmd FileType go,python,rust nmap <buffer> <Bslash>rn <Plug>(coc-rename)
  autocmd FileType go,python,rust nmap <buffer> gI <Plug>(coc-implementation)
  autocmd FileType go,python,rust nmap <buffer> gy <Plug>(coc-type-definition)
  autocmd FileType go,python,rust nnoremap <buffer> <silent> K :call CocActionAsync('doHover')<CR>
  autocmd FileType go,python,rust nmap <buffer> [d <Plug>(coc-diagnostic-prev)
  autocmd FileType go,python,rust nmap <buffer> ]d <Plug>(coc-diagnostic-next)
  autocmd FileType go,python,rust nmap <buffer> [g <Plug>(coc-diagnostic-prev)
  autocmd FileType go,python,rust nmap <buffer> ]g <Plug>(coc-diagnostic-next)
  autocmd FileType go,python,rust inoremap <buffer> <silent><expr> <C-y> coc#pum#visible() ? coc#pum#confirm() : "\<C-y>"
  autocmd FileType go,python,rust inoremap <buffer> <silent><expr> <Tab> coc#pum#visible() ? coc#pum#confirm() : "\<Tab>"
augroup END
