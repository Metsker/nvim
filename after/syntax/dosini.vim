" Stock dosini paints everything past '=' as one string. These .conf files pack
" comma-separated fields in there (bind=SUPER,r,act / windowrule=appid:mpv,width:0.75).
syn case match

syn clear dosiniValue
syn match dosiniValue "=\zs.*" contains=confMod,confField,confNumber,confComma

syn match confComma  ","                                      contained
syn match confField  "[A-Za-z_][A-Za-z0-9_.-]*\ze:"           contained
syn match confNumber "\<\d\+\%(\.\d\+\)\=\>"                  contained
syn match confMod    "\<\%(SUPER\|CTRL\|ALT\|SHIFT\|NONE\)\>" contained

hi def link confComma  Delimiter
hi def link confField  Identifier
hi def link confNumber Number
hi def link confMod    Special
