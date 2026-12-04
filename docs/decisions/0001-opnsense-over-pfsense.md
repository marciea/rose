# 0001. OPNsense over pfSense

| | |
| --- | --- |
| **Status** | Accepted |
| **Recorded** | 2026-11-10 (reasoning from earlier notes) |

## Context

The lab needs a firewall and router distribution. OPNsense and pfSense are the two obvious open-source choices, and both are FreeBSD-based.

## Decision

Use **OPNsense** (Community Edition) on Kisses.

## Reasons

- More community support, more guides and more available training.
- Both are FreeBSD-based, so the skills should carry over to pfSense either way.
- Discussions on Reddit pointed to pfSense limiting its software, both its source availability and its pace of updates and hardware support.

## Consequences

- Guides and examples for OPNsense are what the lab documentation follows, for example the [DNS and DHCP setup](https://marciea.github.io/rose/architecture/dns-dhcp/).
