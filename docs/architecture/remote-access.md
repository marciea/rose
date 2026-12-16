# Remote Access
`tsr0` runs Tailscale and functions as a [subnet router](https://tailscale.com/docs/features/subnet-routers), advertising the Rose network for remote access and management. Since it resides on the home network, it uses a static route through OPNsense to reach the Rose network.

```mermaid
flowchart LR
    Remote["Remote Tailscale client (Halos)"] -->|Tailscale tunnel| Bullet["bulletproof · Ubuntu<br/>192.168.1.2 · wlp2s0"]
    Bullet -->|Default route| Home["Home router<br/>192.168.1.1"]
    Bullet -->|"192.168.20.0/24 via 192.168.1.4"| FW["OPNsense<br/>Upstream: 192.168.1.4<br/>Lab: 192.168.20.1"]
    FW --> Lab["Rose · VLAN 20<br/>192.168.20.0/24"]
    Lab --> Host["Example lab host (e.g. Wolves) <br/>192.168.20.20"]
```
