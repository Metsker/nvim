; extends

; Upstream captures every bare key as @property and every quoted key as @string, so a
; section header reads like the keys under it and a quoted key like the value beside it.

; [table] and [[array]] headers, brackets included, the way dosini paints [section]
(table "[" @punctuation.special)
(table "]" @punctuation.special)
(table_array_element "[[" @punctuation.special)
(table_array_element "]]" @punctuation.special)
(table (bare_key) @type)
(table (quoted_key) @type)
(table (dotted_key (bare_key) @type))
(table (dotted_key (quoted_key) @type))
(table_array_element (bare_key) @type)
(table_array_element (quoted_key) @type)
(table_array_element (dotted_key (bare_key) @type))
(table_array_element (dotted_key (quoted_key) @type))

; Quoted keys are keys; keybind tables are written that way.
(pair (quoted_key) @property)
(pair (dotted_key (quoted_key) @property))
