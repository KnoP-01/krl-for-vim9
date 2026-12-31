" Writes the closed folds of $FOLD_FILE to $FOLD_FILE.folds.
" Called by write_fold_files.bat. Check the folding by hand first!
try
  let s:plugin = fnamemodify( empty($KRL_PLUGIN) ? '..' : $KRL_PLUGIN, ':p' )
  if !filereadable( s:plugin .. '/ftplugin/krl.vim' )
    throw 'Plugin not found in: ' .. s:plugin
  endif
  filetype off
  " :h removes the trailing backslash, it would escape the comma
  let &runtimepath = escape( fnamemodify( s:plugin, ':h' ), ' ,' ) .. ',' .. &runtimepath
  filetype plugin on
  source testdir/resource_Folding/folds.vim
  let s:folds = ClosedFolds($FOLD_FILE)
  if empty(s:folds)
    throw 'No folds found: ' .. $FOLD_FILE
  endif
  call writefile( s:folds, $FOLD_FILE .. '.folds' )
catch
  call writefile( [v:exception], 'errors.txt' )
  cquit
endtry
qa!
