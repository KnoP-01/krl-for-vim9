" Tests 'formatoptions' and 'textwidth'.

" 'textwidth'=54 should be the default (Teach pendant width)
" :help fo-c wraps comments while typing (Vim default)
" :help fo-t must be absent unconditionally, otherwise code lines get wrapped
" :help fo-l don't wrap a line that was already too long when insert started
function Test_default_wrap() abort
  " The first line makes sure that the filetype is detected
  call writefile(
        \[
        \  'def file()',
        \  'if a and long or (code==line) then',
        \  '  ; A comment',
        \  '  ; This comment is longer than 54 characters. It should not get wrapped when we append!',
        \  'endif'
        \],
        \'file.src', 'D' )

  split file.src

  call assert_equal( 54, &textwidth )

  normal jttC and this and that or thisIsAdded then ; it should not wrap
  call assert_equal( 'if a and long or (code==line) and this and that or thisIsAdded then ; it should not wrap', getline('.'), 'Formatting should leave this code line untouched.' )

  normal jA that gets too long must be wrapped at column 54
  call assert_equal( '  ; column 54', getline('.'), 'Formatting should wrap this comment.' )

  normal jA Append some more text!
  call assert_equal( '  ; This comment is longer than 54 characters. It should not get wrapped when we append! Append some more text!', getline('.'), 'Formatting should not wrap this already long line.' )

  normal gqq
  call assert_equal( '  ; more text!', getline('.'), 'Formatting explicitly triggered with gqq. Now it should wrap!' )
endfunction


" A 'textwidth' set by the user must not be changed
function Test_user_textwidth_is_kept() abort
  set textwidth=10
  defer execute( 'set textwidth&' )

  call writefile(
        \[
        \  'def file()',
        \  '; This is a long line!'
        \],
        \'file.src', 'D' )

  split file.src

  normal jgqq
  call assert_equal( '; line!', getline('.'), 'Line must get wrapped at text width 10.' )
endfunction


" g:krlFormatComments = 0: comments don't get wrapped
function Test_format_comments_off() abort
  let g:krlFormatComments = 0
  defer execute( 'unlet g:krlFormatComments' )

  call writefile(
        \[
        \  'def file()',
        \  '; A comment',
        \  'this is a very long line, about 45 character.'
        \],
        \'file.src', 'D' )

  split file.src

  normal jA that gets longer than 54 characters must not be wrapped
  call assert_equal( '; A comment that gets longer than 54 characters must not be wrapped', getline('.'), 'Comment must not get wrapped.' )

  setlocal textwidth=76
  normal jA And now we make the line even longer. It should not wrap!
  call assert_equal( 'this is a very long line, about 45 character. And now we make the line even longer. It should not wrap!', getline('.'), 'Code must not get wrapped.' )
endfunction


" :help fo-r insert the current comment leader after hitting <Enter>
" :help fo-o insert the current comment leader after hitting 'o' or 'O'
function Test_auto_comment() abort
  call writefile(
        \[
        \  'def file()',
        \  '; a comment'
        \],
        \'file.src', 'D' )

  split file.src

  execute "normal jA\<CR>"
  call assert_equal( ';', getline('.'), 'Comment must have been continued after i_<CR>.' )

  normal O
  call assert_equal( ';', getline('.'), 'Comment must have been continued after O.' )

  normal o
  call assert_equal( ';', getline('.'), 'Comment must have been continued after o.' )
endfunction


" g:krlAutoComment = 0: comments don't get continued
function Test_auto_comment_off() abort
  let g:krlAutoComment = 0
  defer execute( 'unlet g:krlAutoComment' )

  call writefile(
        \[
        \  'def file()',
        \  '; a comment'
        \],
        \'file.src', 'D' )

  split file.src

  execute "normal jA\<CR>"
  call assert_equal( '', getline('.'), 'Comment must not have been continued after i_<CR>.' )

  normal kO
  call assert_equal( '', getline('.'), 'Comment must not have been continued after O.' )

  normal jo
  call assert_equal( '', getline('.'), 'Comment must not have been continued after o.' )
endfunction


" vim:sw=2 sts=2 et
