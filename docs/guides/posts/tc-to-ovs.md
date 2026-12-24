---
authors:
  - marciea
date: 2026-12-23
---

# Migration from port mirroring using `tc` to OVS

## Context

I had already gotten zeek traffic monitoring working using `tc`, a VLAN-aware Linux bridge (`vmbr0`) and a second, isolated bridge (`vmbr99`). I then came across Open vSwitch (OVS) and realized I could configure port mirroring directly on the virtual switch. My first thought was, why didn't I look this up sooner?!
<!-- more -->
![angry-fed-up-gif](https://github.com/marciea/rose/blob/main/docs/assets/images/angry-fed-up-gif.gif?raw=true)
>[!note]
>See the code comments for the reasoning behind the commands. I'm running these as root on the Proxmox host unless specified otherwise. I've shortened some of the outputs to the parts relevant to the migration.

## Steps prior to the migration

On `phy-home-srv-pve-01` (Bosgame P4 Plus mini) I ran the following. I've broken the commands apart below so it's clear which output goes with which command.

```bash
pveversion
cat /etc/network/interfaces
ip -br address
ip route
bridge -compressvlans vlan show
qm config 5005
systemctl list-unit-files | grep -Ei 'zeek|mirror|openvswitch'
```

```bash
# pveversion
pve-manager/9.2.24/66bc407c6d90a67a (running kernel: 7.0.14-26-pve)

# cat /etc/network/interfaces
auto lo
iface lo inet loopback

iface nic0 inet manual
iface wlp3s0 inet manual
iface nic1 inet manual

auto vmbr0
iface vmbr0 inet static
        address 192.168.20.20/24
        gateway 192.168.20.1
        bridge-ports nic0
        bridge-stp off
        bridge-fd 0
        bridge-vlan-aware yes
        bridge-vids 2-4094

auto vmbr99
iface vmbr99 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0

source /etc/network/interfaces.d/*

# ip -br address (brief output, IPv6 omitted here)
nic0      UP
vmbr0     UP   192.168.20.20/24
vmbr99    UP

# ip route
default via 192.168.20.1 dev vmbr0 proto kernel onlink
192.168.20.0/24 dev vmbr0 proto kernel scope link src 192.168.20.20

# bridge -compressvlans vlan show (groups consecutive VLAN IDs
# instead of a very verbose list of them).

port              vlan-id
nic0              1 PVID Egress Untagged
                  2-4094
vmbr0             1 PVID Egress Untagged
vmbr99            1 PVID Egress Untagged
tap5002i0         30 PVID Egress Untagged
tap5004i0         30 PVID Egress Untagged
tap5005i0         30 PVID Egress Untagged
tap5005i1         1 PVID Egress Untagged

# qm config 5005
name: virt-home-srv-ubnt-02
net0: virtio=BC:24:11:F7:EC:E9,bridge=vmbr0,tag=30
net1: virtio=BC:24:11:B2:E9:28,bridge=vmbr99
onboot: 1

# systemctl list-unit-files | grep -Ei 'zeek|mirror|openvswitch'
openvswitch-switch.service   enabled   enabled
zeek-vlan-mirror.service     enabled   enabled
```

>[!note]
>`zeek-vlan-mirror.service` was my previous means of reapplying the `tc` mirror on boot. 

```bash
# Only if OVS isn't already installed
apt update
apt install openvswitch-switch

# Include stopped guests when checking which VLANs the uplink needs.
grep -H '^net' /etc/pve/qemu-server/*.conf
# If you have containers, check /etc/pve/lxc/*.conf as well.
```

## Why am I seeing VLAN 1 if the Bosgame is on VLAN 20?

| Switch port | Connected device | Untagged | Tagged | PVID |
| --- | --- | --- | --- | --- |
| 1 | M710Q Tiny (OPNsense) | None | 10, 20, 30 | 1 |
| 4 | Bosgame (Proxmox) | 20 (Rose) | 30 (Lab) | 20 |


Say I pinged my gateway from Proxmox, the frame left `nic0` untagged. The physical switch received it on port 4, assigned it to VLAN 20 using the PVID, then sent it out port 1 tagged with VLAN 20. On its return/reply, the switch removed the tag before sending the reply back out of port 4.

That last part is why my Linux bridge could classify the very same traffic as VLAN 1. There was no VLAN ID in the frame arriving at `nic0` to tell it otherwise.

![Send and return pvid](https://github.com/marciea/rose/blob/main/docs/assets/images/send-and-return-pvid.png?raw=true)

I initially carried VLAN 1 over to OVS. To save you the confusion, I've included the VLAN 20 configuration directly below. This also means I can assign a new Rose VM tag 20 and have it on the same virtual network as the Proxmox management interface.

>[!warning]
>Check the port your own host is connected to. My example assumes untagged Rose traffic and tagged Lab traffic. Have a local console available before replacing the bridge carrying your management IP. The reboot interrupts every guest on this node.

## Backup of configs

```bash
mkdir -m 700 /root/pve-before-ovs
cp -a /etc/network/interfaces /etc/network/interfaces.d /root/pve-before-ovs/
cp -a /etc/pve/qemu-server/5005.conf /root/pve-before-ovs/

# -a preserves file attributes. 700 restricts the directory to its owner.
vim /root/pve-before-ovs/interfaces.ovs
```

I used the following as my replacement configuration.

```text
auto lo
iface lo inet loopback

auto nic0
allow-vmbr0 nic0
iface nic0 inet manual
        ovs_type OVSPort
        ovs_bridge vmbr0
        ovs_options tag=20 vlan_mode=native-untagged trunks=20,30

iface wlp3s0 inet manual
iface nic1 inet manual

auto vmbr0
allow-ovs vmbr0
iface vmbr0 inet static
        address 192.168.20.20/24
        gateway 192.168.20.1
        ovs_type OVSBridge
        ovs_ports nic0
        ovs_extra set Port vmbr0 tag=20 vlan_mode=access

# Retained in case I need to roll back.
auto vmbr99
iface vmbr99 inet manual
        bridge-ports none
        bridge-stp off
        bridge-fd 0

source /etc/network/interfaces.d/*
```

- **Bridge vmbr0** is the virtual Layer 2 switch.
- **Port vmbr0** connects the Proxmox host to that switch. I only need Rose here, hence `tag=20 vlan_mode=access`.
- **Interface vmbr0** is the internal interface with my management IP.
- **Port nic0** is the physical uplink. `native-untagged` keeps Rose untagged on the cable. `trunks=20,30` allows just the two VLANs this host needs. By default, it does not limit if `trunk` is not explicitly set.

## Applying the replacement

```bash
# These were the running VMs on my host. Check yours first.
qm list
qm shutdown 5002 && qm shutdown 5004 && qm shutdown 5005
qm list

# Once the guests were stopped, I had to prevent the old mirror from starting on boot.
systemctl disable zeek-vlan-mirror.service
cp /root/pve-before-ovs/interfaces.ovs /etc/network/interfaces

# -s only checks syntax.
ifreload -a -s
```


```bash
systemctl reboot
```

After reconnecting I checked general connectivity first.

```bash
ip -br address
ip route
ovs-vsctl show
ping -c 4 192.168.20.1
qm list

# output
lo               UNKNOWN        127.0.0.1/8 ::1/128 
nic0             UP             fe80::8647:9ff:fe5c:5e9f/64 
nic1             DOWN           
wlp3s0           DOWN           
ovs-system       DOWN           
vmbr0            UNKNOWN        192.168.20.20/24 fe80::84e2:30ff:feb9:ca43/64 
vmbr99           UNKNOWN        fe80::e00d:dbff:fecc:fb81/64 
tap5002i0        UNKNOWN        
tap5004i0        UNKNOWN        
tap5005i0        UNKNOWN        
tap5005i1        UNKNOWN        
default via 192.168.20.1 dev vmbr0 proto kernel onlink 
192.168.20.0/24 dev vmbr0 proto kernel scope link src 192.168.20.20 
fcc390a5-8364-4ac1-8a41-ab6c2587ffef
    Bridge vmbr0
        Port tap5002i0
            tag: 30
            Interface tap5002i0
        Port vmbr0
            tag: 20
            Interface vmbr0
                type: internal
        Port tap5005i0
            tag: 30
            Interface tap5005i0
        Port nic0
            tag: 20
            trunks: [20, 30]
            Interface nic0
        Port tap5004i0
            tag: 30
            Interface tap5004i0
        Port tap5005i1
            tag: 30
            Interface tap5005i1
    ovs_version: "3.5.0"
PING 192.168.20.1 (192.168.20.1) 56(84) bytes of data.
64 bytes from 192.168.20.1: icmp_seq=1 ttl=64 time=0.099 ms
64 bytes from 192.168.20.1: icmp_seq=2 ttl=64 time=0.106 ms
64 bytes from 192.168.20.1: icmp_seq=3 ttl=64 time=0.115 ms
64 bytes from 192.168.20.1: icmp_seq=4 ttl=64 time=0.096 ms

--- 192.168.20.1 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3103ms
rtt min/avg/max/mdev = 0.096/0.104/0.115/0.007 ms
      VMID NAME                 STATUS     MEM(MB)    BOOTDISK(GB) PID       
      5002 virt-home-clt-win-01 running    4096             256.00 1412      
      5003 virt-home-srv-ubnt-01 stopped    2048             256.00 0         
      5004 virt-home-atk-parrot-01 running    8192             256.00 1486      
      5005 virt-home-srv-ubnt-02 running    2048             256.00 1554  
```

I should still see `192.168.20.20/24` on `vmbr0` and a default route via `192.168.20.1`.

At this point Zeek's second NIC is still on `vmbr99`. I wouldn't expect to see it listed as an OVS port just yet.

## Moving Zeek's capture interface

```bash
qm shutdown 5005
qm status 5005
# Wait for "status: stopped" before changing net1.

qm set 5005 --net1 virtio=BC:24:11:B2:E9:28,bridge=vmbr0,tag=30,firewall=0
qm start 5005
```

I kept the same MAC address and VirtIO model. You can just as easily edit the second network device in the GUI. `net0` is still how I reach the Ubuntu server and how Elastic Agent sends logs out. `net1` is the IP-less capture NIC, `enp6s19` within Ubuntu.

I gave `net1` tag 30 so it would only have ordinary access to the Lab VLAN if the mirror were somehow missing. Until OVS reserves it as a mirror destination, it can still transmit on that VLAN. Leave DHCP and IP addressing disabled on it.

Expected port configuration with the VMs running, condensed for readability.

| Name | Tag | Trunks | VLAN mode |
| --- | --- | --- | --- |
| nic0 | 20 | [20, 30] | native-untagged |
| vmbr0 | 20 | [] | access |
| tap5002i0 | 30 | [] | [] |
| tap5004i0 | 30 | [] | [] |
| tap5005i0 | 30 | [] | [] |
| tap5005i1 | 30 | [] | [] |

An empty `vlan_mode` on a port with a tag and no trunks defaults to access mode.

## Configuring the mirror

```bash
# Check first. Repeating "create" can leave you with duplicate mirror names.
ovs-vsctl list Mirror

# Run once if zeek-vlan30 doesn't already exist.
ovs-vsctl \
    -- --id=@p get Port tap5005i1 \
    -- --id=@m create Mirror name=zeek-vlan30 \
    select-all=true select-vlan=30 output-port=@p \
    -- add Bridge vmbr0 mirrors @m
```

| Parameter / flag | Explanation |
| --- | --- |
| `--id=@p get Port tap5005i1` | References Zeek's capture port for this transaction. |
| `--id=@m create Mirror` | Creates a native OVS mirror object. |
| `name=zeek-vlan30` | Gives the mirror an identifiable name. |
| `select-all=true` | Selects traffic across all ports on the bridge. |
| `select-vlan=30` | Restricts that selection to VLAN 30. |
| `output-port=@p` | Specifies where the mirrored traffic is sent. |
| `add Bridge vmbr0 mirrors @m` | Associates the mirror with the switch while retaining unrelated mirrors. |

```bash
ovs-vsctl list Mirror
```

```text
_uuid               : 54b109d5-7eb0-4e09-915f-938726d8c746
name                : zeek-vlan30
output_port         : e84587ac-779d-4ad1-bd63-3d64d7e48386
output_vlan         : []
select_all          : true
select_vlan         : [30]
statistics          : {tx_bytes=77217469, tx_packets=173479}
```

Those are my counters. Yours will differ. To watch them increase while generating traffic, run `watch -n 1 'ovs-vsctl get Mirror zeek-vlan30 statistics'`.
## Confirming traffic is reaching Elastic

I wanted to see an HTTP request between two other VMs. Pinging Zeek itself wouldn't have told me much about whether the mirror was working.

```bash
# Ubuntu (Zeek)
ip link show dev enp6s19
zeekctl status
systemctl is-active elastic-agent
# Look for UP, LOWER_UP and PROMISC, Zeek running and Elastic Agent active.
```

With my HTTP server running on Windows, I ran the following from Parrot.
```python
python -m http.server
```

```bash
ping -c 4 10.0.30.2
curl --noproxy '*' --http1.1 -v 'http://10.0.30.2:8000/?test=ovs-before'
```

`--noproxy '*'` makes curl connect directly. The query string gives me something specific to search for.

```bash
sudo grep -F 'test=ovs-before' /opt/zeek/logs/current/http.log
```
```json
{"ts":1798093698.809582,"uid":"CtOkaJ1zCIZolxXOgj","id.orig_h":"10.0.30.4","id.orig_p":44716,"id.resp_h":"10.0.30.2","id.resp_p":8000,"trans_depth":1,"method":"GET","host":"10.0.30.2:8000","uri":"/?test=ovs-before","version":"1.0","user_agent":"curl/8.14.1","request_body_len":0,"response_body_len":3452,"status_code":200,"status_msg":"OK","tags":[],"resp_fuids":["FNrkNM14zZ7pKZqUZa"],"resp_mime_types":["text/html"]}

```

In Kibana Discover I used the `logs-*` data view, set the time range to include the test and filtered using KQL.

```kql
source.address: "10.0.30.4" and destination.address: "10.0.30.2" and event.dataset: "zeek.http"
```

![Kibana http log capture on zeek](https://github.com/marciea/rose/blob/main/docs/assets/images/kibana-http-log-capture.png?raw=true)

### A quick note on offloading


While testing my earlier setup I could `curl http://example.com` and find it in `http.log`. However host-to-host requests, like pulling files from Windows on a python http server, were not logged.

In a virtualized environment, a packet can be mirrored before its checksum has been finalized. Zeek may therefore consider the mirrored packet invalid, despite the original packet being successfully processed by the destination VM.

Virtual NICs can defer checksum calculations and pass larger blocks of data between guests. A mirrored copy may reach Zeek with a partial checksum. 

For this lab I can scope the exception to packets originating from my subnet by adding this line to `/opt/zeek/share/zeek/site/local.zeek`.

```zeek
redef ignore_checksums_nets += { 10.0.30.0/24 };
```

This also accepts genuinely invalid checksums from those source addresses. If you apply it, run `sudo /opt/zeek/bin/zeekctl check && sudo /opt/zeek/bin/zeekctl deploy`.

## Will the mirror survive a shutdown?

[Brad's write-up on port mirroring in Proxmox](https://codingpackets.com/blog/proxmox-enable-port-mirror/) brought up something I hadn't accounted for. After starting my VM again I'd still see `tap5005i1`. So why would the mirror care?

Take another look at `output_port` in my output above in the "Configuring the mirror" section. That value would change upon reboot

```bash
# The following command can be used to see the UUID of the TAP interface, post reboot the UUID should be changed.

ovs-vsctl list interface tap5005i1 | grep _uuid | awk '{print $3}'
```

## Using a Proxmox hook script

I'm using Proxmox's ability to run a script during different stages of a VM's life cycle. When VM 5005 starts, I want to look up the current capture port and attach the mirror to it.

In the GUI go to **Datacenter → Storage → local → Edit → Content**. Add **Snippets**, keeping your existing selections, and click **OK**. I'm using the default `local` directory storage at `/var/lib/vz`. Adjust the path and storage ID if yours differ.

```bash
vim /var/lib/vz/snippets/zeek-ovs-mirror.sh
```

>[!note]
>Check the VMID, bridge, NIC index, VLAN and mirror name before using this. 

The script can be found [here](https://raw.githubusercontent.com/marciea/rose/main/scripts/zeek-ovs-mirror.sh)
```bash
# As root, check syntax and restrict who can modify this hook.
bash -n /var/lib/vz/snippets/zeek-ovs-mirror.sh
chown root:root /var/lib/vz/snippets/zeek-ovs-mirror.sh
chmod 750 /var/lib/vz/snippets/zeek-ovs-mirror.sh
qm set 5005 --hookscript local:snippets/zeek-ovs-mirror.sh
```

## Testing the hook

```bash
# Record the current Port UUID first.
ovs-vsctl get Port tap5005i1 _uuid
qm shutdown 5005
qm status 5005
# Once stopped, the following should return no matching mirror.
ovs-vsctl find Mirror name=zeek-vlan30

qm start 5005
journalctl -t zeek-ovs-mirror -n 2 --no-pager
# Expected messages, with timestamps omitted:
# post-stop completed for zeek-vlan30 on vmbr0 (tap5005i1)
# post-start completed for zeek-vlan30 on vmbr0 (tap5005i1)

ovs-vsctl get Port tap5005i1 _uuid
ovs-vsctl get Mirror zeek-vlan30 output_port
ovs-vsctl get Mirror zeek-vlan30 select_vlan
```

The first two UUIDs should match each other after startup, they differ from the one recorded before shutdown. The selected VLAN should still be `[30]`.


## References

- [Open vSwitch — VLANs](https://docs.openvswitch.org/en/stable/faq/vlan/)
- [Open vSwitch — Mirror table](https://www.openvswitch.org/support/dist-docs/ovs-vswitchd.conf.db.5.html#Mirror_TABLE)
- [Proxmox — Example guest hook script](https://github.com/proxmox/pve-docs/blob/master/examples/guest-example-hookscript.pl)
- [Zeek 8.0.12 — Capture and checksum settings](https://docs.zeek.org/en/v8.0.12/scripts/base/init-bare.zeek.html)
