" Tests 'iskeyword'.

function Test_iskeyword() abort
  " The first line makes sure that the filetype is detected
  call writefile([
          \'&ACCESS RVO',
          \'def file()',
          \'$SYSVAR = #ENUM'
        \], 'file.src', 'D')
  split file.src
  normal diw
  call assert_equal(' RVO', getline(1), '&ACCESS must have been deleted by diw.')
  normal jj0diw
  call assert_equal(' = #ENUM', getline(3), '$SYSVAR must have been deleted by diw.')
  normal $diw
  call assert_equal(' = ', getline(3), '#ENUM must have been deleted by diw.')
endfunction

function Test_iskeyword_off() abort
  let g:krlKeyWord = 0
  defer execute('unlet g:krlKeyWord')
  call writefile([
          \'&ACCESS RVO',
          \'def file()',
          \'$SYSVAR = #ENUM'
        \], 'file.src', 'D')
  split file.src
  normal diw
  call assert_equal('ACCESS RVO', getline(1), 'Only & must have been deleted by diw.')
  normal jj0diw
  call assert_equal('SYSVAR = #ENUM', getline(3), 'Only $ must have been deleted by diw.')
  normal $diw
  call assert_equal('SYSVAR = #', getline(3), 'ENUM must have been deleted by diw.')
endfunction

" vim:sw=2 sts=2 et
