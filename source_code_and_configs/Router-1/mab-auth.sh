#!/bin/sh
IFACE="eth2"
RADIUS_SERVER="10.0.0.2"
SECRET="radiussecret123"
ROUTER_MAC=$(cat /sys/class/net/$IFACE/address | tr -d ':' | tr 'A-F' 'a-f')
AUTH_LIST=""

echo "[MAB] Listening continuously for multiple headless IoT devices on $IFACE..."
while true; do
    MAC=$(tcpdump -i $IFACE -e -c 1 -nn -Q in 2>/dev/null | awk '{print $2}' | tr -d ':' | tr 'A-F' 'a-f')
    if [ -n "$MAC" ] && [ "$MAC" != "$ROUTER_MAC" ] && ! echo "$AUTH_LIST" | grep -q "$MAC"; then
        echo "[MAB] Detected new device MAC: $MAC - sending RADIUS Access-Request..."
        RESP=$(printf "User-Name = \"%s\"\nUser-Password = \"%s\"\nNAS-IP-Address = 10.0.0.1\nNAS-Port = 2\n" "$MAC" "$MAC" | radclient -x $RADIUS_SERVER auth $SECRET)
        echo "$RESP"
        VLAN_ID=$(echo "$RESP" | grep "Tunnel-Private-Group-Id" | sed -E 's/.*"([0-9]+)".*/\1/')
        if echo "$RESP" | grep -q "Access-Accept" && [ -n "$VLAN_ID" ]; then
            echo "[MAB] Access-Accept for $MAC! Provisioning dynamic VLAN $VLAN_ID on $IFACE.$VLAN_ID"
            ip link add link $IFACE name ${IFACE}.${VLAN_ID} type vlan id $VLAN_ID 2>/dev/null || true
            ip addr flush dev ${IFACE}.${VLAN_ID}
            ip addr add 192.168.${VLAN_ID}.1/24 dev ${IFACE}.${VLAN_ID}
            ip link set ${IFACE}.${VLAN_ID} up
            AUTH_LIST="$AUTH_LIST $MAC"
        fi
    fi
done