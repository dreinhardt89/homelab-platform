# homelab-platform

A home Kubernetes cluster built entirely from git: GitOps-managed, with a GPU node for serving and training models, and full observability.

## Hardware

Inventory: model, year, CPU, RAM, disks, GPU and network for each machine.

Collected with `scripts/inventory.sh` (Linux) or `scripts/inventory.ps1` (Windows); see [Collecting the inventory](#collecting-the-inventory).

### Workstation: MacBook Pro 14" (2024, Mac16,8), not a cluster node

- **CPU:** Apple M4 Pro, 14 cores (10 performance, 4 efficiency)
- **RAM:** 48 GB unified
- **Disk:** 1 TB SSD
- **Network:** Wi-Fi only; no Ethernet port
- **Ports:** Thunderbolt 5 (up to 120 Gb/s)

### GPU node: MSI Titan 18 HX AI (2025, A2XWJG)

- **CPU:** Intel Core Ultra 9 285HX, 24 cores / 24 threads (8P + 16E), VT-x on
- **RAM:** 64 GB DDR5-6400 (2 x 32 GB, both slots used; max 96 GB)
- **Disk:** 8 TB NVMe (WD_BLACK SN850X); 3 more M.2 NVMe slots free
- **GPU:** NVIDIA RTX 5090 Laptop, 24 GB GDDR7 (Blackwell: needs NVIDIA's open kernel modules)
- **Network:** Realtek 2.5GbE; Intel BE200 Wi-Fi 7
- **Ports:** 2 x Thunderbolt 5, HDMI 2.1, 3 x USB-A
- **Power:** 400 W charger; battery at about 84% of design capacity. Cap charging at 60-80% for always-on use
- **Notes:** no "power on after AC loss" setting, so it needs a manual boot after an outage

### Node 2: Lenovo ThinkPad (model to confirm from the bottom label)

- Intel Core i7. Currently fails to boot: a broken dual-boot Linux install (kernel panic, `VFS: Unable to mount root fs on unknown-block(0,0)`). To be wiped.
- Specs to collect once it boots from a live USB.

### Power: Powervar Synergy III UPS (ACDEF700-11)

- 700 VA / 630 W, 120 V, 6 outlets (3 in a programmable group), USB port and a slot for a network card
- Sealed lead-acid battery of unknown age; test or replace it before relying on it

### Network

- **Modem:** Hitron CODA56 (DOCSIS 3.1 cable, 2.5GbE port)
- **Gateway:** UniFi Cloud Gateway Max (2.5GbE WAN + 4 x 2.5GbE LAN), can carry a separate VLAN for the lab
- **Wi-Fi:** UniFi access point on a PoE injector (model to confirm)

### Collecting the inventory

On each machine, run one line and paste the output to Claude. Neither script collects serial numbers or MAC addresses.

- Linux, or a live USB: `curl -fsSL https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.sh | bash` (add `sudo -v` first to include RAM slots)
- Windows, in PowerShell: `irm https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.ps1 | iex` (copies the result to the clipboard)
- Router and switch: a photo of the model label and of the ports.

## Layout

Which machine does what: control plane, workers, GPU node.

## Bootstrap

How to rebuild everything from this repo with one command.
