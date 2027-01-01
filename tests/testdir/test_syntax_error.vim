" Tests the error highlight with krlErrorTest.src
"
" A comment below a line marks where the error must be, from \ to /. A sole \
" marks a single character.
" Valid examples of marks:
"   \ ERROR /
"   \ERROR/
"   \ERR/
"   \E/
"   \/
"   \
"
" Valid text behind the mark:
"   \ERR/ NOHL    the marked text must have no highlight at all
"   \ERR/ TODO    not highlighted as error yet, any text may follow
"
" Any other text behind the mark will result in a failed test because of
" invalid format of the tested file.
"
" Anything not marked in the line below it must not be an error.


let s:file = 'testdir/resource_Syntax/krlErrorTest.src'
call assert_true( filereadable(s:file), 'File not found: ' .. s:file )


" Returns the columns which are marked in the comment a:lnum.
" a:suffix is the pattern for the text behind the mark.
function s:MarkedColumns(lnum, suffix) abort
  let l:pattern = '^\s*;\s*\zs\\\%(\s*\%[ERROR]\s*/\)\?\ze' .. a:suffix .. '$'
  let [ l:marker, l:start, l:end ] = matchstrpos( getline(a:lnum), l:pattern )
  return empty(l:marker) ? [] : range( l:start + 1, l:end )
endfunction


" Returns the highlight group, e.g. 'Error', or '' without highlight
function s:Highlight(lnum, col) abort
  return synIDattr( synIDtrans( synID(a:lnum, a:col, 1) ), 'name' )
endfunction


function Test_syntax_error()
  execute 'edit' s:file
  for l:lnum in range( 1, line('$') )
    let l:columns = range( 1, col([l:lnum, '$']) - 1 )
    let l:errors = filter( l:columns, 's:Highlight(l:lnum, v:val) ==# "Error"' )
    call assert_equal( s:MarkedColumns( l:lnum + 1, '' ), l:errors, l:lnum .. ': ' .. getline(l:lnum) )
  endfor
endfunction


function Test_syntax_nohl()
  execute 'edit' s:file
  for l:lnum in range( 1, line('$') )
    for l:col in s:MarkedColumns( l:lnum + 1, '\s*NOHL' )
      call assert_equal( '', s:Highlight(l:lnum, l:col), l:lnum .. ': ' .. getline(l:lnum) )
    endfor
  endfor
endfunction


" Finds typos in the marks. A comment which starts with \ must be a mark.
function Test_syntax_markers()
  let l:pattern = '^\s*;\s*\\\%(\s*\%[ERROR]\s*/\)\?\%(\s*NOHL\|\s*TODO.*\)\?$'
  execute 'edit' s:file
  for l:lnum in range( 1, line('$') )
    if getline(l:lnum) =~# '^\s*;\s*\\'
      call assert_match( l:pattern, getline(l:lnum), l:lnum )
    endif
  endfor
endfunction

" vim:sw=2 sts=2 et
