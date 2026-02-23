# zsh-claude-code

Lightweight zsh wrapper functions for [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code).

Provides three commands — `ask`, `how`, and `wtf` — that invoke Claude **without** project context, so you can get quick answers from anywhere in your terminal.

## Requirements

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code) installed and authenticated

## Installation

### Sheldon

```toml
[plugins.zsh-claude-code]
github = "tani-shi/zsh-claude-code"
```

Then reload:

```zsh
sheldon lock && eval "$(sheldon source)"
```

### zinit

```zsh
zinit light tani-shi/zsh-claude-code
```

### Manual

```zsh
source /path/to/zsh-claude-code/zsh-claude-code.zsh
```

## Usage

### `ask <question>`

Ask Claude a general question.

```zsh
ask "what is the difference between grep and ripgrep?"
```

### `how <task>`

Get a shell command suggestion (no explanation, just the command).

```zsh
how "list files sorted by size"
how "find all TODO comments in this project"
```

### `wtf`

Explain why the last command failed and suggest a fix.

```zsh
$ git rebase --onto main feature
# ... error ...
$ wtf
```

## Configuration

| Variable | Default | Description |
|---|---|---|
| `ZCC_CLAUDE_CMD` | `claude` | Path to the Claude CLI binary |
| `ZCC_TMPDIR` | `/tmp` | Working directory for Claude (avoids project context) |

Example:

```zsh
export ZCC_CLAUDE_CMD="$HOME/.local/bin/claude"
```

## License

MIT
