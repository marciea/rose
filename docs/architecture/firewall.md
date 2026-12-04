# Firewall (OPNsense on Kisses)
OPNsense runs on bare metal, the WAN side sits on the household network, and the lab sits behind it as the LAN.

## Hardware

- i5-7400T, 12 GB RAM, WD SN720 256 GB NVMe.
- One Ethernet port, an Intel I219-V. The M.2 2230 Wi-Fi slot is there and the rear punch-outs are present.
- **A second NIC is possible and I'm not buying one yet.** I'd only do it if sharing a wire turns out to bother me or cause a problem.

    - [saltyhashes on reddit](https://www.reddit.com/r/homelab/s/TM6Jn8uAJk):
        - "the m710q doesn't have a pci-e slot to add a regular network card like its successor, the m720q, so i had to get a bit creative. turns out there's m.2 a+e intel nics that can replace the wifi card and fit just about perfectly into the accessory port punchout."
        - [https://www.amazon.com/dp/b0bffrxfxh](https://www.amazon.com/dp/b0bffrxfxh) — this is the solution NIC that worked for them. Please Jeff Bezos do not change this link!

    - [OPNsenseLab Editorial](https://opnsenselab.com/posts/opnsense-initial-setup-guide/):
        - "prefer Intel NICs (igb/em drivers) over Realtek — the Realtek FreeBSD drivers have historically been less reliable under load"


## "Risks" and "Open items" for OPNsense node

- **One NIC means router on a stick.** WAN and the tagged lab VLANs share one cable to the TL-SG108E, so the switch's VLAN settings become part of the security boundary. Every switch change needs a test, and no lab VLAN should reach the switch's management page.

### Extra notes

I want the household to keep working when the lab is off. A separate box means the home router never depends on a lab machine.
