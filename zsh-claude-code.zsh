# zsh-claude-code — lightweight Claude Code CLI wrappers for zsh
# https://github.com/tani-shi/zsh-claude-code

# --- Configuration -----------------------------------------------------------
: "${ZCC_CLAUDE_CMD:=claude}"
: "${ZCC_TMPDIR:=/tmp}"

# --- precmd hook: save last exit status --------------------------------------
_zcc_save_exit_status() {
  _ZCC_LAST_EXIT=$?
}

# Register at the front of precmd_functions (once)
if (( ! ${precmd_functions[(Ie)_zcc_save_exit_status]} )); then
  precmd_functions=(_zcc_save_exit_status $precmd_functions)
fi

# --- Helper: spinner ---------------------------------------------------------
_zcc_spinner() {
  local chars="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
  while :; do
    for (( i = 0; i < ${#chars}; i++ )); do
      printf "\r%s" "${chars[$((i+1))]}" >&2
      sleep 0.1
    done
  done
}

_zcc_run_claude() {
  setopt local_options no_monitor
  _zcc_spinner &
  local spinner_pid=$!
  local result
  result="$(cd "$ZCC_TMPDIR" && "$ZCC_CLAUDE_CMD" -p "$1")"
  kill "$spinner_pid" 2>/dev/null
  wait "$spinner_pid" 2>/dev/null
  printf "\r \r" >&2
  echo "$result"
}

# --- Helper: require claude command ------------------------------------------
_zcc_require_claude() {
  if ! command -v "$ZCC_CLAUDE_CMD" &>/dev/null; then
    echo "zsh-claude-code: '$ZCC_CLAUDE_CMD' not found. Install Claude Code CLI or set ZCC_CLAUDE_CMD." >&2
    return 1
  fi
}

# --- ask: general-purpose question -------------------------------------------
ask() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: ask <question>" >&2
    return 1
  fi
  _zcc_require_claude || return 1

  _zcc_run_claude "$*"
}

# --- how: suggest a shell command --------------------------------------------
how() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: how <task description>" >&2
    return 1
  fi
  _zcc_require_claude || return 1

  local prompt="Suggest a shell command to: $*
Reply with ONLY the command(s). No explanation, no markdown fences."

  local result
  result="$(_zcc_run_claude "$prompt")"
  # Strip markdown code fences if present
  result="${result#\`\`\`*$'\n'}"
  result="${result%$'\n'\`\`\`}"
  print -z "$result"
}

# --- wtf: explain the last failed command ------------------------------------
wtf() {
  _zcc_require_claude || return 1

  local exit_code="${_ZCC_LAST_EXIT:-0}"
  if [[ "$exit_code" == "0" ]]; then
    echo "The last command succeeded (exit 0). Nothing to explain." >&2
    return 0
  fi

  # Get the last command from history; fc -ln -1 inside wtf returns "wtf",
  # so fall back to the second-to-last entry.
  local last_cmd
  last_cmd="${$(fc -ln -1)## }"
  if [[ "$last_cmd" == "wtf" ]]; then
    last_cmd="${$(fc -ln -2 -2)## }"
  fi

  if [[ -z "$last_cmd" ]]; then
    echo "Could not retrieve the last command from history." >&2
    return 1
  fi

  local prompt="The following shell command failed with exit code $exit_code:
\$ $last_cmd
Explain why it failed and suggest a corrected command."

  _zcc_run_claude "$prompt"
}
