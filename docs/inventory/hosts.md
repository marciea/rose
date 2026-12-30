# Hosts

>[!Note]
>To make it clear, *guest* hosts will not be placed here, only physical hosts will, for a more extensive look at the configured hosts check [ip-plan](https://marciea.github.io/rose/architecture/ip-plan/).

## Home

Network: `192.168.1.0/24`.

| Nickname  | Hostname                       | Hardware                 | CPU                     | RAM                           | Drives                                                                          | Ethernet          | IP  |
| --------- | ------------------------------ | ------------------------ | ----------------------- | ----------------------------- | ------------------------------------------------------------------------------- | ----------------- | --- |
| Podracing | `phy-home-srv-ubnt-tsr-01`<br> | Optiplex 3070            | i5-9500T                | 8 GB (1x 8 SODIMM)            | 128 GB                                                                          | 1 (RTL8111)       | .5  |
| Kisses    | `phy-home-srv-fw-01`           | ThinkCentre M710q Tiny   | i5-7400T (4C/4T)        | 12 GB (1x4, 1x8 SODIMM, full) | WD SN720 256 GB NVMe                                                            | 1 (Intel I219-V)  | .4  |
| Halos     | `Halos`                        | MacBook Pro 16" (M1 Max) | Apple M1 Max            | 64 GB (unified)               | 1 TB                                                                            | None, using Wi-Fi | .10 |
| Venom     | `venom`                        | Custom PC                | Ryzen 5 5600G + RX 7600 | 64 GB (4x16 DIMM)             | SHGP31 1 TB SSD, Intel S3500 300 GB SATA SSD, Silicon Power A55 128 GB SATA SSD | Not recorded      | .11 |

Kisses has three addresses: `192.168.1.4` on the home side (its WAN), `192.168.20.1` on Rose (its LAN, and the Rose gateway), and `10.0.30.1` for the Lab VLAN.

## Rose

Network: `192.168.20.0/24`. See the [IP plan](https://marciea.github.io/rose/architecture/ip-plan/).

| Nickname | Hostname              | Hardware                     | CPU                    | RAM                                       | Drives                                         | Ethernet                    | IP  |
| -------- | --------------------- | ---------------------------- | ---------------------- | ----------------------------------------- | ---------------------------------------------- | --------------------------- | --- |
| Kisses   | `phy-home-srv-fw-01`  | ThinkCentre M710q Tiny       | i5-7400T (4C/4T)       | 12 GB (1x4, 1x8 SODIMM, full)             | WD SN720 256 GB NVMe                           | 1 (Intel I219-V)            | .1  |
| Wolves   | `phy-home-srv-pve-01` | Bosgame P4 Plus mini PC      | Ryzen 7 5825U (8C/16T) | 32 GB (2x16 SODIMM, full)                 | Kingston 1 TB NVMe                             | 2 (2.5 GbE reported), Wi-Fi | .20 |
| Beers    | `phy-home-srv-pve-02` | ThinkCentre M70q Tiny (11DU) | i5-10400T (6C/12T)     | 24 GB (1x16, 1x8 SODIMM, full; 2400 MT/s) | Samsung 1 TB NVMe, Intel S3500 300 GB SATA SSD | Not recorded                | .21 |
| Oceans   | `phy-home-srv-pve-03` | ThinkCentre 720s (SFF)       | i5-8400 (6C/6T)        | 16 GB (2x8 DIMM)                          | WD SN530 512 GB NVMe, 2x Hitachi 500 GB        | Not recorded                | .22 |

## Roles

| Nickname  | Role                                                                                                                                                                                                             |
| --------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Kisses    | OPNsense CE router and firewall for the lab                                                                                                                                                                      |
| Wolves    | Primary hypervisor, because of its core count and RAM                                                                                                                                                            |
| Beers     | Secondary hypervisor                                                                                                                                                                                             |
| Oceans    | Personal services such as Forgejo and Wiki.js                                                                                                                                                                    |
| Doldrums  | Weaker CPU and drives, leaning toward storage and backups but unsure.                                                                                                                                            |
| Podracing | Tailscale subnet router with a static route into Rose; see [the guide](https://marciea.github.io/rose/guides/tailscale-subnet-router/),                                                                          |
| Halos     | Daily machine and admin workstation                                                                                                                                                                              |
| Venom     | Personal PC. Not part of Rose: it moved back to the home network on 2026-10-30. It typically just runs some ad hoc machines for either personal or some other related learning sidequest im doing at the moment. |
