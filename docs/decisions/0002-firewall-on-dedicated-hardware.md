# 0002. Firewall on dedicated bare metal, separate from the home router

| | |
| --- | --- |
| **Status** | Accepted |
| **Recorded** | 2026-11-10 (reasoning from earlier notes) |

## Context

The lab needs its own firewall and router, with its own networks behind it. The household already has an ISP router that cannot create VLANs, and the household has to keep working when the lab is switched off.

## Decision

Run OPNsense **on bare metal on Kisses** (a ThinkCentre M710q Tiny), not in a virtual machine. The ISP router stays the household router. OPNsense's WAN side sits on the household network, and the lab networks sit behind it as its LAN.

## Reasons

- The home router never depends on a lab machine, so the household keeps working when the lab is off.
- The M710q has no other planned job, and its resources are limited for now, so virtualizing the firewall would add overhead for nothing.

## Consequences

- **One NIC means router on a stick.** WAN and the tagged lab VLANs share one cable to the TL-SG108E, so the switch's VLAN settings become part of the security boundary. Every switch change needs a test, and no lab VLAN should be able to reach the switch's management page.
- A second NIC is possible through the M.2 Wi-Fi slot, using an Intel M.2 A+E network card. It is not worth buying unless sharing one wire turns out to cause a problem.
