" Vim file type detection file
" Language: Kuka Robot Language
" Maintainer: Patrick Meiser-Knosowski <knosowski@graeffrobotics.de>
" Version: 3.1.0
" Last Change: 19. Dec 2026
" Credits:
"

if has('nvim')
  " Neovim detects KRL files itself.
  finish
endif

let s:keepcpo = &cpo
set cpo&vim

" Vim's own detection (filetype.vim) handles files with content and the
" g:filetype_src and g:filetype_dat variables. This ftdetect/krl.vim file adds
" empty and new files, and extensions in mixed case like *.sRc on case
" sensitive file systems. No :au! here, it would delete Vim's autocommands
" with the same pattern. No augroup either, see :h ftdetect.

au BufNewFile,BufRead *.src\c
      \  if !exists('g:filetype_src') && nextnonblank(1) == 0
      \|   setf krl
      \| else
      \|   call dist#ft#FTsrc()
      \| endif

au BufNewFile,BufRead *.dat\c
      \  if !exists('g:filetype_dat') && nextnonblank(1) == 0
      \|   setf krl
      \| else
      \|   call dist#ft#FTdat()
      \| endif

au BufNewFile,BufRead *.sub\c
      \  if nextnonblank(1) == 0
      \|   setf krl
      \| endif

let &cpo = s:keepcpo
unlet s:keepcpo

" vim:sw=2 sts=2 et
