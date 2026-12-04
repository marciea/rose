# Naming and ID conventions

A standard set for naming and numbering for better organization across Project Rose, the idea was borrowed from [this Reddit comment on naming conventions](https://www.reddit.com/r/Proxmox/comments/192dg16/comment/kh3ps4s/).

## Hostnames

Format:

```text
<environment>-<location>-<type>-<os>-<function>-<number>
```

For example `phy-home-srv-pve-01`. Each segment is short, lowercase, and separated by hyphens.

|Segment|Values|Notes|
|-|-|-|
| Environment | `phy` physical machine<br>`vir` VM or LXC on a hypervisor I run<br>`vps` rented virtual private server | `vir` vs `vps`: who owns the hypervisor. |
| Location | `home` network <br> `aws`, `azr`, `gcp`, `do` for cloud providers | Slim chances of a new provider being added into this list, but possibly. |
| Type | `srv` server, runs something for others<br>`clt` client, a machine "someone" sits at | A laptop acting as a router is still `srv`; it is judged by its job, since naming would become just confusing as I don't own any proper servers, so then what would I name my nodes running on something like a Thinkcentre? |
| OS | `ubnt` Ubuntu<br>`deb` Debian<br>`fed` Fedora<br>`win` Windows | Adding codes as needed. |
| Function (optional) | see the table below | What the host is for. Left out for plain clients. |
| Number | `01`, `02`, ... | Two digits to account for ordering. |

### Convention

1. Lowercase letters, digits and hyphens only. Each name stays under 63 characters (a DNS label limit).
2. **Appliance functions replace the OS segment.** `pve` (Proxmox VE), `fw` (OPNsense) already say what is installed, so `phy-home-srv-pve-01` has no `deb` in it.
3. **The number counts hosts that share a function** (or an OS, when there is no function) within the same environment, location and type. It is per function, not per OS: a Debian Docker host is `docker-01` and an Ubuntu one is `docker-02`.
4. Numbers are never reused. A retired `docker-02` stays retired.
5. A name describes the role. If the role changes, rename the host.

>[!danger]
> A proxmox host that has guests installed must be done with extreme caution and a good understanding of what you're doing as a rename of a proxmox host in particular is *quite** sensitive.
### "Function codes"

|Code|Meaning|
|-|-|
| `pve` | Proxmox VE hypervisor (replaces the OS segment) |
| `fw` | Firewall / router (replaces the OS segment) |
| `tsr` | Tailscale subnet router |
| `docker` | Docker host |
| `siem` | SIEM (Wazuh, Zeek, Security Onion, etc) |
| `mon` | Monitoring |
| `bak` | Backup target |
| `dns` | DNS server |

### Examples

|Name|What it is|
|-|-|
| `phy-home-srv-pve-01` | First physical Proxmox host at home |
| `phy-home-srv-fw-01` | Physical firewall running OPNsense |
| `vir-home-srv-deb-docker-01` | Debian VM running Docker |
| `vir-home-srv-ubnt-docker-02` | Second Docker host, this one Ubuntu |
| `vir-home-srv-ha-01` | Home Assistant OS VM |
| `vir-home-clt-win-01` | Windows client VM |
| `vps-aws-srv-deb-web-01` | Hypothetical Debian VPS in AWS |

### Cloud

Cloud virtual machines use the same scheme with `vps` as the environment and the provider as the location swapped into its place. Other cloud resources (buckets, security groups, and so on) will get their own naming rules the first time once I actually "require" it. Cloud specific will mostly be my learning from [ChiefGyk3d's Clouds-Against-Humanity](https://github.com/ChiefGyk3D/Clouds-Against-Humanity/wiki), since I don't *think* I'll ever really try and rely too much on cloud (I guess Tailscale excluded if you count that).

## DNS

Every host gets `<hostname>.rose.internal` through Dnsmasq (see [DNS and DHCP](https://marciea.github.io/rose/architecture/dns-dhcp/)). The long names are for machines and inventory. For human facing services, they get short aliases that point at the host, such as `wiki.rose.internal` and `git.rose.internal` for practical reasons.
## Proxmox VMIDs


The VMID encodes the guest type and the last octet of its static IP on the Rose network, so the ID alone tells you where it lives. Static guest addresses are `.30` to `.99` in the [IP plan](https://marciea.github.io/rose/architecture/ip-plan/).

|VMID range|Use|Rule|
|-|-|-|
| `100`-`999`   | Unused                  | Proxmox suggests IDs starting at 100.     |
| `1030`-`1099` | Virtual machines        | `1000` + last octet of the VM's IP        |
| `2030`-`2099` | LXC containers          | `2000` + last octet of the container's IP |
| `5000`-`5999` | Guests on the DHCP pool | Sequential, no IP rule                    |
| `9000`-`9099` | Templates               | Sequential                                |

### Examples:
- A VM at `192.168.20.45` is VMID `1045`.
- A container at `192.168.20.46` is `2046`.

>[!note]
>The guest's name in Proxmox, its operating-system hostname and its DNS record all use the hostname from the sections above.

## Accounts and other identifiers

|Thing|Convention|Example|
|-|-|-|
| Service accounts | `svc-<purpose>`, one per purpose | `svc-wol` for the Wake-on-LAN service |
| Tailscale machine names | Same as the hostname | `phy-home-srv-ubnt-tsr-01` |
| Firewall aliases | Refer to hosts by their conventional name, and check the address against the IP plan before applying | See the [lockout runbook](https://marciea.github.io/rose/runbooks/opnsense-lockout-bad-firewall-alias/) |

## Repository conventions

- Files and folders are lowercase kebab-case: `ip-plan.md`, `cabling-topology.png`.
- Runbooks are named for the system and the symptom(e.g. `opnsense-lockout-bad-firewall-alias.md`.)
- Decision records are numbered: `0001-opnsense-over-pfsense.md`.
- Images go in `docs/assets/images/`.
- Links are absolute. Pages link to the published site (`https://marciea.github.io/rose/...`), and images use GitHub raw URLs so they render both on GitHub and on the site.
- Work in progress lives in `drafts/`, outside the published docs.

> [!warning]
> Renaming a Proxmox node after install is invasive (hostname, `/etc/hosts`, and the node directory under `/etc/pve`), and worse inside a cluster and even more so if something has already been installed (e.g. A Windows or Linux VM). Renaming should be done before doing anything too important, otherwise a reinstall is probably the easiest way to get this done. YMMV.
