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

### Control plane: Lenovo ThinkPad X1 Extreme Gen 2 (2020, type 20QV)

- **CPU:** Intel Core i7, 9th gen (exact model to read once it boots)
- **RAM:** 2 SO-DIMM slots, DDR4 (size to read once it boots)
- **Disks:** 2 M.2 NVMe slots
- **GPU:** NVIDIA GTX 1650 Max-Q (not used by the cluster)
- **Network:** no Ethernet port: needs a USB-C 2.5GbE adapter (Realtek RTL8156B)
- **Ports:** 2 x Thunderbolt 3, 2 x USB-A, HDMI
- **State:** a broken dual-boot Linux install (kernel panic, `VFS: Unable to mount root fs on unknown-block(0,0)`). To be wiped.

### Ops box: Mac mini (2024)

- Apple M4, 24 GB unified memory, 256 GB SSD, built-in Ethernet (Gigabit unless it has the 10GbE option), macOS 26.
- Apple Silicon, so it can't run Talos on bare metal.
- Role: the ops box outside the cluster. Monitoring and alerting live here so they keep working when the cluster breaks, which the outage drills depend on. It is also the admin and jump host (talosctl, kubectl, the drill tooling) and draws a few watts idle, so it stays on.
- Later, optional (Phase 2): a Talos VM on it as a third control-plane node, for etcd quorum and HA practice for the CKA.

### Power: Powervar Synergy III UPS (ACDEF700-11)

- 700 VA / 630 W, 120 V, 6 outlets (3 in a programmable group), USB port and a slot for a network card
- Sealed lead-acid battery of unknown age; test or replace it before relying on it

### Network

- **Modem:** Hitron CODA56 (DOCSIS 3.1 cable, 2.5GbE port)
- **Gateway:** UniFi Cloud Gateway Max (2.5GbE WAN + 4 x 2.5GbE LAN), can carry a separate VLAN for the lab
- **Wi-Fi:** UniFi U7 Pro XG (Wi-Fi 7, 10GbE uplink) on a PoE injector

### Collecting the inventory

On each machine, run one line and paste the output to Claude. Neither script collects serial numbers or MAC addresses.

- Linux, or a live USB: `curl -fsSL https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.sh | bash` (add `sudo -v` first to include RAM slots)
- Windows, in PowerShell: `irm https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.ps1 | iex` (copies the result to the clipboard)
- Router and switch: a photo of the model label and of the ports.

## Layout

Which machine does what: control plane, workers, GPU node.

## Bootstrap

How to rebuild everything from this repo with one command.
