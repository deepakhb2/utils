alias tx='tmux'
alias txa-s-t='tmux attach-session -t'  # Attach to a session eg. txa-s-t <session>
alias txa-s='tmux attach-session'     # Attach to last session
alias txk-s-t='tmux kill-session -t'
alias txls='tmux ls'
alias txn-s='tmux new -s'             # Create new tmux session eg. txn-s <session>
alias txn='tmux new'
alias txr-n-t='tmux rename-session -t'  # Rename session eg. txr-n-t <old-name> <new-name>

function tx-goto-session() {
  local session="$1"
  shift
  local dir="$(pwd)"

  if [ -n "$TMUX" ]; then
    if ! tmux has-session -t "$session" 2>/dev/null; then
      # Create session in background, starting in current dir
      tmux new-session -s "$session" -c "$dir" -d "$@"
    fi
    # Switch to the session
    tmux switch-client -t "$session"
    
    # If a command was passed and session already existed, 
    # the user probably wants that command running.
    # We can send the command to the session if it's just at a prompt, 
    # but that's risky. Instead, let's just ensure we switch.
  else
    # Not in tmux: attach or create
    tmux attach-session -t "$session" || tmux new-session -s "$session" -c "$dir" "$@"
  fi
}

# Create-or-attach a tmux session (tmux new-session -A -s <name> -c <path>).
# Defaults: name = current dir basename, path = current dir.
# Usage: txn-a                              -> session named after cwd, in cwd
#        txn-a flexipay-card-projects       -> named session, in cwd
#        txn-a flexipay-card-projects ~/projects/flexipay-card-projects/
function txn-a() {
  local dir="${2:-$(pwd)}"
  dir="${dir/#\~/$HOME}"
  local session="${1:-$(basename "$dir")}"
  # tmux converts '.' and ':' in session names to '_'
  session="${session//[.:]/_}"

  if [ -n "$TMUX" ]; then
    # new-session -A can't attach from inside tmux; create detached and switch
    tmux has-session -t "=$session" 2>/dev/null || tmux new-session -d -s "$session" -c "$dir"
    tmux switch-client -t "=$session"
  else
    tmux new-session -A -s "$session" -c "$dir"
  fi
}

# Create-or-attach a tmux session in cards-ai-utils running claude.
# Usage: txn-a-ai-utils <session name>
function txn-a-ai-utils() {
  if [ $# -eq 0 ]; then
    echo "Usage: txn-a-ai-utils <session name>" >&2
    return 1
  fi

  local dir="$HOME/projects/flexipay-card-projects/cards-ai-utils"
  local session="$*"
  # tmux converts '.' and ':' in session names to '_'
  session="${session//[.:]/_}"

  if ! tmux has-session -t "=$session" 2>/dev/null; then
    tmux new-session -d -s "$session" -c "$dir" claude
  fi

  if [ -n "$TMUX" ]; then
    tmux switch-client -t "=$session"
  else
    tmux attach-session -t "=$session"
  fi
}

# Start (or reuse) a tmux session running claude in the current dir.
# Usage: txn-claude PR Review      -> session "PR Review"
#        txn-claude "General Questions"
function txn-claude() {
  if [ $# -eq 0 ]; then
    echo "Usage: txn-claude <session name>" >&2
    return 1
  fi

  local session="$*"
  # tmux converts '.' and ':' in session names to '_'
  session="${session//[.:]/_}"

  if ! tmux has-session -t "=$session" 2>/dev/null; then
    tmux new-session -d -s "$session" -c "$(pwd)" claude
  fi

  if [ -n "$TMUX" ]; then
    tmux switch-client -t "=$session"
  else
    tmux attach-session -t "=$session"
  fi
}
