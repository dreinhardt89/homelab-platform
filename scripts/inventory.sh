#!/usr/bin/env bash
# Prints this machine's hardware as a Markdown section for the README's Hardware table.
# Linux only, including a live USB. No serial numbers or MAC addresses.
# Run:  curl -fsSL https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.sh | bash
# Then paste the output to Claude. It is also saved to ./inventory-<hostname>.md.
set -uo pipefail

dmi() { cat "/sys/class/dmi/id/$1" 2>/dev/null | sed 's/[[:space:]]*$//'; }
have() { command -v "$1" >/dev/null 2>&1; }

host=$(hostname)
out="inventory-${host}.md"
{
  echo "### ${host}"
  echo
  echo "- **Model:** $(dmi sys_vendor) $(dmi product_name) $(dmi product_version)"
  echo "- **Firmware date (about the model year):** $(dmi bios_date)"
  echo "- **OS:** $( (. /etc/os-release 2>/dev/null && echo "$PRETTY_NAME") || uname -sr), kernel $(uname -r)"

  cpu=$(lscpu 2>/dev/null | sed -n 's/^Model name:[[:space:]]*//p' | head -1)
  cores=$(lscpu -p=core 2>/dev/null | grep -v '^#' | sort -u | wc -l)
  threads=$(nproc 2>/dev/null)
  virt=$(grep -Eqw 'vmx|svm' /proc/cpuinfo && echo yes || echo no)
  echo "- **CPU:** ${cpu:-unknown}, ${cores} cores / ${threads} threads, virtualization: ${virt}"

  mem_kb=$(awk '/^MemTotal/ {print $2}' /proc/meminfo)
  echo "- **RAM:** $(awk -v k="$mem_kb" 'BEGIN {printf "%.1f GB", k/1024/1024}')"
  if have dmidecode && sudo -n true 2>/dev/null; then
    sudo dmidecode -t memory 2>/dev/null | awk -F': ' '
      /^Memory Device/ {n++}
      /^\tSize:/ {if ($2 ~ /No Module|Not Installed/) empty++; else used[n]=$2}
      /^\tType:/ {type=$2}
      /^\tSpeed:/ && $2 !~ /Unknown/ {speed=$2}
      END {printf "  - Slots: %d, empty: %d, type: %s, speed: %s\n", n, empty, type, speed}'
  else
    echo "  - Slots: run again with sudo to see slots and RAM type (\`sudo -v\` first)"
  fi

  echo "- **Disks:**"
  # key="value" output, because empty columns (NVMe has no TRAN) would shift plain columns
  lsblk -d -n -P -o NAME,SIZE,ROTA,TRAN,MODEL 2>/dev/null | while read -r line; do
    NAME= SIZE= ROTA= TRAN= MODEL=
    eval "$line"
    [[ $NAME =~ ^(loop|zram|sr|ram) ]] && continue
    kind=$([ "$ROTA" = 1 ] && echo HDD || echo SSD)
    [[ $NAME == nvme* ]] && TRAN=nvme
    echo "  - ${SIZE} ${kind} (${TRAN:-?}) ${MODEL}"
  done

  echo "- **GPU:**"
  if have lspci; then
    lspci | grep -Ei 'vga|3d controller|display' | sed 's/^[^ ]* [^:]*: /  - /'
  else
    echo "  - lspci not installed (apt install pciutils)"
  fi
  if have nvidia-smi; then
    nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader | sed 's/^/  - nvidia-smi: /'
  fi

  echo "- **Network:**"
  for dev in /sys/class/net/*; do
    name=$(basename "$dev")
    [ "$name" = lo ] && continue
    [ -e "$dev/device" ] || continue  # skip virtual interfaces
    if [ -d "$dev/wireless" ]; then kind=Wi-Fi; else kind=Ethernet; fi
    state=$(cat "$dev/operstate" 2>/dev/null)
    speed=$(cat "$dev/speed" 2>/dev/null)
    [[ ${speed:-} =~ ^[0-9]+$ && $speed -gt 0 ]] && speed="${speed} Mb/s" || speed="no link"
    echo "  - ${name}: ${kind}, ${state}, ${speed}"
  done

  echo "- **Thunderbolt / USB4:**"
  if ls /sys/bus/thunderbolt/devices/domain* >/dev/null 2>&1; then
    echo "  - $(ls -d /sys/bus/thunderbolt/devices/domain* | wc -l) controller(s)"
  else
    echo "  - none found"
  fi
  if have lsusb; then
    echo "  - USB root hubs: $(lsusb 2>/dev/null | grep -c 'root hub')"
  fi
  echo "- **Free ports (count them yourself):** Ethernet: ?, USB-C/Thunderbolt: ?"
} | tee "$out"
echo
echo "Saved to $out"
