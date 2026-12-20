# Fills the ${...} placeholders in files/ascii_text.tpl.
KERNEL_V=$(uname -r)
WM_TEXT=SWAY
WM_VERSION=$(sway --version | grep -Eo '[0-9.]+' | head -n 1)
RAM_TOTAL=$(awk '/MemTotal/ {print $2}' /proc/meminfo)
LAPTOP_MODEL=$(cat /sys/devices/virtual/dmi/id/product_version)
export KERNEL_V WM_TEXT WM_VERSION RAM_TOTAL LAPTOP_MODEL

envsubst < "$GREETING_FILES/ascii_text.tpl"
