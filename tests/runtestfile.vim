" Runs the Test_ functions of one test file, started by runtest.vim.
"
" Writes the number of executed tests to $KRL_RESULTFILE, followed by the
" errors. If the file is missing, runtest.vim knows that Vim exited early.


" --clean switched filetype detection on before the plugin was in
" 'runtimepath', so ftdetect/krl.vim was not read. Switch detection off until
" the plugin is added.
filetype off
let &runtimepath = escape($KRL_PLUGIN, ' ,') .. ',' .. &runtimepath
filetype plugin indent on
syntax on
packadd! matchit


set nomore
set report=9999

let v:errors = [] " Just for clarity. v:errors is empty at this point anyway
let s:testCount = 0


try
  execute 'source ' .. fnameescape( argv(0) )
catch
  call add( v:errors, v:exception .. ' @ ' .. v:throwpoint )
  " Continue, run the Test_ functions defined before the error.
endtry


" Use the output of `:function /^Test_` and map() to populate s:testfunctions
let s:testfunctions = split( execute('function /^Test_'), "\n" )
call map( s:testfunctions, { _, v -> matchstr( v, '\<Test_\w*' ) } )
if empty(s:testfunctions)
  call add( v:errors, 'No Test_ functions found' )
  " No exit needed: the loop below has nothing to do, the error gets written
  " and runtest.vim continues with the next test file.
endif


" Errors from loading the test file. The loop empties v:errors for each test.
let s:errors = copy( v:errors )

for s:test in sort(s:testfunctions)
  if s:test !~# $TEST_FILTER
    continue
  endif
  let s:testCount += 1
  let v:errors = []
  try
    call call( s:test, [] )
  catch
    call add( v:errors, v:exception .. ' @ ' .. v:throwpoint )
  endtry
  if !empty(v:errors)
    call add( s:errors, s:test .. '():' )
    call extend( s:errors, v:errors )
  endif
  silent! %bwipe!
endfor

" Format is read by s:RunTests() in runtest.vim: test count, then the errors
call writefile( [ s:testCount ] + s:errors, $KRL_RESULTFILE )
qa!

" vim:sw=2 sts=2 et
