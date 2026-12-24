#!/usr/bin/env bash
# This script is used to create a port mirror from
# a Proxmox host to a VMs virtual NIC.
# This in particular targets my zeek LAB vlan host.
# 
# Modified from the original script to have a "named" removal as opposed
# to indiscriminate removal of all active mirrors active on the bridge.
# From this blog post:
# https://codingpackets.com/blog/proxmox-enable-port-mirror/
# All credit to @bwks and  @0xvext

set -euo pipefail

VMID="$1"
# VM lifecycle phase supplied by Proxmox.
PHASE="$2"


BRIDGE="vmbr0"
PORT="tap5005i1"
MIRROR="zeek-vlan30"
OVS="/usr/bin/ovs-vsctl"

[[ "$VMID" == "5005" ]] || exit 0

remove_mirror() {
    local existing uuid

    existing=$("$OVS" --timeout=10 \
        --data=bare \
        --no-headings \
        --columns=_uuid \
        find Mirror "name=$MIRROR")

    for uuid in $existing; do
        "$OVS" --timeout=10 --if-exists \
            remove Bridge "$BRIDGE" mirrors "$uuid"
    done
}

case "$PHASE" in
    post-start)
        "$OVS" --timeout=10 wait-until Port "$PORT"

        if [[ "$("$OVS" port-to-br "$PORT")" != "$BRIDGE" ]]; then
            echo "Capture port is not on $BRIDGE" >&2
            exit 1
        fi

        remove_mirror

        "$OVS" --timeout=10 \
            -- --id=@p get Port "$PORT" \
            -- --id=@m create Mirror "name=$MIRROR" \
            select-all=true select-vlan=30 output-port=@p \
            -- add Bridge "$BRIDGE" mirrors @m

        logger -t zeek-ovs-mirror \
            "Created $MIRROR on $BRIDGE for $PORT"
        ;;

    post-stop)
        remove_mirror

        logger -t zeek-ovs-mirror \
            "Removed $MIRROR after VM $VMID stopped"
        ;;
esac
