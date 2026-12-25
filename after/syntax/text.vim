" Restrained typographic highlights for plain .txt buffers.
if exists("b:current_syntax")
	finish
endif

syntax match ProseRule /^\s*[-=_*]\{3,\}\s*$/ contains=@NoSpell
syntax match ProseMarker /^\s*\zs\%([-*•]\|[0-9]\+[.)]\)\ze\s/ contains=@NoSpell
syntax match ProseLabel /^\s*\zs[^[:space:][:punct:]][^[:punct:]\n]\{0,28\}:\ze\%(\s\|$\)/ contains=@Spell
syntax match ProseQuote /"[^"\n]\{1,200\}"/ oneline contains=@Spell,ProseUrl,ProseCode
syntax match ProseQuote /“[^”\n]\{1,200\}”/ oneline contains=@Spell,ProseUrl,ProseCode
syntax match ProseQuote /«[^»\n]\{1,200\}»/ oneline contains=@Spell,ProseUrl,ProseCode
syntax match ProseAside /([^()\n]\{1,160\})/ oneline contains=@Spell,ProseUrl,ProseCode
syntax match ProseCode /`[^`]\+`/ oneline contains=@NoSpell
syntax match ProseUrl /https\?:\/\/[^[:space:]<>()\]"']\+/ contains=@NoSpell

let b:current_syntax = "text"
