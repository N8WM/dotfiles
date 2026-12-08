export HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
export HISTSIZE=10000000
export SAVEHIST=10000000

setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY  # write each command right away (each window keeps its own history)
setopt HIST_IGNORE_DUPS    # skip a command identical to the one before it
setopt HIST_IGNORE_SPACE   # a leading space keeps a command out of history
