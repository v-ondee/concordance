# The recording of `examples/search` shown in the README. From the root of the repository:
#   blood build search.main --release -o /tmp/concordance-search && vhs media/example.tape

Output media/example.gif

Require "/tmp/concordance-search"

Set Shell zsh
Set FontSize 18
Set Width 960
Set Height 580
Set Padding 16
Set Framerate 20
Set Theme { "name": "concordance", "background": "#1d1a16", "foreground": "#f2ecdf", "cursor": "#e0435a", "black": "#1d1a16", "red": "#e0435a", "green": "#a8b56b", "yellow": "#d9b45f", "blue": "#8aa3b8", "magenta": "#c58fa6", "cyan": "#8fb5ab", "white": "#f2ecdf", "brightBlack": "#8a8073", "brightRed": "#ff6b7f", "brightGreen": "#bccb7e", "brightYellow": "#ecc975", "brightBlue": "#a3bcd0", "brightMagenta": "#dba6bd", "brightCyan": "#a7cdc3", "brightWhite": "#ffffff" }
Set TypingSpeed 140ms

Hide
Type "/tmp/concordance-search examples/search/sample" Enter
Sleep 1s
Show

Sleep 1s
Type "watr"
Sleep 2s
Escape
Sleep 500ms
Type "tag:weekend fri"
Sleep 1500ms
Tab
Sleep 1800ms
Escape
Sleep 500ms
Type "свекла"
Sleep 1800ms
Down
Sleep 700ms
Enter
Sleep 2500ms
Escape
Sleep 1s
