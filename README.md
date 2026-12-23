# A Virtualized Framework for Mitigating Lateral Threat Movement in IoT Networks via Dynamic 802.1X Access Control and Micro-Segmentation

- **Course:** 2701-PRJ3223 Capstone Project 2
- **Student:** Khoo Vivian
- **Institution:** Sunway University
- **Supervisor:** Dr. Pintu Lohar
- **Environment:** GNS3 Desktop + GNS3 VM (Alpine Linux Docker containers)

## Overview

This repository contains the portable GNS3 project file and extracted configuration/script files for a small, simulated GNS3 network implementing centralized FreeRADIUS authentication (802.1X EAP-MD5 and MAC Authentication Bypass), automated gateway VLAN provisioning on `Router-1`, and bidirectional inter-VLAN `iptables` `FORWARD DROP` filtering.

**Scope Note:** All evaluations were conducted within a small, simulated GNS3 environment and have not yet been validated in a real enterprise network. Empirical inter-VLAN isolation and connectivity validation was scoped strictly to ICMP Echo Request/Reply traffic (forwarded TCP/UDP application traffic was not tested), and unmanaged virtual switches in GNS3 do not enforce per-port Layer 2 switch admission.

## Repository Structure

```text
├── README.md
├── gns3_project/
│   └── CP2.gns3project
└── source_code_and_configs/
    ├── Corporate-PC-1/
    │   └── wpa_supplicant.conf        # 802.1X client config (/etc/wpa_supplicant.conf)
    ├── FreeRADIUS-1-1/
    │   ├── authorize                  # User & IoT MAC entries (/etc/raddb/mods-config/files/authorize)
    │   ├── clients.conf               # Active RADIUS client lines (/etc/raddb/clients.conf)
    │   └── eap.conf                   # EAP module configuration (/etc/raddb/mods-available/eap)
    ├── Router-1/
    │   ├── hostapd.conf               # 802.1X authenticator config
    │   ├── interfaces_and_routes.txt  # Router-1 IP interfaces and routing table
    │   ├── iptables_rules.txt         # Saved firewall rules (/etc/iptables.rules)
    │   └── mab-auth.sh                # Automated MAB script (/usr/local/bin/mab-auth.sh)
    └── Switches/
        └── switch_port_mappings.txt   # Built-in GNS3 switch VLAN/trunk port mappings
```

## Network Topology & Switch Summary

| Plane / Segment | Subnet | Key Nodes & Switch Ports |
| :--- | :--- | :--- |
| AAA Control Plane | `10.0.0.0/24` | `Router-1` (`10.0.0.1`), `FreeRADIUS-1-1` (`10.0.0.2`, UDP `1812`) |
| IoT VLAN 10 | `192.168.10.0/24` | `Router-1` `eth2.10` (`192.168.10.1/24`), `IoT_Switch` (`e0` `IoT-Camera-1` / `192.168.10.10`, `e1` `IoT-Sensor-1`, `e3` `Rogue-IoT` as VLAN 10 access; `e2` `dot1q` trunk to `Router-1` `eth2`) |
| Corporate VLAN 20 | `192.168.20.0/24` | `Coorperate_SW` (`e0–e2` `Corporate-PC-1` / `192.168.20.10`, `Corporate-PC-2`, `Corporate-PC-3` as VLAN 20 access; `e3` `dot1q` trunk to `Router-1` `eth1`) |

- `Coorperate_SW` in the `CP2.gns3project` canvas corresponds to `Corporate_SW` in the written report. Full port-by-port tables are documented in `source_code_and_configs/Switches/switch_port_mappings.txt`.
- `NAT1` is present on the canvas but disconnected and inactive during evaluation.

## Restoring Firewall Rules After Container Restart

Because `iptables` rules live in kernel memory on Alpine Linux Docker containers, they are not automatically active after restarting `Router-1`. After starting `Router-1` in GNS3, restore the saved Scenario B rules manually:

```sh
iptables-restore < /etc/iptables.rules
iptables -L FORWARD -v -n --line-numbers
```

Expected `FORWARD` chain policy: `DROP`, with `ESTABLISHED,RELATED` accepted first, followed by bidirectional `DROP` rules between `192.168.10.0/24` and `192.168.20.0/24`.

## Notes on Excluded Files and Credentials

- **GNS3 VM Image:** The full GNS3 VM disk image is excluded due to file size. To import `gns3_project/CP2.gns3project`, use a standard GNS3 Desktop + GNS3 VM installation from the official GNS3 release.
- **Packet Captures & Evidence:** Wireshark capture screenshots and benchmark figures are embedded directly within the submitted Capstone 2 report; raw `.pcap`/`.pcapng` files are not included in this repository.
- **Credentials:** Any RADIUS shared secrets or test-account credentials inside `clients.conf`, `authorize`, `hostapd.conf`, and `wpa_supplicant.conf` are isolated local GNS3 lab values only.
- **Written Deliverables:** The final Capstone 2 report and logbook are submitted separately via eLearn.
