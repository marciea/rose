# Project Rose
<p align="center">
  <img src="https://github.com/marciea/rose/blob/main/docs/assets/images/rose.svg?raw=true" alt="Rose pixelart" width="220">
</p>

My homelab for learning networking, cybersecurity and infrastructure, with a bit of light self-hosting on the side. This repo is where I plan it, document how it is built, and write up what breaks and how I at least *attempt* to fix it.


**Read the docs in a nicer way: [marciea.github.io/rose](https://marciea.github.io/rose/)**

>The source lives in [`docs/`](https://github.com/marciea/rose/tree/main/docs) and is published with MkDocs.
## Lab hosts

| Nickname    | Target hostname            | Role                                          |
| ----------- | -------------------------- | --------------------------------------------- |
| Kisses      | `phy-home-srv-fw-01`       | OPNsense router and firewall                  |
| Wolves      | `phy-home-srv-pve-01`      | Primary Proxmox hypervisor                    |
| Beers       | `phy-home-srv-pve-02`      | Secondary Proxmox hypervisor                  |
| Oceans      | `phy-home-srv-pve-03`      | Personal services such as Forgejo and Wiki.js |
| Bulletproof | `phy-home-srv-ubnt-tsr-01` | Tailscale subnet router                       |
| Halos       | `phy-home-clt-mac-01`      | Daily machine and admin workstation           |

Full hardware details are in [Hosts](https://marciea.github.io/rose/inventory/hosts/), and the naming scheme is in [Naming conventions](https://marciea.github.io/rose/standards/naming-conventions/).

![Logical network topology](https://github.com/marciea/rose/blob/main/docs/assets/images/logical-topology.png?raw=true)

## What is where

| Section | What you will find |
| --- | --- |
| [Architecture](https://marciea.github.io/rose/architecture/ip-plan/) | IP plan, remote access, DNS and DHCP, the firewall |
| [Inventory](https://marciea.github.io/rose/inventory/hosts/) | Hosts, network gear, cabling and VLANs |
| [Guides](https://marciea.github.io/rose/guides/tailscale-subnet-router/) | How I set things up, written so they can be repeated |
| [Runbooks](https://marciea.github.io/rose/runbooks/) | Problems I hit and how I fixed them |
| [Decisions](https://marciea.github.io/rose/decisions/) | Why the lab is built the way it is |
| [Standards](https://marciea.github.io/rose/standards/naming-conventions/) | Naming and ID conventions |
| [Work log](https://marciea.github.io/rose/work-log/) | Dated notes from working on the lab |

> [!note]
> I sometimes use the terms lab and rose interchangeably, but they both refer to the same homelab network. I also use [Handy](https://github.com/cjpais/handy) to transcribe the notes I speak while configuring things, so some notes may read a little off. I go back and edit them, but I sometimes miss something here and there.
