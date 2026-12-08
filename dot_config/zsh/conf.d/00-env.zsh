# Correctly display UTF-8 with combining characters
if [[ "${LC_ALL:-${LC_CTYPE:-$LANG}}" == *UTF-8* ]]; then
  setopt COMBINING_CHARS
fi

export HOMEBREW_NO_ENV_HINTS=1

# Allow `# comments` in typed or pasted commands
setopt INTERACTIVE_COMMENTS
