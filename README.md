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

### Collecting the inventory

On each machine, run one line and paste the output to Claude. Neither script collects serial numbers or MAC addresses.

- Linux, or a live USB: `curl -fsSL https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.sh | bash` (add `sudo -v` first to include RAM slots)
- Windows, in PowerShell: `irm https://raw.githubusercontent.com/dreinhardt89/homelab-platform/main/scripts/inventory.ps1 | iex` (copies the result to the clipboard)
- Router and switch: a photo of the model label and of the ports.

## Layout

Which machine does what: control plane, workers, GPU node.

## Bootstrap

How to rebuild everything from this repo with one command.
