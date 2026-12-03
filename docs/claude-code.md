# Claude Code

## Newline

Shift+Enter does not insert a newline. Use `Ctrl+J`.

Ptyxis (VTE) sends Shift+Enter as the same `\r` as Enter and supports neither the Kitty keyboard
protocol nor modifyOtherKeys. Neither herdr nor Claude Code settings can tell them apart.

| Method        | How                                   |
| ------------- | ------------------------------------- |
| `Ctrl+J`      | Inserts a newline directly            |
| `\` + Enter   | Type `\` at the end of the line, then Enter |

To use Shift+Enter, switch to a terminal that supports the Kitty protocol (Ghostty, kitty, WezTerm, foot, etc.).
