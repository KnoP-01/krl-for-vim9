" Test 'suffixes'
function s:CheckFileNameComplete( extensions ) abort
  for l:ext in a:extensions
    let l:testfilename = 'testfile.' .. l:ext

    " An empty file is enough, important is the file's name.
    call writefile( [''], l:testfilename, 'D' )

    set filetype=krl
    call feedkeys( ":e testf\<TAB>\<CR>", 'tx' )
    call assert_equal( l:testfilename, expand('%'), 'File name completion should complete .' .. l:ext )

    %bwipe!
  endfor
endfunction
function Test_suffixes() abort
  " Don't mix lower case, camel case and upper case like in Test_suffixesadd().
  " This might fail, because .SUB/.Sub comes before .src.
  call s:CheckFileNameComplete( [ 'dat', 'sub', 'src' ] )
  call s:CheckFileNameComplete( [ 'Dat', 'Sub', 'Src' ] )
  call s:CheckFileNameComplete( [ 'DAT', 'SUB', 'SRC' ] )
endfunction


" Test 'suffixesadd'
function s:CheckGf( extensions )
  for l:ext in a:extensions
    let l:findfilename = 'findthis.' .. l:ext

    " An empty file is enough, important is the file's name.
    call writefile( [''], l:findfilename, 'D' )

    split test.src
    normal jwgf
    call assert_equal( l:findfilename, expand('%'), 'gf should find .' .. l:ext )

    " bwipe clears everything, including the jump mark ".
    " defaults.vim cannot jump there when opening test.src again.
    %bwipe!
  endfor
endfunction
function Test_suffixesadd() abort
  call writefile( [
        \'def test()', 
        \'  findthis()', 
        \'end'
        \], 'test.src', 'D' )

  " On the first run of s:CheckGf() only the .dat file exists. On the second
  " run the .sub is present too and should get prio over .dat. Last .dat, .sub
  " and .src are present and .src should get prio over the other two.
  call s:CheckGf( [ 'dat', 'Sub', 'SRC' ] )
  call s:CheckGf( [ 'Dat', 'SUB', 'src' ] )
  call s:CheckGf( [ 'DAT', 'sub', 'Src' ] )
endfunction

" vim:sw=2 sts=2 et
