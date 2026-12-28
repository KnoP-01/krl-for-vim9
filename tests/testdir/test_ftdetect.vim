" Tests the filetype detection of *.src, *.dat and *.sub files.

let s:fileExtensions = [
      \ 'src',
      \ 'Src',
      \ 'SRC',
      \ 'sub',
      \ 'Sub',
      \ 'SUB',
      \ 'dat',
      \ 'Dat',
      \ 'DAT',
      \]


" Opens a:name and returns its filetype
function s:FtOfFile( name ) abort
  execute 'edit ' .. a:name
  let l:filetype = &filetype
  bwipe!
  return l:filetype
endfunction


" Same, but a:name exists and contains a:lines
function s:FtOfFileWithContent( name, lines ) abort
  call writefile( a:lines, a:name, 'D' )
  return s:FtOfFile( a:name )
endfunction


function Test_with_header() abort
  let l:headers = [
        \ '&ACCESS RVP',
        \ '&REL 2482',
        \ '&COMMENT File comment',
        \ '&PARAM EDITMASK = *',
        \ '&PARAM TEMPLATE = C:\KRC\Roboter\Template\vorgabe',
        \ '&PARAM DISKPATH = KRC:\R1\Program',
        \]

  " One header line. The last one starts with a UTF-8 BOM.
  for l:header in l:headers + [ "\xEF\xBB\xBF&ACCESS RVP" ]
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.src', [ l:header, 'DEF file()' ] ), l:header )
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.sub', [ l:header, 'DEF file()' ] ), l:header )
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.dat', [ l:header, 'DEFDAT file' ] ), l:header )
  endfor

  " All header lines
  call assert_equal( 'krl', s:FtOfFileWithContent( 'file.src', l:headers + [ 'DEF file()' ] ) )
  call assert_equal( 'krl', s:FtOfFileWithContent( 'file.sub', l:headers + [ 'DEF file()' ] ) )
  call assert_equal( 'krl', s:FtOfFileWithContent( 'file.dat', l:headers + [ 'DEFDAT file' ] ) )
endfunction


" Different variations of def/defdat lines
function Test_without_header() abort
  for l:def in [
        \ 'DEF file()',
        \ 'def file',
        \ 'DEF  file ( )',
        \ 'DefFct my_type file',
        \ 'DEFFCT BOOL file( par :in )',
        \ 'deffct int FILE (par:in, par2:out)',
        \ 'GLOBAL DEF file()',
        \ 'Global DEFFCT BOOL file()',
        \]
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.src', [ l:def ] ), l:def )
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.sub', [ l:def ] ), l:def )
  endfor
  for l:def in [
        \ 'DEFDAT file',
        \ 'defdat file',
        \ 'DefDat  file PUBLIC'
        \]
    call assert_equal( 'krl', s:FtOfFileWithContent( 'file.dat', [ l:def ] ), l:def )
  endfor
endfunction


function Test_foreign_content() abort
  " .sub is not covered because Vim does not check the file content of those yet
  call assert_notequal( 'krl', s:FtOfFileWithContent( 'file.src', [ 'int main(void) {' ] ) )
  call assert_notequal( 'krl', s:FtOfFileWithContent( 'file.dat', [ 'int main(void) {' ] ) )
  call assert_notequal( 'krl', s:FtOfFileWithContent( 'file.src', [ '', 'int main(void) {' ] ), 'blank first' )
  call assert_notequal( 'krl', s:FtOfFileWithContent( 'file.dat', [ '', 'int main(void) {' ] ), 'blank first' )
endfunction


function Test_extensions() abort
  " Try krl file extensions with...
  for l:ext in s:fileExtensions
    let l:name = 'file.' .. l:ext

    " ... a nonexistent file
    call assert_equal( 'krl',            s:FtOfFile( l:name ),                     'new ' .. l:name )
    " ... an empty existing file, like after touch a.ext && vim a.ext
    call assert_equal( 'krl', s:FtOfFileWithContent( l:name, [] ),                 'empty ' .. l:name )
    " ... a file with blank lines
    call assert_equal( 'krl', s:FtOfFileWithContent( l:name, [ '', '  ', "\t" ] ), 'blank ' .. l:name )
    " ... a file with a krl header
    call assert_equal( 'krl', s:FtOfFileWithContent( l:name, [ '&ACCESS RVP' ] ),  'krl ' .. l:name )

  endfor
endfunction


function Test_saveas() abort
  for l:ext in [ 'src', 'dat', 'sub' ]

    let l:name = tempname() .. '.' .. l:ext
    defer delete( l:name )

    execute 'saveas ' .. fnameescape( l:name )
    call assert_equal( 'krl', &filetype, 'saveas *.' .. l:ext )

    bwipe!
  endfor
endfunction


" g:filetype_src and g:filetype_dat must always win. See :h filetype-overrule
function Test_filetype_variables() abort
  let g:filetype_src = 'c'
  let g:filetype_dat = 'cpp'

  defer execute( 'unlet g:filetype_src g:filetype_dat' )

  for [ l:ext, l:filetype ] in [
        \ [ 'src', 'c' ],
        \ [ 'Src', 'c' ],
        \ [ 'SRC', 'c' ],
        \ [ 'dat', 'cpp' ],
        \ [ 'Dat', 'cpp' ],
        \ [ 'DAT', 'cpp' ],
        \]
    let l:name = 'file.' .. l:ext

    " Open a nonexistent file
    call assert_equal( l:filetype,            s:FtOfFile( l:name                    ), 'new ' .. l:name )
    " Open an empty existing file, like after touch a.ext && vim a.ext
    call assert_equal( l:filetype, s:FtOfFileWithContent( l:name, []                ), 'empty ' .. l:name )
    " Open a file with content
    call assert_equal( l:filetype, s:FtOfFileWithContent( l:name, [ '&ACCESS RVP' ] ), 'krl ' .. l:name )

  endfor
endfunction

" vim:sw=2 sts=2 et
