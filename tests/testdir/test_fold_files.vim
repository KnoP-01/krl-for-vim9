source testdir/resource_Folding/folds.vim

func Test_fold_files()
  let l:files = glob( 'testdir/resource_Folding/*.s[ru][cb]', 0, 1 )
  call assert_notequal( [], l:files )
  for l:file in l:files
    let l:expected = readfile( l:file .. '.folds' )
    let l:actual = ClosedFolds( l:file )
    " Report only the lines that differ, not both lists
    call assert_equal( [], filter( copy(l:expected), 'index(l:actual, v:val) < 0' ), l:file .. ' missing' )
    call assert_equal( [], filter( copy(l:actual), 'index(l:expected, v:val) < 0' ), l:file .. ' unexpected' )
  endfor
endfunc
