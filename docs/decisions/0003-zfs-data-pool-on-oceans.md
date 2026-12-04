# 0003. ZFS data pool on Oceans

| | |
| --- | --- |
| **Status** | Accepted |
| **Recorded** | 2026-11-04, from the [work log](https://marciea.github.io/rose/work-log/2026/2026-11-04/) |

## Context

Oceans runs the personal services (Forgejo and Wiki.js, planned) from its main SSD. It also has two Hitachi 500 GB drives.

## Decision

Put the two Hitachi drives in a **ZFS pool in a RAID0 (striped) configuration** and use it as the data backup for the services that run on the main SSD. It holds the service data, not full copies of the machines.

## Reasons

The data is what matters most. Everything else can be rebuilt, but once the data is gone it cannot be recovered.

## Consequences

- RAID0 has no redundancy, so losing either disk loses the pool. That is acceptable only because the primary copy stays on the main SSD.
- Backups are of data, so a lost service has to be rebuilt and its data restored into it.
