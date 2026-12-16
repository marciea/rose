# Runbook: Check eMMC wear on Bulletproof

|                |                                                                                                                 |
| -------------- | --------------------------------------------------------------------------------------------------------------- |
| **Status**     | Check works; automatic monitoring is planned, not built yet                                                     |
| **Type**       | Routine maintenance                                                                                             |
| **Applies to** | Bulletproof (`phy-home-srv-ubnt-tsr-01`)<br>                                                                    |
| **Severity**   | High if ignored: Bulletproof is the Tailscale subnet router, so losing it means losing remote access to the lab |

## Context

SMART tools such as `smartctl` do not work on eMMC storage, so the usual disk-health check is not available. The kernel does expose the eMMC's own wear estimate.

## Check

```bash
cat /sys/block/mmcblk0/device/life_time
```

If there is no output, the device may be `mmcblk1` instead.

The command prints two hex values. Reading them (from [a forum post by ozsouth on the Puppy Linux forum](https://forum.puppylinux.com/viewtopic.php?p=175542#p175542)):

| Value  | Wear                          |
| ------ | ----------------------------- |
| `0x01` | Up to 10%                     |
| `0x05` | 40 to 50%                     |
| `0x0A` | Over 90%, nearing end of life |

The values in between follow the same 10% steps.

## Act on the result

. At / nearing `0x0A`, replace the drive before it completely fails. Can tolerate around 0x05 before real worry washes over me.

## Prevention (planned)

Run the check from cron, send changes through ntfy, and possibly add it to Uptime Kuma, so a change in wear shows up without anyone remembering to look. None of this is set up yet.

## Related

- [Tailscale subnet router guide](https://marciea.github.io/rose/guides/tailscale-subnet-router/)
- [Work log 2026-10-29](https://marciea.github.io/rose/work-log/2026/2026-10-29/)
