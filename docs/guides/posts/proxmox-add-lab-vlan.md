---
authors: 
  - marciea
date: 2026-12-15

---

# Proxmox VLANs with a Router-on-a-stick OPNSense
<!-- more -->

## Context

I wanted to create a separate subnet from the rose network, feared I'd have to mess around with Proxmox or something, or dedicate a whole host to doing this, vlan aware bridges slipped my mind on Proxmox.

## Environment

### Router

**OS**: OPNsense 26.7.10 

**hostname**: (`phy-home-srv-fw-01.rose.internal`)

### Switch

TP-Link TL-SG108E

---

## Process

>[!notice]
>This is all in the context of *my* homelab, so in order to properly understand the movement and changes, the physical cabling is found [here](https://github.com/marciea/rose/blob/main/docs/assets/images/cabling-topology.png?raw=true) and the network topology is found [here](https://raw.githubusercontent.com/marciea/rose/refs/heads/main/docs/assets/images/logical-topology.png)

1. **Switch.** Add VLAN 30 as tagged on port 1 (`kisses`/`OPNSense`) and on the Bosgame port 4. Keeping VLANs 10 and 20 tagged on port 1. Keeping the Bosgame port untagged in VLAN 20 with PVID 20. Those two ports are the only VLAN 30 members needed for this setup because they connect the Lab gateway and its guests.
2. **OPNsense gateway.** Open **Interfaces -> Devices -> VLAN** and create tag `30` on `em0`. Under **Interfaces -> Assignments**, add the VLAN and enable it as **Lab** with static IPv4 `10.0.30.1/24`. Under **Firewall -> Rules -> Lab**, allowed the traffic Lab clients need.
3. **DHCP.** Under **Services -> Dnsmasq DNS & DHCP -> General**, add **Lab** to the selected interfaces. Under **DHCP Ranges**, add a Lab range such as `10.0.30.2` through `10.0.30.10` and set its **Domain** to `lab.internal`.  The subnet needs its own address pool. I chose a separate DNS suffix so Lab gets `lab.internal` and Rose keeps `rose.internal`.
4. **UnboundDNS**. Under **Services** -> **UnboundDNS** -> **General** -> **Network Interface** -> Adding the LAB interface.
5. **Proxmox bridge.** With console access available, go to **Node -> System -> Network**, edit `vmbr0`, enable **VLAN aware**, and apply the configuration. Kept the current management IP, gateway, and physical bridge port.
6. **Testing guest.** Edited the guest’s network device and set **Bridge** to `vmbr0` and **VLAN Tag** to `30`. Use regular DHCP inside the guest. Proxmox handles the tag on the uplink.

```mermaid
flowchart TD
    FW["OPNsense · em0"]
    SW["Managed switch"]
    Home["Home router and PC"]
    Rose["Other Rose devices"]
    PVE["Bosgame · VLAN-aware vmbr0"]
    Mgmt["Rose management · 192.168.20.20"]
    Guest["Lab guest · 10.0.30.x"]
    FW ---|"Port 1 · tagged 10, 20, 30"| SW
    SW ---|"Ports 2–3 · untagged 10"| Home
    SW ---|"Other Rose ports · untagged 20"| Rose
    SW ---|"Port 4 · untagged 20, tagged 30 · PVID 20"| PVE
    PVE ---|"Untagged"| Mgmt
    PVE ---|"VLAN Tag 30 on the guest NIC"| Guest
```

## Related

- [Work log 2026-12-15](https://marciea.github.io/rose/work-log/2026/2026-12-15/)
- [Network gear](https://marciea.github.io/rose/inventory/network-gear/)
