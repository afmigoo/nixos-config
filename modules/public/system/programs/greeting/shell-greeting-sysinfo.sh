# Fills the ${...} placeholders in files/ascii_text.tpl.
KERNEL_V=$(uname -r)
WM=${XDG_CURRENT_DESKTOP:-tty}
WM=${WM%%:*}
WM_TEXT=${WM^^}
if [ "$WM" = sway ]; then
  WM_TEXT+=-$(sway --version | grep -Eo '[0-9.]+' | head -n 1)
fi
RAM_TOTAL=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
# shellcheck source=/dev/null
OS_NAME=$(. /etc/os-release; echo "${PRETTY_NAME:-Linux}")
export KERNEL_V WM_TEXT RAM_TOTAL OS_NAME

envsubst < "$GREETING_FILES/ascii_text.tpl"
