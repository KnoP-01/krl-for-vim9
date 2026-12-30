func Test_fold_only_motions_by_default()
  unlet! g:krlFoldLevel
  new test.src
  setf krl
  call setline( 1, [
        \ 'DEF test()',
        \ ';FOLD my fold',
        \ 'x = 1',
        \ ';ENDFOLD (my fold)',
        \ ';FOLD PTP P1 Vel=100 % PDAT1 Tool[1] Base[0];%{PE}',
        \ 'PTP XP1',
        \ ';ENDFOLD',
        \ 'END' ] )
  normal! zx
  call assert_equal( [0, 0, 0, 0, 1, 1, 1, 0], map( range(1, line('$')), 'foldlevel(v:val)' ) )
  " The fold of the motion is closed
  call assert_equal( [-1, -1, -1, -1, 5, 5, 5, -1], map( range(1, line('$')), 'foldclosed(v:val)' ) )
  bwipe!
endfunc
