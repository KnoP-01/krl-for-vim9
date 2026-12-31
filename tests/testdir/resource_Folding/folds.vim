" Used by test_fold_files.vim and write_fold_files.vim.

" Closed folds of a:file, one line per fold:
"   krlFoldLevel  foldlevel  first-last  start of the first line
func ClosedFolds(file) abort
  let l:folds = []
  for l:krlFoldLevel in [1, 2]
    let g:krlFoldLevel = l:krlFoldLevel
    execute 'view' fnameescape(a:file)
    if line('$') == 1
      throw 'Missing or empty: ' .. a:file
    endif
    let l:deepest = max( map( range(1, line('$')), 'foldlevel(v:val)' ) )
    for l:level in range(0, l:deepest - 1)
      let &l:foldlevel = l:level
      let l:lnum = 1
      while l:lnum <= line('$')
        let l:end = foldclosedend(l:lnum)
        if l:end > 0
          call add( l:folds, printf( '%d %d %d-%d %s', l:krlFoldLevel, l:level,
                \ l:lnum, l:end, strcharpart( trim( getline(l:lnum) ), 0, 50 ) ) )
          let l:lnum = l:end
        endif
        let l:lnum += 1
      endwhile
    endfor
    bwipe!
  endfor
  unlet g:krlFoldLevel
  return l:folds
endfunc

" vim:sw=2 sts=2 et
