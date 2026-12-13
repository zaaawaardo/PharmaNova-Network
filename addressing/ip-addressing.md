# IPv4 addressing plan

Rule (§4.2): `required = ceil((hosts + other) × 1.20) + 1 gateway`; the prefix is the longest one
whose usable count satisfies it; gateway at the first usable address; point-to-point links `/30`.
Masks: `/24 = .0`, `/25 = .128`, `/26 = .192`, `/27 = .224`, `/28 = .240`, `/30 = .252`.

## 1. User and service subnets

Largest prefix first inside each site block — that ordering is VLSM.

### Administration — 172.27.8.0/24

| VLAN | Segment | H+O | ×1.2 | Need | Prefix | Mask | Network | First usable | Last usable | Broadcast | Gateway | Usable | Free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 10 | Management and administration | 44 | 53 | 54 | /26 | 255.255.255.192 | 172.27.8.0 | 172.27.8.1 | 172.27.8.62 | 172.27.8.63 | 172.27.8.1 | 62 | 8 |
| 20 | Quality assurance | 18 | 22 | 23 | /27 | 255.255.255.224 | 172.27.8.64 | 172.27.8.65 | 172.27.8.94 | 172.27.8.95 | 172.27.8.65 | 30 | 7 |
| 99 | Network management | 20 | 24 | 25 | /27 | 255.255.255.224 | 172.27.8.96 | 172.27.8.97 | 172.27.8.126 | 172.27.8.127 | 172.27.8.97 | 30 | 5 |
| 90 | Servers | 10 | 12 | 13 | /28 | 255.255.255.240 | 172.27.8.128 | 172.27.8.129 | 172.27.8.142 | 172.27.8.143 | 172.27.8.129 | 14 | 1 |

### R&D — 172.27.9.0/24

| VLAN | Segment | H+O | ×1.2 | Need | Prefix | Mask | Network | First usable | Last usable | Broadcast | Gateway | Usable | Free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 30 | R&D labs | 35 | 42 | 43 | /26 | 255.255.255.192 | 172.27.9.0 | 172.27.9.1 | 172.27.9.62 | 172.27.9.63 | 172.27.9.1 | 62 | 19 |
| 40 | Analytical instruments | 22 | 27 | 28 | /27 | 255.255.255.224 | 172.27.9.64 | 172.27.9.65 | 172.27.9.94 | 172.27.9.95 | 172.27.9.65 | 30 | 2 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.9.96 | 172.27.9.97 | 172.27.9.110 | 172.27.9.111 | 172.27.9.97 | 14 | 7 |

### Production — 172.27.10.0/24

| VLAN | Segment | H+O | ×1.2 | Need | Prefix | Mask | Network | First usable | Last usable | Broadcast | Gateway | Usable | Free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 60 | Clean-room sensors | 30 | 36 | 37 | /26 | 255.255.255.192 | 172.27.10.0 | 172.27.10.1 | 172.27.10.62 | 172.27.10.63 | 172.27.10.1 | 62 | 25 |
| 50 | Production supervision | 15 | 18 | 19 | /27 | 255.255.255.224 | 172.27.10.64 | 172.27.10.65 | 172.27.10.94 | 172.27.10.95 | 172.27.10.65 | 30 | 11 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.10.96 | 172.27.10.97 | 172.27.10.110 | 172.27.10.111 | 172.27.10.97 | 14 | 7 |

### Warehouse — 172.27.11.0/24

| VLAN | Segment | H+O | ×1.2 | Need | Prefix | Mask | Network | First usable | Last usable | Broadcast | Gateway | Usable | Free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 80 | Wi-Fi scanners | 20 | 24 | 25 | /27 | 255.255.255.224 | 172.27.11.0 | 172.27.11.1 | 172.27.11.30 | 172.27.11.31 | 172.27.11.1 | 30 | 5 |
| 70 | Warehouse office | 12 | 15 | 16 | /27 | 255.255.255.224 | 172.27.11.32 | 172.27.11.33 | 172.27.11.62 | 172.27.11.63 | 172.27.11.33 | 30 | 14 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.11.64 | 172.27.11.65 | 172.27.11.78 | 172.27.11.79 | 172.27.11.65 | 14 | 7 |

**Read the `Free` column**: VLAN 90 ends with one spare address — a `/29` could not hold ten
servers plus a gateway, and a `/27` would have burned seventeen addresses that a production VLAN
needed. That is the whole VLSM argument (Q2).

## 2. Transit, provider and edge links

| Link | Subnet | Mask | Network | End A | End B | Broadcast |
|---|---|---|---|---|---|---|
| R-ADM — R-RD | 172.27.11.128/30 | 255.255.255.252 | 172.27.11.128 | 172.27.11.129 R-ADM | 172.27.11.130 R-RD | 172.27.11.131 |
| R-RD — R-PROD | 172.27.11.132/30 | 255.255.255.252 | 172.27.11.132 | 172.27.11.133 R-RD | 172.27.11.134 R-PROD | 172.27.11.135 |
| R-PROD — R-ADM | 172.27.11.136/30 | 255.255.255.252 | 172.27.11.136 | 172.27.11.137 R-PROD | 172.27.11.138 R-ADM | 172.27.11.139 |
| R-PROD — R-ENT (serial, PPP/CHAP) | 172.27.11.140/30 | 255.255.255.252 | 172.27.11.140 | 172.27.11.141 R-PROD | 172.27.11.142 R-ENT | 172.27.11.143 |
| R-ADM — ISP (provider) | 198.51.100.64/30 | 255.255.255.252 | 198.51.100.64 | 198.51.100.66 R-ADM | 198.51.100.65 ISP | 198.51.100.67 |
| ISP — NTP-EXT | 198.51.100.120/29 | 255.255.255.248 | 198.51.100.120 | 198.51.100.121 ISP | 198.51.100.123 NTP-EXT | 198.51.100.127 |

The provider block is fixed by the brief (`.64/30`, provider `.65`); the ISP-to-NTP-EXT `/29` is
ours to place and is kept outside `172.27.8.0/22` because it is provider space.

## 3. Static address register

| Address | Device | Subnet | Why static |
|---|---|---|---|
| 172.27.8.97 | R-ADM G0/0.99 | VLAN 99 | default gateway of the management VLAN |
| 172.27.8.98 – .102 | G04-SW-ADM1…5 Vlan99 | VLAN 99 | polled by SNMP, NTP client, SSH target |
| 172.27.8.129 | R-ADM G0/0.90 | VLAN 90 | gateway of the server subnet |
| 172.27.8.130 | SRV-INFRA | VLAN 90 | DNS and DHCP — every relay points at it |
| 172.27.8.131 | SRV-GEST | VLAN 90 | Syslog, SNMP manager, backup NTP |
| 172.27.9.97 | R-RD G0/0.99 | R&D mgmt | local management gateway |
| 172.27.9.98 – .102 | G04-SW-RD1…5 | R&D mgmt | SNMP/NTP/SSH targets |
| 172.27.10.97 | R-PROD G0/0.99 | PROD mgmt | local management gateway |
| 172.27.10.98 – .102 | G04-SW-PROD1…5 | PROD mgmt | SNMP/NTP/SSH targets |
| 172.27.11.65 | R-ENT G0/0.99 | ENT mgmt | local management gateway |
| 172.27.11.66 – .70 | G04-SW-ENT1…5 | ENT mgmt | SNMP/NTP/SSH targets |
| 172.27.8.111 | PC-IT (first lease) | VLAN 99 | informational; DHCP lease range |

A switch cannot be a DHCP client for its management address, and the server may be down — that is
why every management address is static (Q2).

## 4. DHCP pools — SRV-INFRA 172.27.8.130

One server for the whole campus, reached by `ip helper-address 172.27.8.130` on every LAN
sub-interface. No pool exists on any router (§4.1).

| Pool | VLAN | Gateway | Start | Mask | Max leases | Range used | DNS |
|---|---|---|---|---|---|---|---|
| V10 | 10 | 172.27.8.1 | 172.27.8.2 | 255.255.255.192 | 61 | .2 – .62 | 172.27.8.130 |
| V20 | 20 | 172.27.8.65 | 172.27.8.66 | 255.255.255.224 | 29 | .66 – .94 | 172.27.8.130 |
| V99 | 99 | 172.27.8.97 | 172.27.8.111 | 255.255.255.224 | 16 | .111 – .126 | 172.27.8.130 |
| V30 | 30 | 172.27.9.1 | 172.27.9.2 | 255.255.255.192 | 61 | .2 – .62 | 172.27.8.130 |
| V40 | 40 | 172.27.9.65 | 172.27.9.66 | 255.255.255.224 | 29 | .66 – .94 | 172.27.8.130 |
| V50 | 50 | 172.27.10.65 | 172.27.10.66 | 255.255.255.224 | 29 | .66 – .94 | 172.27.8.130 |
| V60 | 60 | 172.27.10.1 | 172.27.10.2 | 255.255.255.192 | 61 | .2 – .62 | 172.27.8.130 |
| V70 | 70 | 172.27.11.33 | 172.27.11.34 | 255.255.255.224 | 29 | .34 – .62 | 172.27.8.130 |
| V80 | 80 | 172.27.11.1 | 172.27.11.2 | 255.255.255.224 | 29 | .2 – .30 | 172.27.8.130 |

VLAN 90 has **no pool**: both servers and the eight monitoring/print addresses are static.
The VLAN 99 pool starts at `.111`, not `.101`, because `.98`–`.102` are switch SVIs (D3).

## 5. DNS — zone `pharmanova.dz` on SRV-INFRA

| Name | Address | Needed by |
|---|---|---|
| r-adm.pharmanova.dz | 172.27.8.97 | SSH by name, Q10 evidence |
| r-rd.pharmanova.dz | 172.27.9.97 | merge/troubleshooting |
| r-prod.pharmanova.dz | 172.27.10.97 | merge/troubleshooting |
| r-ent.pharmanova.dz | 172.27.11.65 | merge/troubleshooting |
| sw-adm1…5.pharmanova.dz | 172.27.8.98 – .102 | polling by name |
| srv-infra.pharmanova.dz | 172.27.8.130 | DHCP clients' forwarder, requires §7 of the brief |
| srv-gest.pharmanova.dz | 172.27.8.131 | monitoring station, Syslog target |
| pc-it.pharmanova.dz | 172.27.8.111 | informational, first DHCP lease |

## 6. Non-overlap proof

* `172.27.8.0/24`: `.0/26` + `.64/27` + `.96/27` + `.128/28` = `.0–.143`; `.144–.255` free. No
  two blocks share a bit: `/26` ends on `.63`, the `/27` starts at `.64`.
* `172.27.9.0/24`: `.0/26` + `.64/27` + `.96/28` = `.0–.111`; free from `.112`.
* `172.27.10.0/24`: same layout as R&D.
* `172.27.11.0/24`: `.0/27` + `.32/27` + `.64/28` = `.0–.79`; transit `.128–.143`; free
  `.80–.127` and `.144–.255`. The last transit `/30` ends at `.143`, the free tail starts at
  `.144` — no overlap.
* `172.27.11.128/25` contains exactly the four transit `/30`s and nothing else.
* Provider space `198.51.100.64/30` and `198.51.100.120/29` are outside `172.27.8.0/22`.

## 7. Totals

| Measurement | Value |
|---|---|
| Addressable devices required by §3.2 | 226 |
| Usable addresses allocated to site subnets | 62+30+30+14 + 62+30+14 + 62+30+14 + 30+30+14 = **422** |
| Transit addresses allocated | 5 links × 2 usable = 10 |
| Campus block consumed | 4 × /24 = 1 024, of which 432 allocated |
| Reserve (visible, unallocated) | ~58 % of the `/22` |

The reserve is deliberate: it is growth at 20 % *plus* the next site block the client may buy.
