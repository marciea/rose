---
authors: 
  - marciea
date: 2026-10-22
---

# IP-Plan
![Current logical network topology](https://github.com/marciea/rose/blob/main/docs/assets/images/logical-topology.gif?raw=true) 

![meow](../assets/images/logical-topology.gif)

## Home network

> **192.168.1.0/24**

### DHCP reservation

This table has ranges for IPs that have been taken out of the automatic DHCP pool.

| Range     | Purpose                     |
| --------- | --------------------------- |
| `.1`      | Router                      |
| `.2–.9`   | Infrastructure and services |
| `.10–.19` | Personal devices            |

### Allocated

| Network (IP) Address | Nickname      | Hostname                   | Hardware                 |
| -------------------- | ------------- | -------------------------- | ------------------------ |
| .2                   | `bulletproof` | `phy-home-srv-ubnt-tsr-01` | Lenovo Ideapad 100s      |
| .4                   | `kisses`      | `phy-home-srv-fw-01`       | ThinkCentre M710q Tiny   |
| .10                  | `Halos`       | `Halos`                    | MacBook Pro 16" (M1 Max) |
| .11                  | `Venom`       | `Venom`                    | Custom PC                |
### Current protections

- FW rule for blocking LAN -> WAN + LAB +FW rule for blocking LAB -> WAN + LAN
   - This is to prevent any management interfaces from being interacted with from the Rose or Lab network (e.g. router and switch management page).
- Separate IoT network
  - A symptom of activating the 6GHz band, but works great anyway.
  
>[!note] 
>More complex isolation will likely be introduced if my intentions for this home lab necessitate it (e.g. malware analysis).

---

## Rose network

>192.168.20.0/24

### Rose network categories

Because of possible sizing of the network I felt that there needed to be the introduction of "categories".

| Address/range | Purpose                                        | Example                                              |
| ------------- | ---------------------------------------------- | ---------------------------------------------------- |
| `.1`          | Gateway/firewall                               | OPNsense LAN                                         |
| `.2–.9`       | Network infrastructure and existing exceptions | Something like a reverse proxy for services if done. |
| `.10–.19`     | Dedicated administration devices               | Future lab administration workstation                |
| `.20–.29`     | Hypervisor management                          | Wolves at `.20`; other Proxmox hosts as deployed     |
| `.30–.39`     | Shared infrastructure services                 | DNS, reverse proxy, remote-access gateway            |
| `.40–.59`     | Self-hosted applications                       | Forgejo, Wiki.js, dashboards                         |
| `.60–.79`     | Monitoring and security infrastructure         | Monitoring server, log collector, SIEM               |
| `.80–.99`     | Temporary builds and benign experiments        | Test Linux VMs                                       |
| `.100–.199`   | Automatic DHCP pool                            | Ordinary clients and temporary devices               |
| `.200–.254`   | Unallocated expansion                          | Leave unused initially                               |

### Allocated

| Network (IP) Address | Nickname   | Hostname              | Hardware                     |
| -------------------- | ---------- | --------------------- | ---------------------------- |
| `.1`                 | `kisses`   | `phy-home-srv-fw-01`  | ThinkCentre M710q Tiny       |
| `.20`                | `wolves`   | `phy-home-srv-pve-01` | Bosgame P4 Plus mini PC      |
| `.21`                | `beers`    | `phy-home-srv-pve-02` | ThinkCentre M70q Tiny (11DU) |
| `.22`                | `oceans`   | `phy-home-srv-pve-03` | ThinkCentre 720s (SFF)       |
| `.23`                | `Doldrums` | Doldrums (undecided)  | Acer Aspire TC-885           |

---

## Lab network

> 10.0.30.0/24

### Lab network categories

None need established so far, fairly small amount of guests that need to be ran in this environment. At most one machine per category if anything so it does not really matter *to me*. Although if service monitoring becomes something down the line, then It might be a possibility.

### Allocated

| Network (IP) Address | Nickname | Hostname of guest         | Hardware                                        |
| -------------------- | -------- | ------------------------- | ----------------------------------------------- |
| `.2`                 | N/A      | `virt-home-clt-win-01`    | Bosgame P4 Plus mini PC / `phy-home-srv-pve-01` |
| `.3`                 | N/A      | `virt-home-srv-ubnt-01`   | Bosgame P4 Plus mini PC / `phy-home-srv-pve-01` |
| `.4`                 | N/A      | `virt-home-atk-parrot-01` | Bosgame P4 Plus mini PC / `phy-home-srv-pve-01` |
| `.5`                 | N/A      | `virt-home-srv-ubnt-02`   | Bosgame P4 Plus mini PC / `phy-home-srv-pve-01` |
