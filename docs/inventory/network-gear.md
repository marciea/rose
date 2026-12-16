# Network gear

| Item               | What it does                         | Limits                                                             | Status                             | Plan                                                                                     |
| ------------------ | ------------------------------------ | ------------------------------------------------------------------ | ---------------------------------- | ---------------------------------------------------------------------------------------- |
| redacted           | ISP router, household DHCP/DNS/Wi-Fi | No VLANs. Static routes are supported                              | In use                             | Stays as the household router. The household must never depend on lab hardware           |
| TP-Link TL-SG108E  | Managed (Easy Smart) 8-port switch   | 802.1Q VLANs, layer 2 only. It can't route or filter between VLANs | In use, VLANs 10 and 20 configured | VLAN trunk and access switch for the lab                                                 |
| TP-Link TL-SG105   | Unmanaged 5-port switch              | No VLANs                                                           | Spare                              | Undecided. Most likely a backup, although using it would mean disabling VLANs completely |
| OPNsense on Kisses | Firewall and router for the lab      | One Ethernet port                                                  | In use                             | See the [firewall page](https://marciea.github.io/rose/architecture/firewall/)           |

## Cabling

![Current network cabling](https://github.com/marciea/rose/blob/main/docs/assets/images/cabling-topology.png?raw=true)

| Switch port | Device               | Nickname |
| ----------- | -------------------- | -------- |
| 1           | M710q Tiny           | Kisses   |
| 2           | Router               | n/a      |
| 3           | PC                   | Venom    |
| 4           | Bosgame P4 Plus Mini | Wolves   |
| 5           | M70q Tiny            | Beers    |
| 6           | 720s SFF             | Oceans   |
| 7           | Acer TC-885          | Doldrums |
| 8           | Unused               | n/a      |

## VLANs

| VLAN ID | VLAN name | Member ports | Tagged ports | Untagged ports |
| ------- | --------- | ------------ | ------------ | -------------- |
| 10      | Upstream  | 1-3          | 1            | 2-3            |
| 20      | Rose      | 1, 4-8       | 1            | 4-8            |
| 30      | Lab       | 1,4          | 1,4          | N/A            |


## Notes

- One cable runs from the home router to the 8-port switch.
- Everything except Bulletproof and Halos plugs into that switch. Bulletproof is in the adjacent room. Halos is in the same room as the Rose machines, and is where most of the work happens.
