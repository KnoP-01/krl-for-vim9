
" Tests 'commentstring'.
" See also :help 'commentstring'.
function Test_commentstring() abort
  " The first line makes sure that the filetype is detected
  call writefile(['def file()', 'one', 'another'], 'file.src', 'D')
  split file.src
  setlocal foldmethod=marker
  " j to put cursor on line 'one'
  normal jVjzf
  call assert_equal('one;{{{', getline(2), 'Fold start after comment expected here')
  call assert_equal('another;}}}', getline(3), 'Fold end after comment expected here')
endfunction

" Tests 'comments'.
" This test also depends on &formatoptions+=j.
function Test_comments_join_lines() abort
  call writefile(['def file()', '; one comment', '; another comment'], 'file.src', 'D')
  split file.src
  normal jJ
  call assert_equal('; one comment another comment', getline('.'), 'Join lines must delete comment leader!')
endfunction

" vim:sw=2 sts=2 et
