# VLAN and segmentation plan

Source: `Subject14_Brief.pdf` §3.2 (segments), §4.1 (constraints), §4.2 (sizing rule).
All arithmetic is repeated in `addressing/ip-addressing.md` so it can be checked line by line.

## 1. Address space

`172.27.8.0/22` — four contiguous `/24` blocks, one per site:

| Site | Block | Bought by the client for |
|---|---|---|
| Administration | 172.27.8.0/24 | VLANs 10, 20, 90, 99 |
| R&D | 172.27.9.0/24 | VLANs 30, 40 + local management |
| Production | 172.27.10.0/24 | VLANs 50, 60 + local management |
| Warehouse | 172.27.11.0/24 | VLANs 70, 80 + local management + transit /30s |

Transit and provider links are collected in one block, `172.27.11.128/25`, so the routing domain
is visible at a glance and the host blocks stay clean (§4.2).

## 2. VLAN table

| VLAN | Name | Site | Purpose | Subnet | Gateway |
|---|---|---|---|---|---|
| 10 | MGMT-ADMIN | ADM | Management and administration (44 devices) | 172.27.8.0/26 | 172.27.8.1 |
| 20 | QA | ADM | Quality assurance (18) | 172.27.8.64/27 | 172.27.8.65 |
| 90 | SERVERS | ADM | DNS, DHCP, NTP, SNMP, Syslog (10) | 172.27.8.128/28 | 172.27.8.129 |
| 99 | NET-MGMT | ADM | Device management, PC-IT (see D1) | 172.27.8.96/27 | 172.27.8.97 |
| 30 | RD-LABS | R&D | Laboratory workstations (35) | 172.27.9.0/26 | 172.27.9.1 |
| 40 | RD-INSTR | R&D | Analytical instruments (22) | 172.27.9.64/27 | 172.27.9.65 |
| 50 | PROD-SUP | PROD | Production supervision (15) | 172.27.10.64/27 | 172.27.10.65 |
| 60 | CLEANROOM | PROD | Clean-room sensors (30) | 172.27.10.0/26 | 172.27.10.1 |
| 70 | WH-OFFICE | ENT | Warehouse office (12) | 172.27.11.32/27 | 172.27.11.33 |
| 80 | WH-SCANNERS | ENT | Wi-Fi scanners (20) | 172.27.11.0/27 | 172.27.11.1 |

Ten user/service VLANs plus four management instances — the management addresses, their
justification and the deviation from a single campus gateway are in **D1** of
`DESIGN-DECISIONS.md`.

## 3. Why these VLANs exist (Q1, in one paragraph)

Segmentation follows trust and traffic, not geography. The servers (VLAN 90) are isolated because
every subnet depends on them and because monitoring and name resolution must not sit in a user
broadcast domain. Network management (VLAN 99) is separate so that no user PC shares a subnet
with a device login: SSH and SNMP are filtered by one access list per management subnet, radio
and sensor broadcast does not delay polling, and a user VLAN that grows never forces a renumber of
the infrastructure. Instruments (VLAN 40) and clean-room sensors (VLAN 60) are their own VLANs
because they are the least controllable devices on the campus and the easiest to quarantine.

## 4. Layer 2 design

* One 2960-24TT distribution switch per building (`G04-SW-<site>1`) trunked to the router's
  `G0/0`; four access switches trunked to it (five switches per site, D2).
* **Native VLAN stays 1** and carries no user traffic; no VLAN 1 SVI is configured anywhere.
* **All access ports** are `switchport mode access`, `spanning-tree portfast`, `no cdp enable`.
* **All unused ports** are administratively shut down, left in VLAN 1.
* Inter-VLAN routing is done by 802.1Q sub-interfaces on the building router — no Layer 3
  switch, no SVI acting as a gateway (§4.1: "inter-VLAN routing by sub-interfaces").
* Spanning tree: 2960 defaults (PVST+) are sufficient — each building is a tree, the triangle is
  routed, so no loop exists between buildings.

## 5. Layer 3 boundaries

| Boundary | Where it is enforced |
|---|---|
| VLAN ↔ VLAN | sub-interfaces on the building router |
| Building ↔ building | OSPF area 0, MD5, over the triangle `/30`s |
| Campus ↔ provider | default route on R-ADM towards 198.51.100.65, **not** advertised into OSPF |
| Warehouse ↔ campus | serial PPP with CHAP, OSPF point-to-point adjacency |

The default route is not redistributed: the other devices need the provider only as *their*
NTP reference, and they reach it through R-ADM's default route. Redistributing it would make
R-ADM the transit for internet traffic it does not have the capacity for (§4.2, Q4).

## 6. Growth reserve

The sizing rule already builds 20 % into every subnet. On top of that, the tail of each `/24`
stays unallocated and is visible in the plan:

| Site | Unallocated inside the site block |
|---|---|
| ADM | 172.27.8.144/28 → 172.27.8.255 |
| R&D | 172.27.9.112/28 → 172.27.9.255 |
| Production | 172.27.10.112/28 → 172.27.10.255 |
| Warehouse | 172.27.11.80/28 → 172.27.11.127 and 172.27.11.144/28 → 172.27.11.255 |

That reserve is what makes the plan survive a new production line without renumbering, and it is
the argument against FLSM (D11).
