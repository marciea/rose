# Network gear

| Item                                             | What it does                                                                                                                           | Limits                                                              | Status                                 | Plan                                                                                      |
| ------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | -------------------------------------- | ----------------------------------------------------------------------------------------- |
| redacted                                         | ISP router, household DHCP/DNS/Wi-Fi.                                                                                                  | No VLANs. Static routes are supported.                              | In use.                                | Stays as the household router. The household must never depend on lab hardware            |
| TP-Link TL-SG108E                                | Managed (Easy Smart) 8-port switch.                                                                                                    | 802.1Q VLANs, layer 2 only. It can't route or filter between VLANs. | In use, VLANs 10 20, and 30configured. | VLAN trunk and access switch for the lab                                                  |
| TP-Link TL-SG105                                 | Unmanaged 5-port switch.                                                                                                               | No VLANs.                                                           | Spare.                                 | Undecided. Most likely a backup, although using it would mean disabling VLANs completely. |
| OPNsense on Kisses                               | Firewall and router for the rose and lab network.                                                                                      | One Ethernet port.                                                  | In use.                                | See the [firewall page](https://marciea.github.io/rose/architecture/firewall/)            |
| Belkin - USB-C to Ethernet + Charge Adapter 100W | GIgabit ethernet connection from my Macbook in case of a accidental messup, I can connect the management device into the rose network. | Unaware of any at the moment.                                       | In use.                                | N/A                                                                                       |

## Cabling

![Current network cabling](https://github.com/marciea/rose/blob/main/docs/assets/images/cabling-topology.gif?raw=true)

| Switch port | Device               | Nickname  | Hostname                   |
| ----------- | -------------------- | --------- | -------------------------- |
| 1           | M710q Tiny           | Kisses    | `phy-home-srv-fw-01`       |
| 2           | Router               | n/a       | n/a                        |
| 3           | PC                   | Venom     | Venom                      |
| 4           | Bosgame P4 Plus Mini | Wolves    | `phy-home-srv-pve-01`      |
| 5           | M70q Tiny            | Beers     | `phy-home-srv-pve-02`      |
| 6           | 720s SFF             | Oceans    | `phy-home-srv-pve-03`      |
| 7           | Acer TC-885          | Doldrums  | n/a                        |
| 8           | Optiplex 3070        | Podracing | `phy-home-srv-ubnt-tsr-01` |

## VLANs

| VLAN ID | VLAN name | Member ports | Tagged ports | Untagged ports |
| ------- | --------- | ------------ | ------------ | -------------- |
| 10      | Upstream  | 1-3,8        | 1            | 2-3,8          |
| 20      | Rose      | 1, 4-7       | 1            | 4-7            |
| 30      | Lab       | 1,4          | 1            | 4              |


## Notes

- One cable runs from the home router to the 8-port switch.
- Everything except `Halos` plugs into that switch. `Halos` is in the same room as the Rose machines, and is where most of the work happens, remote management is being used as well.