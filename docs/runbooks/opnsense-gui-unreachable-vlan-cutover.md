# Runbook: OPNsense GUI unreachable after the VLAN cutover

|                   |                                                                                                            |
| ----------------- | ---------------------------------------------------------------------------------------------------------- |
| **Status**        | Verified, written from the [2026-10-22 work log](https://marciea.github.io/rose/work-log/2026/2026-10-22/) |
| **Last occurred** | 2026-10-22                                                                                                 |
| **Last tested**   | Not yet                                                                                                    |
| **Applies to**    | OPNsense on the M710q Tiny (`phy-home-srv-fw-01`), TP-Link TL-SG108E                                       |
| **Severity**      | High while it lasts: no way to configure the firewall                                                      |

## Symptoms / Context

- The OPNsense GUI is not reachable on the path it should be.
- A direct Ethernet cable from a computer to Kisses shows `no carrier` and no link lights. Both devices link up fine when each is plugged into the switch instead.

## Impact

The firewall cannot be configured until a working management path exists.

## Diagnosis

1. Compare the interface setup with the switch. Here OPNsense LAN was assigned to plain `em0` at `192.168.1.1`, while the switch already sent VLANs 10 and 20 tagged on port 1. The two sides did not agree, so there was no GUI path.
2. Check the intended layout before changing anything. LAN belongs to **VLAN 20** and WAN to **VLAN 10**. (An early step wrongly put LAN on VLAN 10 and was corrected.)

> [!note]
> An access port can serve an ordinary untagged computer: the PVID classifies arriving untagged frames, and tagged or untagged membership decides how frames leave a port. A trunk can carry several VLANs but has only one PVID.

## Fix

What I did:

1. Back up the switch configuration.
2. Temporarily disable VLAN mode on the switch, giving a flat, untagged path.
3. Change the OPNsense LAN address to `192.168.20.1` and give the admin computer a static `192.168.20.2`.
4. Reach the GUI over that flat path, then prepare the VLAN devices, interface assignments and firewall policy.
5. Reconnect port 2 (the home router uplink) while hosts were off and DNS and DHCP were disabled on OPNsense, then re-apply the saved switch configuration.

>[!note]
>Not too sure what I could've done to minimize downtime here in a real world environment, although this seems like a much more early step that would not occur in an already established network environment.

## Verify

- The admin machine gets internet access (here it needed a reboot first; the reason was not established).
- A ping from `192.168.20.2` to a family-network host such as `192.168.1.10` fails. That matches the intended block rule but does not prove the firewall caused it. Confirm by finding the block entry in the firewall log, since logging is enabled on that rule.

## Root cause

- Mismatch between how OPNsense had LAN assigned (plain `em0`) and how the switch presented the VLANs.
- **Not established:** why the direct computer-to-Kisses cable showed no carrier. It was bypassed through the switch, not diagnosed.
- **Not established:** why a reboot was needed before internet worked. Stale client configuration is a possibility, not a confirmed cause.

## Prevention

- Back up the switch configuration before touching VLANs.
- Write down, before starting, which VLAN each OPNsense interface belongs to.
- Keep a flat fallback path planned out, and know how to put the switch back.
  - (Not a great plan but it's mine!)
- Next time, test the direct cable with a second cable and port so the no-carrier question gets answered.

## Related

- [Work log 2026-10-22](https://marciea.github.io/rose/work-log/2026/2026-10-22/) (includes the firewall rule that blocks Rose from the family network)
- [Network gear](https://marciea.github.io/rose/inventory/network-gear/)
