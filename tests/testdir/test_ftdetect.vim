" Tests the filetype detection of *.src, *.dat and *.sub files.
"
" Expected:
" 1. g:filetype_src or g:filetype_dat set: that filetype, always.
" 2. Empty file (nothing but white space): krl.
" 3. Else Vim's own check of the content. *.sub is always krl.

let s:dir = tempname()
call mkdir(s:dir, 'p')
" No trailing separator: a trailing backslash would escape the comma that
" follows in 'runtimepath'.
let s:rtp = substitute(fnamemodify('..', ':p:h'), '\\', '/', 'g')

let s:content = {
      \ 'krl_src': ['&ACCESS RVP', 'DEF foo()', 'END'],
      \ 'krl_dat': ['&ACCESS RVP', 'DEFDAT foo', 'ENDDAT'],
      \ 'def':     ['DEF foo()', 'END'],
      \ 'defdat':  ['DEFDAT foo', 'ENDDAT'],
      \ 'foreign': ['int main(void) {', '}'],
      \ 'zero':    [],
      \ 'blank':   ['', '  ', "\t", ''],
      \ }

" Expected filetype for a file with extension a:ext and content a:kind.
" a:var is the value of g:filetype_src/_dat, '' if unset.
function! s:Expect(ext, kind, var) abort
  if tolower(a:ext) ==# 'sub'
    return 'krl'
  endif
  if a:var !=# ''
    return a:var
  endif
  if a:kind ==# 'foreign'
    return ''
  endif
  return 'krl'
endfunction

function! s:SetVar(ext, var) abort
  unlet! g:filetype_src
  unlet! g:filetype_dat
  if a:var !=# ''
    execute 'let g:filetype_' . tolower(a:ext) . ' = a:var'
  endif
endfunction

function! s:Check(ext, kind, var, how, actual) abort
  let l:msg = printf('*.%s %s, %s, g:filetype_%s=%s', a:ext, a:kind, a:how,
        \ tolower(a:ext), a:var ==# '' ? '(unset)' : a:var)
  let g:failed_count += assert_equal(s:Expect(a:ext, a:kind, a:var), a:actual, l:msg)
endfunction

" Existing file, opened with :edit.
function! s:TestExisting(ext, kind, var) abort
  let l:file = printf('%s/%s_%s.%s', s:dir, a:kind, a:var, a:ext)
  call writefile(s:content[a:kind], l:file)
  call s:SetVar(a:ext, a:var)
  execute 'silent edit ' . fnameescape(l:file)
  call s:Check(a:ext, a:kind, a:var, ':edit existing', &filetype)
  silent! bwipe!
  call delete(l:file)
endfunction

" File that does not exist, opened with :edit.
function! s:TestNew(ext, var) abort
  let l:file = printf('%s/new_%s.%s', s:dir, a:var, a:ext)
  call s:SetVar(a:ext, a:var)
  execute 'silent edit ' . fnameescape(l:file)
  call s:Check(a:ext, 'new', a:var, ':edit new', &filetype)
  silent! bwipe!
endfunction

" Empty buffer without name, written with :saveas.
function! s:TestSaveas(ext, var) abort
  let l:file = printf('%s/saveas_%s.%s', s:dir, a:var, a:ext)
  call s:SetVar(a:ext, a:var)
  enew
  execute 'silent saveas ' . fnameescape(l:file)
  call s:Check(a:ext, 'saveas', a:var, ':saveas', &filetype)
  silent! bwipe!
  call delete(l:file)
endfunction

" File that does not exist, given on the command line: vim new.src
" Runs a second Vim as a job, without a shell in between.
function! s:TestCmdline(ext, var) abort
  let l:file = printf('%s/cmdline_%s.%s', s:dir, a:var, a:ext)
  let l:out = s:dir . '/cmdline.out'
  let l:cmd = [v:progpath, '--clean', '-es',
        \ '--cmd', 'set rtp^=' . escape(s:rtp, ' ,'),
        \ '--cmd', 'filetype on']
  if a:var !=# ''
    let l:cmd += ['--cmd', printf('let g:filetype_%s = "%s"', tolower(a:ext), a:var)]
  endif
  let l:cmd += ['-c', 'call writefile([&filetype], "' . escape(l:out, '\"') . '")',
        \ '-c', 'qa!', l:file]
  let l:job = job_start(l:cmd)
  let l:wait = 0
  while job_status(l:job) ==# 'run' && l:wait < 100
    sleep 50m
    let l:wait += 1
  endwhile
  let l:actual = filereadable(l:out) ? get(readfile(l:out), 0, '') : '(no output)'
  call s:Check(a:ext, 'new', a:var, 'command line', l:actual)
  call delete(l:out)
endfunction

for s:ext in ['src', 'Src', 'SRC', 'dat', 'Dat', 'DAT', 'sub', 'Sub', 'SUB']
  let s:low = tolower(s:ext)
  let s:kinds = ['zero', 'blank', 'foreign']
  let s:kinds += s:low ==# 'dat' ? ['krl_dat', 'defdat'] : ['krl_src', 'def']
  " no g:filetype_sub, so *.sub only without a variable
  for s:var in s:low ==# 'sub' ? [''] : ['', 'c']
    for s:kind in s:kinds
      call s:TestExisting(s:ext, s:kind, s:var)
    endfor
    call s:TestNew(s:ext, s:var)
    call s:TestSaveas(s:ext, s:var)
    call s:TestCmdline(s:ext, s:var)
  endfor
endfor

unlet! g:filetype_src
unlet! g:filetype_dat
call delete(s:dir, 'rf')

" vim:sw=2 sts=2 et
