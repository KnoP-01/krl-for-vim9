func Test_endfold_below_endfold_of_motion()
  let g:krlFoldLevel = 1
  defer execute( 'unlet g:krlFoldLevel' )
  new test.src
  setf krl
  call setline( 1, [
        \ 'DEF test()',
        \ ';FOLD my fold',
        \ ';FOLD PTP P1 Vel=100 % PDAT1 Tool[1] Base[0];%{PE}',
        \ 'PTP XP1',
        \ ';ENDFOLD',
        \ ';ENDFOLD (my fold)',
        \ 'x = 1',
        \ 'END' ] )
  normal! zx
  call assert_equal( [0, 0, 1, 1, 1, 0, 0, 0], map( range(1, line('$')), 'foldlevel(v:val)' ) )
  bwipe!
endfunc
