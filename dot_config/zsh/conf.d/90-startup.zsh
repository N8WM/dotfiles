# Startup commands (only when output goes to a real terminal, not to
# scripts or tools that start an interactive shell)
if [[ -t 1 ]]; then
  echo
  if command -v fastfetch >/dev/null 2>&1; then
    fastfetch
  fi
  echo
fi
