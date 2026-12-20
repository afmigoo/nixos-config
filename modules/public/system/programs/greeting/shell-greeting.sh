# Random art from files/art with the system info next to it.
art=$(find "$GREETING_FILES/art" -type f | shuf -n 1)
paste -d ' ' "$art" <(shell-greeting-sysinfo)
