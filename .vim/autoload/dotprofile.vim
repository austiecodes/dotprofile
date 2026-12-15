function! s:Running(buffer) abort
  return term_getstatus(a:buffer) =~# 'running'
endfunction

function! s:Group() abort
  if !exists('t:terminal_group')
    let t:terminal_group = #{buffers: [], active: -1, editor: -1, saved: {}}
  endif
  let group = t:terminal_group
  if &buftype ==# ''
    let group.editor = win_getid()
  elseif &filetype ==# 'nerdtree' && getwinvar(winnr('#'), '&buftype') ==# ''
    let group.editor = win_getid(winnr('#'))
  endif
  call filter(group.buffers, {_, buf -> s:Running(buf)})
  if index(group.buffers, group.active) < 0
    let group.active = get(group.buffers, -1, -1)
  endif
  return group
endfunction

function! s:TrackFocus() abort
  if exists('t:terminal_group') && index(t:terminal_group.buffers, bufnr()) >= 0
    let t:terminal_group.active = bufnr()
  endif
endfunction

augroup dotprofile_terminals
  autocmd!
  autocmd WinEnter,BufWinEnter * call <SID>TrackFocus()
augroup END

function! s:Setup() abort
  setlocal nobuflisted nonumber norelativenumber signcolumn=no winfixheight
  tnoremap <buffer> <silent> <C-/> <C-w>:call dotprofile#terminal('toggle')<CR>
  tnoremap <buffer> <silent> <Char-31> <C-w>:call dotprofile#terminal('toggle')<CR>
  tnoremap <buffer> <silent> <Char-23>k <C-w>:call dotprofile#return_to_editor()<CR>
endfunction

function! dotprofile#return_to_editor() abort
  let editor = get(get(t:, 'terminal_group', {}), 'editor', -1)
  if win_id2win(editor) && getwinvar(editor, '&buftype') ==# ''
    call win_gotoid(editor)
    return
  endif
  wincmd k
  if &filetype ==# 'nerdtree' && winnr('l') != winnr()
    wincmd l
  endif
endfunction

function! s:Hide(group, visible) abort
  let active = a:group.active
  let windows = {}
  for buf in a:visible
    let windows[bufwinid(buf)] = buf
  endfor
  let a:group.saved = #{layout: winlayout(), windows: windows, sizes: winrestcmd(),
        \ screen: [&columns, &lines]}
  if len(windows) == winnr('$')
    topleft new
  elseif win_id2win(a:group.editor) && has_key(windows, win_getid())
    call win_gotoid(a:group.editor)
  endif
  for id in keys(windows)
    call win_execute(str2nr(id), 'hide')
  endfor
  let a:group.active = active
  let a:group.saved.editors = winlayout()
endfunction

function! s:LiveLayout(node, windows) abort
  let [kind, value] = a:node
  if kind ==# 'leaf'
    let buf = get(a:windows, value, -1)
    return s:Running(buf) ? ['leaf', buf] : []
  endif
  let children = map(copy(value), {_, child -> s:LiveLayout(child, a:windows)})
  call filter(children, {_, child -> !empty(child)})
  return len(children) > 1 ? [kind, children] : get(children, 0, [])
endfunction

function! s:Render(node) abort
  let [kind, value] = a:node
  if kind ==# 'leaf'
    execute 'silent keepalt buffer ' . value
    call s:Setup()
    return
  endif
  let ids = [win_getid()]
  for i in range(1, len(value) - 1)
    let size = kind ==# 'row' ? winwidth(0) : winheight(0)
    let next = size - (size + 1) / (len(value) - i + 1)
    execute 'rightbelow ' . next . (kind ==# 'row' ? 'vsplit' : 'split')
    call add(ids, win_getid())
  endfor
  for i in range(len(ids))
    call win_gotoid(ids[i])
    call s:Render(value[i])
  endfor
endfunction

function! s:Restore(group) abort
  let saved = a:group.saved
  if empty(saved)
    return
  endif
  let layout = s:LiveLayout(saved.layout, saved.windows)
  if !empty(layout)
    let same = saved.editors == winlayout() && saved.screen == [&columns, &lines]
          \ && empty(filter(values(saved.windows), {_, buf -> !s:Running(buf)}))
    botright 12new
    setlocal buftype=nofile bufhidden=wipe nobuflisted
    call s:Render(layout)
    if same
      execute saved.sizes
    endif
  endif
  let a:group.saved = {}
endfunction

function! s:Split(buf, direction) abort
  if a:direction !=# 'below'
    execute 'silent keepalt rightbelow vertical sbuffer ' . a:buf
    return
  endif
  let anchor = win_getid()
  setlocal nowinfixheight
  try
    execute 'rightbelow ' . max([1, winheight(0) / 2]) . 'split'
    execute 'silent keepalt buffer ' . a:buf
  finally
    call setwinvar(anchor, '&winfixheight', 1)
  endtry
endfunction

function! s:Show(group, buf, direction) abort
  let active = a:group.active
  call s:Restore(a:group)
  if !win_gotoid(bufwinid(a:buf))
    let visible = filter(copy(a:group.buffers), {_, buf -> bufwinid(buf) != -1})
    if empty(visible)
      execute 'silent keepalt botright sbuffer ' . a:buf
      resize 12
    else
      call win_gotoid(bufwinid(index(visible, active) >= 0 ? active : visible[-1]))
      call s:Split(a:buf, a:direction)
    endif
  endif
  call s:Setup()
  let a:group.active = a:buf
endfunction

function! dotprofile#terminal(action, ...) abort
  let group = s:Group()
  let visible = filter(copy(group.buffers), {_, buf -> bufwinid(buf) != -1})
  if a:action ==# 'toggle' && !empty(visible)
    call s:Hide(group, visible)
    return
  endif
  let dir = a:0 ? a:1 : getbufvar(group.active, 'terminal_dir', '')
  if empty(dir) || !isdirectory(dir)
    let dir = dotprofile#project_root()
  endif
  let dir = resolve(dir)
  let buf = -1
  if a:action ==# 'toggle'
    let buf = group.active
  elseif a:action ==# 'directory'
    for candidate in group.buffers
      if getbufvar(candidate, 'terminal_dir') ==# dir
        let buf = candidate
        break
      endif
    endfor
  endif
  if buf == -1
    let buf = term_start([&shell], {'cwd': dir, 'hidden': 1, 'term_finish': 'close'})
    if !buf
      echoerr 'Cannot start the terminal.'
      return
    endif
    call setbufvar(buf, 'terminal_dir', dir)
    call add(group.buffers, buf)
  endif
  call s:Show(group, buf, a:action)
endfunction

function! dotprofile#project_root() abort
  let root = trim(system('git rev-parse --show-toplevel'))
  return v:shell_error ? getcwd() : root
endfunction

function! s:Select(buffers, id, choice) abort
  if a:choice < 1
    return
  endif
  let buf = a:buffers[a:choice - 1]
  if !s:Running(buf)
    return
  endif
  let ids = win_findbuf(buf)
  if !empty(ids)
    call win_gotoid(ids[0])
    return
  endif
  for tab in gettabinfo()
    let group = get(tab.variables, 'terminal_group', {})
    if index(get(group, 'buffers', []), buf) >= 0
      execute 'tabnext ' . tab.tabnr
      call s:Show(group, buf, 'right')
      return
    endif
  endfor
  let group = s:Group()
  call add(group.buffers, buf)
  call s:Show(group, buf, 'right')
endfunction

function! dotprofile#list_terminals() abort
  let buffers = sort(filter(term_list(), {_, buf -> s:Running(buf) && getbufvar(buf, '&filetype') !=# 'fzf'}), 'n')
  if empty(buffers)
    echo 'No running terminals.'
    return
  endif
  let lines = []
  for buf in buffers
    let ids = win_findbuf(buf)
    let state = empty(ids) ? 'Hidden' : 'Tab ' . win_id2tabwin(ids[0])[0]
    let dir = fnamemodify(getbufvar(buf, 'terminal_dir', ''), ':~')
    if strdisplaywidth(dir) > &columns - 44
      let dir = pathshorten(dir)
    endif
    call add(lines, printf('%3d  %-8s  %-14s  %s', buf, state, bufname(buf), dir))
  endfor
  call popup_menu(lines, {
        \ 'title': ' Terminals ',
        \ 'highlight': 'CocFloating',
        \ 'callback': function('s:Select', [buffers]),
        \ })
endfunction
