" Usage:
"   vim --clean --not-a-term -S runtest.vim -c "qa!"
"
" runtest.vim uses runtestfile.vim to run all test files in testdir/, each one
" in its own Vim.
"
" runtestfile.vim and testdir/ must be present in the current directory.
"
" A test file must be named test_*.vim and must define Test_* functions.
"
" In these Test_* functions:
"   Use the assert_ functions to check.
"   Use :defer and writefile(..., 'D') to clean up.
"
" Environment variables:
"   $TEST_FILTER  run only Test_* functions matching this pattern
"   $KRL_PLUGIN   directory of the plugin to test, default is ..
"
" The exit code of runtest.vim is 0 if there are no errors, and 1 if there
" were errors.
" Errors are logged in errors.txt.


" init
set nomore
" Stays in errors.txt if the run gets aborted
call writefile( [ 'Test run not finished' ], 'errors.txt' )
let s:timeout = 60 " Seconds until a test file is considered stuck.
let s:errors = []
let s:testCount = 0


" populate s:plugin with a full path, we cannot rely on a relative path to
" stay valid over the whole run of all tests. Hence fnamemodify().
let s:plugin = fnamemodify( empty( $KRL_PLUGIN ) ? '..' : $KRL_PLUGIN, ':p' )
if !filereadable( s:plugin .. '/ftplugin/krl.vim' )
  " Plugin directory invalid. Exit early.
  call writefile( [ 'Plugin not found in: ' .. s:plugin ], 'errors.txt' )
  cquit
endif
" Trim trailing / (or \) after filereadable(). If done before it may trim a
" nonexistent directory name.
let s:plugin = fnamemodify( s:plugin, ':h' )


" s:RunTests() runs one test file and returns [# of tests, list of errors]
function s:RunTests(testFile) abort
  let l:resultTmpFile = tempname()


  " job_start()
  " --clean:            Start a clean Vim
  " --not-a-term:       Skip the warning and the 2 seconds delay. See also
  "                     in_io... below
  " -n:                 No swap file. A stale swap file must not block the
  "                     next run
  " -S runtestfile.vim: Source runtestfile.vim
  " a:testFile:         This will be opened before runtestfile.vim is sourced
  " env:                Give this Vim these environment variables
  " in_io,
  " out_io,
  " err_io:             Run Vim w/o terminal. No prompt will be answered by
  "                     user and no output is drawn to a screen.
  let l:job = job_start( [ v:progpath, '--clean', '--not-a-term', '-n', '-S', 'runtestfile.vim', a:testFile ] , {
        \ 'env': {
        \   'KRL_PLUGIN':     s:plugin,
        \   'KRL_RESULTFILE': l:resultTmpFile,
        \ },
        \ 'in_io': 'null', 'out_io': 'null', 'err_io': 'null'} )


  let l:starttime = reltime()
  while job_status(l:job) ==# 'run'
    " Job time out
    if reltimefloat( reltime(l:starttime) ) > s:timeout
      call job_stop( l:job, 'kill' )
      return [ 0, [ 'Stopped after ' .. s:timeout .. ' seconds' ] ]
    endif
    sleep 10m
  endwhile


  " Job finished without resultTmpFile
  if !filereadable(l:resultTmpFile)
    return [ 0, [ 'Vim exited early, exit code: ' .. job_info(l:job).exitval ] ]
  endif

  " Job finished with resultTmpFile. Format see header of runtestfile.vim
  let l:lines = readfile(l:resultTmpFile)
  call delete(l:resultTmpFile)
  return [ str2nr( l:lines[0] ), l:lines[1:] ]
endfunction


" See :h glob() for ..., 0, 1 ('su' and 'wig' apply and result as list)
for s:testFile in glob( 'testdir/test_*.vim', 0, 1 )
  echo s:testFile
  let [ s:newTestCount, s:newErrors ] = s:RunTests(s:testFile)
  let s:testCount += s:newTestCount
  if !empty(s:newErrors)
    " Title
    call add( s:errors, s:testFile .. ':' )
    " Indent error lines
    call extend( s:errors, map( s:newErrors, '"  " .. v:val' ) )
  endif
endfor
" With $TEST_FILTER most files will run 0 tests, hence after the for loop
if s:testCount == 0 && empty(s:errors)
  call add( s:errors, 'No tests executed' )
endif


if empty(s:errors)
  call delete('errors.txt')
  echo s:testCount .. ' tests passed'
else
  call writefile( s:errors, 'errors.txt' )
  " have make and CI report an error
  cquit
endif

" vim:sw=2 sts=2 et
