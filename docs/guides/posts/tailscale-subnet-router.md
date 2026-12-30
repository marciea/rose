---
authors: 
  - marciea
date: 2026-10-22
---

# Routing Tailscale traffic to another VLAN
<!-- more -->

## Environment

**Operating System**: Ubuntu 26.04.01 LTS

**Host**: `phy-home-srv-ubnt-tsr-01`
## Background
I have an existing Tailscale device on the home network that previously also functioned as a subnet router, but because my network was flat, it was much easier to just advertise the hosts I wanted to remotely access.

Bulletproof had previously served as a subnet router. After the OPNsense migration, I needed to give it a route to the lab through OPNsense before it could forward Tailscale traffic there.

### Layout

```mermaid
flowchart LR
    Remote["Remote Tailscale client (Halos)"] -->|Tailscale tunnel| Bullet["bulletproof · Ubuntu<br/>192.168.1.2 · wlp2s0"]
    Bullet -->|Default route| Home["Home router<br/>192.168.1.1"]
    Bullet -->|"192.168.20.0/24 via 192.168.1.4"| FW["OPNsense<br/>Upstream: 192.168.1.4<br/>Lab: 192.168.20.1"]
    FW --> Lab["Rose · VLAN 20<br/>192.168.20.0/24"]
    Lab --> Host["Example lab host (Beers)<br/>192.168.20.21"]
```

## Setup
I checked bulletproof’s addresses and routing table:

```bash
ip -4 addr show
ip route
```

|Interface|Address|Purpose|
|-|-|-|
| `wlp2s0`     | `192.168.1.2/24` | Family Wi-Fi |
| `tailscale0` | \<redacted>      | Tailscale    |

Its routing table had a default route through `192.168.1.1`, but no specific route for `192.168.20.0/24`.
## Adding the route / testing

The command for adding the route immediately but **temporarily** (for testing!) was:
>[!important]
>Be sure to replace the IPs seen here with what may be applicable to you, in order to fully understand which IPs to place where, check [my network diagram](https://github.com/marciea/rose/blob/main/docs/assets/images/logical-topology.gif?raw=true) and see how you should configure your devices. 

```bash
sudo ip route replace 192.168.20.0/24 via 192.168.1.4 dev wlp2s0
```

This directs lab traffic to OPNsense’s family-side address. The more specific `/24` route takes precedence over the default route for those destinations.

>[!important]
>You should also be sure to configure any FW rules in order to allow the forwarding host, in this case `phy-home-srv-ubnt-tsr-01` / `bulletproof`  to pass through this traffic.

The command changes the running routing table; I used Netplan to make the configuration persistent. See the [ip-route manual](https://man7.org/linux/man-pages/man8/ip-route.8.html).

## Saving it with Netplan

`nmcli` was unavailable on bulletproof, so I checked its existing Netplan configuration:

```bash
ls /etc/netplan
sudo netplan get network.renderer
#=>null, meaning I did not have something like `networkd` or `NetworkManager` as a provider
# so I needed to modify my already existing netplan to include routes. I could not for the 
# life of me remember that I had this setup, since I had just set it and forget it, documentation!
sudo cat /etc/netplan/00-installer-config.yaml
```

I backed up the file before editing:

```bash
sudo cp /etc/netplan/00-installer-config.yaml /etc/netplan/00-installer-config.yaml.bak
sudo nvim /etc/netplan/00-installer-config.yaml
```

I added the following beneath `dhcp4: true`, at the same indentation level:

```yaml
      routes:
        - to: 192.168.20.0/24
          via: 192.168.1.4
```

The interface section now follows this structure, with my actual Wi-Fi credentials retained locally:

```text
network:
  version: 2
  wifis:
    wlp2s0:
      access-points:
        SSID-of-my-network:
          password: super-secure-password-123!
      dhcp4: true
      routes:
        - to: 192.168.20.0/24
          via: 192.168.1.4
```

>[!note]
>The password above is a placeholder, you do not need to place quotes around it (IME it worked fine without them.)

Netplan’s `routes` block defines the destination under `to` and the next-hop router under `via`. I kept DHCP enabled for bulletproof’s Wi-Fi address. See the [Netplan YAML reference](https://netplan.readthedocs.io/en/stable/netplan-yaml/).

I validated and applied the configuration with:

```
sudo netplan generate
sudo netplan try
```

`netplan try` lets me confirm the configuration while connected remotely and is designed to roll it back if I do not confirm within the timeout. See the [Netplan test-command documentation](https://netplan.readthedocs.io/en/stable/netplan-try/).

## More testing

The local checks were:

```bash
ip route get 192.168.20.21
ping -c 4 192.168.20.21
```

The route lookup should include something like:

```
192.168.20.21 via 192.168.1.4 dev wlp2s0 src 192.168.1.2
```

That checks route selection. Ping checks reachability if the destination permits ICMP; opening a known service, such as `https://192.168.20.21:8006`, checks actual service access for me (Proxmox within the Rose LAN)

After applying the configuration, connectivity appeared to work. I saved the route for future starts, though I have not yet documented a reboot test or a separate remote Tailscale test.

## Completing the Tailscale side

The local route gives bulletproof a path into the lab. To offer that path to my other Tailscale devices for the remote connections, the advertisement is:

```bash
sudo tailscale set --advertise-routes=192.168.20.0/24
```
>[!note]
> This is purely for ease of use for now, down the line I plan to limit this to particular nodes, and not the entire subnet.

>[!info]
>If say, you were to already have a advertised route on an already existing Tailscale subnet router, you can simply override it with the above command, or if you choose to change your mind and not use this feature, the below command should rid of any advertised routes.

```bash
sudo tailscale set --advertise-routes=''
```


Common issues that can prevent this setup from happening, for me it was not but you may experience this. I kept the devices names as they are to serve as a frame of reference. Make sure that:

- [ ] [IP forwarding](https://tailscale.com/docs/features/subnet-routers?tab=linux#enable-ip-forwarding) is enabled on bulletproof and its firewall permits forwarding.
- [ ] The route is approved in the Tailscale admin console.
- [ ] The Tailscale access policy allows the required lab services.
- [ ] The connecting client accepts subnet routes. Linux clients need `sudo tailscale set --accept-routes`; macOS and Windows accept them by default.

These are separate requirements from the local route. The [Tailscale subnet-router guide](https://tailscale.com/docs/features/subnet-routers) covers advertisement, approval, access policies, and client settings and other exceptions in case your machine does not follow particular requirements, make sure to read it in order to cover all bases.

## SNAT

SNAT means **Source Network Address Translation**. With Tailscale’s default subnet SNAT enabled, forwarded connections appear on my family network as coming from bulletproof at `192.168.1.2`.

That means OPNsense needs to permit bulletproof’s address to reach the intended lab services. Replies return toward bulletproof, which forwards them back through Tailscale to the remote host (in 99.9% of cases it's Halos as it's my only remote host I would be using to access these devices.).

Keeping SNAT enabled avoids needing an additional return route for the remote client’s Tailscale address. Disabling it would preserve the original source address but require appropriate return routing and firewall rules. See [Tailscale’s documentation on subnet-route masquerading](https://tailscale.com/docs/reference/troubleshooting/network-configuration/disable-subnet-route-masquerading).

## Related

- [eMMC wear check runbook](https://marciea.github.io/rose/runbooks/emmc-wear-check/): keeping an eye on Bulletproof's storage, since losing it means losing remote access.
- [IP plan](https://marciea.github.io/rose/architecture/ip-plan/) and [remote access overview](https://marciea.github.io/rose/architecture/remote-access/).
- Hosts in this guide are referred to by nickname. See the [naming conventions](https://marciea.github.io/rose/standards/naming-conventions/) for their target names.
