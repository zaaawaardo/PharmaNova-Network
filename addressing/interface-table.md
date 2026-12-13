# Interface table — every Layer-3 interface

This is the table the configuration is typed from (§5 item 6). Physical interfaces first, then
sub-interfaces, then the peer. All routers are 2911; the serial port only exists after a
HWIC-2T is installed in **slot 0** (`Serial0/0/0`).

## 1. Modules to install before cabling

| Device | Module | Slot | Gives |
|---|---|---|---|
| G04-R-ADM | HWIC-2T | 0 | Serial0/0/0 (to ISP) |
| G04-R-PROD | HWIC-2T | 0 | Serial0/0/0 (to R-ENT, DCE end) |
| G04-R-ENT | HWIC-2T | 0 | Serial0/0/0 (to R-PROD) |
| G04-ISP | HWIC-2T | 0 | Serial0/0/0 (to R-ADM, DCE end) |
| G04-R-RD | — | — | no serial link |

## 2. G04-R-ADM — 172.27.8.0/24, two transit links, one provider link

| Interface | Address | Mask | VLAN / link | Peer (address) |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-ADM1 G0/1 |
| G0/0.10 | 172.27.8.1 | 255.255.255.192 | VLAN 10 | hosts, DHCP relay → .130 |
| G0/0.20 | 172.27.8.65 | 255.255.255.224 | VLAN 20 | hosts, DHCP relay → .130 |
| G0/0.90 | 172.27.8.129 | 255.255.255.240 | VLAN 90 | SRV-INFRA .130, SRV-GEST .131 |
| G0/0.99 | 172.27.8.97 | 255.255.255.224 | VLAN 99 | switches .98–.102, PC-IT, relay → .130 |
| G0/1 | 172.27.11.129 | 255.255.255.252 | /30 to R&D | G04-R-RD G0/1 .130 |
| G0/2 | 172.27.11.138 | 255.255.255.252 | /30 to Production | G04-R-PROD G0/2 .137 |
| S0/0/0 | 198.51.100.66 | 255.255.255.252 | /30 to provider | G04-ISP S0/0/0 .65 |

OSPF: `router-id 1.1.1.1`; area 0 MD5; networks `172.27.8.0 0.0.0.255`,
`172.27.11.128 0.0.0.3`, `172.27.11.136 0.0.0.3`; all four LAN sub-interfaces passive.
Static: `ip route 0.0.0.0 0.0.0.0 198.51.100.65` (not redistributed).

## 3. G04-R-RD — 172.27.9.0/24, two transit links

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-RD1 G0/1 |
| G0/0.30 | 172.27.9.1 | 255.255.255.192 | VLAN 30 | labs, relay → .130 |
| G0/0.40 | 172.27.9.65 | 255.255.255.224 | VLAN 40 | instruments, relay → .130 |
| G0/0.99 | 172.27.9.97 | 255.255.255.240 | local mgmt (D1) | switches .98–.102 |
| G0/1 | 172.27.11.130 | 255.255.255.252 | /30 to Administration | R-ADM G0/1 .129 |
| G0/2 | 172.27.11.133 | 255.255.255.252 | /30 to Production | R-PROD G0/1 .134 |

OSPF: `router-id 2.2.2.2`; area 0 MD5; networks `172.27.9.0 0.0.0.255`,
`172.27.11.128 0.0.0.3`, `172.27.11.132 0.0.0.3`; LAN sub-interfaces passive.

## 4. G04-R-PROD — 172.27.10.0/24, three links (designated router of the campus)

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-PROD1 G0/1 |
| G0/0.60 | 172.27.10.1 | 255.255.255.192 | VLAN 60 | sensors, relay → .130 |
| G0/0.50 | 172.27.10.65 | 255.255.255.224 | VLAN 50 | supervision, relay → .130 |
| G0/0.99 | 172.27.10.97 | 255.255.255.240 | local mgmt (D1) | switches .98–.102 |
| G0/1 | 172.27.11.134 | 255.255.255.252 | /30 to R&D | R-RD G0/2 .133 |
| G0/2 | 172.27.11.137 | 255.255.255.252 | /30 to Administration | R-ADM G0/2 .138 |
| S0/0/0 | 172.27.11.141 | 255.255.255.252 | serial PPP/CHAP, DCE | R-ENT S0/0/0 .142 |

OSPF: `router-id 3.3.3.3`; area 0 MD5; networks `172.27.10.0 0.0.0.255`,
`172.27.11.132 0.0.0.3`, `172.27.11.136 0.0.0.3`, `172.27.11.140 0.0.0.3`; LAN sub-interfaces
passive. Serial link stays non-passive (it is the adjacency to the warehouse).

## 5. G04-R-ENT — 172.27.11.0/24, one serial link (stub)

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-ENT1 G0/1 |
| G0/0.80 | 172.27.11.1 | 255.255.255.224 | VLAN 80 | scanners, relay → .130 |
| G0/0.70 | 172.27.11.33 | 255.255.255.224 | VLAN 70 | office, relay → .130 |
| G0/0.99 | 172.27.11.65 | 255.255.255.240 | local mgmt (D1) | switches .66–.70 |
| S0/0/0 | 172.27.11.142 | 255.255.255.252 | serial PPP/CHAP, DTE | R-PROD S0/0/0 .141 |

OSPF: `router-id 4.4.4.4`; area 0 MD5; networks `172.27.11.0 0.0.0.127`,
`172.27.11.140 0.0.0.3`; LAN sub-interfaces passive. `default-information originate` is **not**
used here — only R-ADM owns the road to the provider.

> `172.27.11.0 0.0.0.127` covers VLAN 80, VLAN 70 and the `172.27.11.64/28` management block in
> one statement. The three sub-interfaces are still passive, so only the serial line forms an
> adjacency.

## 6. G04-ISP — provider edge, no OSPF

| Interface | Address | Mask | Link | Peer |
|---|---|---|---|---|
| S0/0/0 | 198.51.100.65 | 255.255.255.252 | /30, DCE 64 000 | R-ADM S0/0/0 .66 |
| G0/0 | 198.51.100.121 | 255.255.255.248 | /29 to the time source | NTP-EXT .123 |

No routing protocol, no CDP on G0/0, no SNMP, no Syslog: it is outside the campus trust domain.

## 7. Expected OSPF adjacencies — V4 says 8 FULL entries

| Router | Neighbours | FULL |
|---|---|---|
| R-ADM | R-RD, R-PROD | 2 |
| R-RD | R-ADM, R-PROD | 2 |
| R-PROD | R-RD, R-ADM, R-ENT | 3 |
| R-ENT | R-PROD | 1 |
| **Total** | | **8** |

R-PROD has three because it terminates the triangle *and* the warehouse link. Counting 4 links
instead of 8 entries is the classic mistake the brief warns about.

## 8. Layer-2 port schedule — Administration building

| Device | Port | Mode | VLAN | Connected to |
|---|---|---|---|---|
| SW-ADM1 | G0/1 | trunk | all | R-ADM G0/0 |
| SW-ADM1 | G0/2 | trunk | all | SW-ADM2 G0/1 |
| SW-ADM1 | Fa0/22 | trunk | all | SW-ADM5 G0/1 |
| SW-ADM1 | Fa0/23 | trunk | all | SW-ADM3 G0/1 |
| SW-ADM1 | Fa0/24 | trunk | all | SW-ADM4 G0/1 |
| SW-ADM1 | Fa0/1–21 | access, shutdown | 1 | unused growth reserve |
| SW-ADM2 | Fa0/1–24 | access | 10 | 24 administration hosts |
| SW-ADM3 | Fa0/1–20 | access | 10 | 20 administration hosts (VLAN 10 total 44) |
| SW-ADM3 | Fa0/21–24 | access | 20 | 4 quality-assurance hosts |
| SW-ADM4 | Fa0/1–14 | access | 20 | 14 quality-assurance hosts (VLAN 20 total 18) |
| SW-ADM4 | Fa0/15–16 | access | 90 | SRV-INFRA, SRV-GEST |
| SW-ADM4 | Fa0/17–24 | access | 90 | monitoring/printer addresses, spare |
| SW-ADM5 | Fa0/1 | access | 99 | PC-IT |
| SW-ADM5 | Fa0/2–4 | access | 99 | spare management ports |
| SW-ADM5 | Fa0/5–24 | access, shutdown | 1 | unused |
| SW-ADM1…5 | G0/1 | trunk | all | uplink towards the router path |

The other three buildings use the same five-switch shape with their own VLAN list (30/40, 50/60,
70/80) and their local management VLAN 99 instance.
