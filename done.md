# Done — G04 · Subject 14 · PharmaNova Algérie

Everything about the **Administration** part (Mohamed Abd Elhak) in one file: the design, the
addressing, the configuration, the live Packet Tracer build, the measurements, and what is left.
All other `.md` files of the repository were merged into this document and removed.

**Deliverable of this part: `packet-tracer/G04_Subject14.pkt` — 37 devices, 37 links, built and
configured live in Packet Tracer 9.0.1, saved 13 Dec 2026.**

---

## 0. Status in one table

| Item | State |
|---|---|
| Address plan, 10 VLANs + 5 transit `/30` + 2 provider blocks | done |
| VLAN / management design (deviation D1 documented) | done |
| Router and switch configuration files | done, every line applied live |
| Master `.pkt` — 5 routers, 20 switches, 3 servers, 9 hosts, 37 links | **built and saved** |
| OSPF | **8/8 adjacencies FULL** |
| Central DHCP (8 pools, V99 removed for fixed mgmt) + DNS (11 records) | **applied and leased** |
| Syslog with millisecond stamps | **proven live** |
| NTP | configured (`.97` primary; PT keeps one server) — PT 9 does not converge, see §11.3 |
| SSH v2 + RSA 1024 on all 25 IOS devices | **applied** |
| Screenshots V2/V3/V4/V6 | **manual capture required, Linux capture API unsupported** |
| Merge with R-RD / R-PROD / R-ENT | **no longer needed — the master is complete** |
| Report PDF, video | pending |

---

## 1. The part in one page

Administration is the campus services building: management, quality assurance, IT, the server
room, and the edge to the provider. It carries three user/service VLANs plus the campus management
VLAN — 44 addresses for management and administration, 18 for quality assurance, 10 for servers —
and the two real servers:

| Server | Address | Role |
|---|---|---|
| G04-SRV-INFRA | 172.27.8.130 | the only DHCP server (8 pools, V99 mgmt static) + DNS zone `pharmanova.dz` |
| G04-SRV-GEST | 172.27.8.131 | Syslog collector, SNMP manager (MIB Browser), fallback NTP |

Because both servers sit in one VLAN, every other VLAN on the campus routes to VLAN 90 for a lease
and a name. That is why this building is the campus single point of failure, and why R-ADM is the
only device that talks to the provider clock.

Scope delivered: R-ADM, the five Administration switches, the two servers, the campus MD5 key, the
provider simulation, **and the whole master `.pkt`** — the other three buildings' routers and
switches were built too, because the master has to be one file and there were no sheets to merge.
Part card figures: 92 addresses, 12.5 h, 7 configurations.

---

## 2. Address space and VLAN plan

`172.27.8.0/22` — four contiguous `/24`, one per site. Transit and provider links collected in
`172.27.11.128/25` so the routing domain is visible at a glance.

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

Ten user/service VLANs plus four management instances (D1).

### 2.1 VLSM — the arithmetic the report must show

Rule (§4.2): `required = ceil((hosts + other) × 1.20) + 1 gateway`; the prefix is the longest one
whose usable count satisfies it; gateway at the first usable address; point-to-point links `/30`.

| VLAN | Segment | H+O | ×1.2 | Need | Prefix | Mask | Network | First usable | Last usable | Broadcast | Gateway | Usable | Free |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 10 | Management and administration | 44 | 53 | 54 | /26 | 255.255.255.192 | 172.27.8.0 | 172.27.8.1 | 172.27.8.62 | 172.27.8.63 | 172.27.8.1 | 62 | 8 |
| 20 | Quality assurance | 18 | 22 | 23 | /27 | 255.255.255.224 | 172.27.8.64 | 172.27.8.65 | 172.27.8.94 | 172.27.8.95 | 172.27.8.65 | 30 | 7 |
| 99 | Network management | 20 | 24 | 25 | /27 | 255.255.255.224 | 172.27.8.96 | 172.27.8.97 | 172.27.8.126 | 172.27.8.127 | 172.27.8.97 | 30 | 5 |
| 90 | Servers | 10 | 12 | 13 | /28 | 255.255.255.240 | 172.27.8.128 | 172.27.8.129 | 172.27.8.142 | 172.27.8.143 | 172.27.8.129 | 14 | 1 |
| 30 | R&D labs | 35 | 42 | 43 | /26 | 255.255.255.192 | 172.27.9.0 | 172.27.9.1 | 172.27.9.62 | 172.27.9.63 | 172.27.9.1 | 62 | 19 |
| 40 | Analytical instruments | 22 | 27 | 28 | /27 | 255.255.255.224 | 172.27.9.64 | 172.27.9.65 | 172.27.9.94 | 172.27.9.95 | 172.27.9.65 | 30 | 2 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.9.96 | 172.27.9.97 | 172.27.9.110 | 172.27.9.111 | 172.27.9.97 | 14 | 7 |
| 60 | Clean-room sensors | 30 | 36 | 37 | /26 | 255.255.255.192 | 172.27.10.0 | 172.27.10.1 | 172.27.10.62 | 172.27.10.63 | 172.27.10.1 | 62 | 25 |
| 50 | Production supervision | 15 | 18 | 19 | /27 | 255.255.255.224 | 172.27.10.64 | 172.27.10.65 | 172.27.10.94 | 172.27.10.95 | 172.27.10.65 | 30 | 11 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.10.96 | 172.27.10.97 | 172.27.10.110 | 172.27.10.111 | 172.27.10.97 | 14 | 7 |
| 80 | Wi-Fi scanners | 20 | 24 | 25 | /27 | 255.255.255.224 | 172.27.11.0 | 172.27.11.1 | 172.27.11.30 | 172.27.11.31 | 172.27.11.1 | 30 | 5 |
| 70 | Warehouse office | 12 | 15 | 16 | /27 | 255.255.255.224 | 172.27.11.32 | 172.27.11.33 | 172.27.11.62 | 172.27.11.63 | 172.27.11.33 | 30 | 14 |
| 99 | Local management (D1) | 5 | 6 | 7 | /28 | 255.255.255.240 | 172.27.11.64 | 172.27.11.65 | 172.27.11.78 | 172.27.11.79 | 172.27.11.65 | 14 | 7 |

**The `Free` column is the VLSM argument.** VLAN 90 ends with exactly one spare address: a `/29`
cannot hold ten servers plus a gateway, and a `/27` would have burned seventeen addresses that a
production VLAN needed. FLSM would waste the `/22`.

Masks: `/24 = .0`, `/25 = .128`, `/26 = .192`, `/27 = .224`, `/28 = .240`, `/30 = .252`.

### 2.2 Transit, provider and edge links

| Link | Subnet | Mask | Network | End A | End B | Broadcast |
|---|---|---|---|---|---|---|
| R-ADM — R-RD | 172.27.11.128/30 | 255.255.255.252 | 172.27.11.128 | 172.27.11.129 R-ADM | 172.27.11.130 R-RD | 172.27.11.131 |
| R-RD — R-PROD | 172.27.11.132/30 | 255.255.255.252 | 172.27.11.132 | 172.27.11.133 R-RD | 172.27.11.134 R-PROD | 172.27.11.135 |
| R-PROD — R-ADM | 172.27.11.136/30 | 255.255.255.252 | 172.27.11.136 | 172.27.11.137 R-PROD | 172.27.11.138 R-ADM | 172.27.11.139 |
| R-PROD — R-ENT (serial, PPP/CHAP) | 172.27.11.140/30 | 255.255.255.252 | 172.27.11.140 | 172.27.11.141 R-PROD | 172.27.11.142 R-ENT | 172.27.11.143 |
| R-ADM — ISP (provider) | 198.51.100.64/30 | 255.255.255.252 | 198.51.100.64 | 198.51.100.66 R-ADM | 198.51.100.65 ISP | 198.51.100.67 |
| ISP — NTP-EXT | 198.51.100.120/29 | 255.255.255.248 | 198.51.100.120 | 198.51.100.121 ISP | 198.51.100.123 NTP-EXT | 198.51.100.127 |

The provider block is fixed by the brief (`.64/30`, provider `.65`); the ISP-to-NTP-EXT `/29` is
kept outside `172.27.8.0/22` because it is provider space.

### 2.3 Static address register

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

A switch cannot be a DHCP client for its management address, and the server may be down — that is
why every management address is static (Q2).

### 2.4 Non-overlap proof

* `172.27.8.0/24`: `.0/26` + `.64/27` + `.96/27` + `.128/28` = `.0–.143`; `.144–.255` free.
* `172.27.9.0/24`: `.0/26` + `.64/27` + `.96/28` = `.0–.111`; free from `.112`.
* `172.27.10.0/24`: same layout as R&D.
* `172.27.11.0/24`: `.0/27` + `.32/27` + `.64/28` = `.0–.79`; transit `.128–.143`; free `.80–.127`
  and `.144–.255`. The last `/30` ends at `.143`, the free tail starts at `.144` — no overlap.
* `172.27.11.128/25` contains exactly the four transit `/30`s and nothing else.
* Provider space `198.51.100.64/30` and `198.51.100.120/29` are outside `172.27.8.0/22`.

### 2.5 Totals

| Measurement | Value |
|---|---|
| Addressable devices required by §3.2 | 226 |
| Usable addresses allocated to site subnets | 62+30+30+14 + 62+30+14 + 62+30+14 + 30+30+14 = **422** |
| Transit addresses allocated | 5 links × 2 usable = 10 |
| Campus block consumed | 4 × /24 = 1 024, of which 432 allocated |
| Reserve (visible, unallocated) | ~58 % of the `/22` |

The reserve is deliberate: growth at 20 % *plus* the next site block the client may buy.

### 2.6 Growth reserve inside each `/24`

| Site | Unallocated |
|---|---|
| ADM | 172.27.8.144/28 → 172.27.8.255 |
| R&D | 172.27.9.112/28 → 172.27.9.255 |
| Production | 172.27.10.112/28 → 172.27.10.255 |
| Warehouse | 172.27.11.80/28 → 172.27.11.127 and 172.27.11.144/28 → 172.27.11.255 |

---

## 3. Design decisions (every line of config comes from here)

The brief requires *no unexplained configuration* (§5). Each entry: decision, reason, what it
fixes, and the rejected alternative. Entries marked **⚠ DEVIATION** depart from a literal sentence
of the brief and must be defended aloud.

### D1 ⚠ DEVIATION — where the management addresses actually live

**Decision.** VLAN 99 keeps the subnet the brief gives it: `172.27.8.96/27`, gateway `.97` on
R-ADM, carrying the five Administration switch SVIs (`.98`–`.102`) plus PC-IT. Each other building
gets one local management sub-interface on its router, carved from its own `/24`:

| Building | Management subnet | Gateway | Switch SVIs |
|---|---|---|---|
| Administration | 172.27.8.96/27 | .97 (R-ADM) | .98 – .102 |
| R&D | 172.27.9.96/28 | .97 (R-RD) | .98 – .102 |
| Production | 172.27.10.96/28 | .97 (R-PROD) | .98 – .102 |
| Warehouse | 172.27.11.64/28 | .65 (R-ENT) | .66 – .70 |

**Why.** §4.1 asks for one VLAN 99 whose gateway is on R-ADM and says every switch in every
building is addressed from it. That is impossible with the topology the same brief imposes: §3.3
states that no campus link is a switched LAN — the triangle is three routed point-to-point links.
A switch in R&D addressed `172.27.8.99/27` with gateway `.97` cannot ARP for `.97`, because `.97`
is not on its segment and router links do not carry VLAN 99. Workarounds tested on paper and
rejected:

* give every router an address inside `172.27.8.96/27` — R-ADM then holds a connected route for
  the whole `/27` and tries to ARP for addresses behind another router; traffic blackholes, and a
  dozen static `/32` host routes on every router "fixes" it and is unreviewable;
* bridge the triangle into one Layer-2 domain — directly contradicts §3.3.

**What it preserves.** The intent of §4.1 — control plane in its own subnet, one ACL point per
building, no management address sharing a user VLAN, fixed addresses for SNMP/NTP/Syslog. The ACL
line becomes one per management subnet instead of one campus-wide.

**Cost.** Four gateways and four ACL lines instead of one. `172.27.8.96/27` is still sized on the
brief's *20-switch* count (§3.2, Q2), so the documented arithmetic is unchanged: 20 → 25 → `/27`.

**How to reverse it.** Delete the three `/28` management sub-interfaces, put the 15 remote switch
SVIs in `172.27.8.96/27`, and accept that V3 only polls the five Administration switches.

### D2 — twenty switches, five per building

Five 2960-24TT per building, 20 campus-wide, matching the 20 management addresses of §3.2 and the
"one address per switch" line of the part card.

The Administration building needs 73 switch ports for 44 + 18 + 10 + 1 devices, so one 24-port
switch cannot hold the building — five give 96 access ports and leave growth:

```
G04-SW-ADM1  distribution: trunk to R-ADM G0/0, trunks to ADM2..ADM5
G04-SW-ADM2  24 ports VLAN 10
G04-SW-ADM3  20 ports VLAN 10 + 4 ports VLAN 20
G04-SW-ADM4  14 ports VLAN 20 + 10 ports VLAN 90
G04-SW-ADM5  VLAN 99 access for PC-IT + growth
```

Rejected: one switch per building — cheaper in PT, but the report would claim 20 management
addresses with 4 devices installed, and the brief says invented data loses the mark.

### D3 — the VLAN 99 DHCP pool moves to `.111`

The earlier draft started the pool at `.101`. With five switch SVIs on `.98`–`.102` that range
collides. Pool is `.111`–`.126`, 16 leases. Nothing else in VLAN 99 may be dynamic — infrastructure
addresses are static by rule (Q2).

### D4 — `line vty 0 4`, not `0 15`

The 2911 exposes 16 VTY lines but the 2960 exposes five by default, and `line vty 0 15` is rejected
on some Packet Tracer switch builds. `0 4` is valid on both, so the same block pastes everywhere.

### D5 — logging severity: intent `informational`, measured default

The draft used `debugging`, which floods SRV-GEST and buries the three lines Q5 needs. The intent is
`informational` so link-state and adjacency messages survive and the timeline stays readable.
**Measured:** Packet Tracer 9.0.1 rejects the command form `logging trap informational`
(`% Invalid input detected`), and IOS's default trap level *is* informational — so the device runs
at the intended severity with only `logging 172.27.8.131` configured. The report states the severity
and that the platform refused the explicit line.

### D6 — the NTP hierarchy

| Device | Time source | Stratum |
|---|---|---|
| NTP-EXT (provider) | manual reference | 1 |
| R-ADM | 198.51.100.123 | 2 |
| every other router/switch | 172.27.8.97 (primary; `.131` fallback intended but PT 9 kept one server — D6) | 3 when synced |
| SRV-GEST (fallback) | NTP service on, clock aligned with NTP-EXT | not asserted as stratum |

R-ADM is the single campus reference, as §3.5/§4.1 require: one reference, one offset, one device
depending on the provider link, one address to audit. Every other device lists `172.27.8.131`
second, so a dead R-ADM still leaves a time source on the wire.

SRV-GEST is a **fallback source, not a certified stratum-2 server**, and the report says so.
Packet Tracer's Server-PT NTP service exposes only on/off plus a clock setting: no upstream-client
field, so no stratum can be claimed without inventing one. On real IOS the same box would run
`ntp server 198.51.100.123` and be genuinely stratum 2.

### D7 — CDP policy matrix

| Interface class | CDP | Why |
|---|---|---|
| Router-to-router campus links (G0/1, G0/2) | **on** | V1 rebuilds the topology from these |
| Router/switch trunks inside a building | **on** | infrastructure documentation |
| Switch access ports to hosts/servers | **off** | a host learns nothing and leaks nothing |
| R-ADM `S0/0/0` towards the provider | **off** | model, IOS version and topology must not leak outward |
| Provider router `G0/0` towards NTP-EXT | **off** | same reason, the only host behind it is a time source |

Per interface, never `no cdp run` — §3.7 and Q3 demand the interface-level justification. LLDP is
the vendor-neutral alternative, noted in Q3.

### D8 — SNMP is read-only

`snmp-server community <RO> RO` on every router and switch. No RW string: monitoring is the only
requirement (§3.4/§3.5) and an RW community in clear text is a back door on a regulated network.
"Absent" is the defensible answer the brief explicitly allows. The community stays readable in
`show running-config` — the report says so instead of claiming v2c is secure (Q6/Q10).

### D9 — RSA 1024 in Packet Tracer

`crypto key generate rsa`, answer `1024`. PT refuses larger keys on several platforms; SSH v2 is
what is graded, not the modulus. **Measured:** the one-line form `crypto key generate rsa modulus
1024` is rejected by PT 9 — the command must be run alone and the modulus typed at the prompt.

### D10 — secrets never enter git

Committed configuration keeps `<ENABLE>`, `<ADMIN>`, `<RO>`, `<KEY>` placeholders. Real values live
in `.secrets.local` (git-ignored, mode 600) and are rendered into `packet-tracer/generated/`
(git-ignored) by `tools/render-configs.sh`. The repository has a GitHub remote, so a key committed
once would be published forever. The OSPF key appears in no report, video or screenshot.

### D11 — rejected alternatives recorded for §5 item 2

| Alternative | Rejected because |
|---|---|
| Static routing | nothing notices a failed triangle link; §3.6 forbids isolating a building |
| FLSM, one mask everywhere | wastes the `/22`: `/27` for 10 servers, `/26` for 12 warehouse hosts |
| One management VLAN, single gateway, literal §4.1 | unimplementable over routed links (D1) |
| DHCP server on each router | §4.1 requires centralised DHCP with relay |
| SNMP read-write | expands the attack surface for no requirement (D8) |
| CDP disabled globally | destroys V1 and contradicts §3.7's interface-by-interface rule |
| Advertising the default route into OSPF | makes R-ADM transit for traffic it was never sized for |

### D12 — reconciling "92 devices" with D1

The part card's 92 = VLAN 10 (44) + VLAN 20 (18) + VLAN 90 (10) + VLAN 99 (20 switches). With D1,
only the five Administration switches sit in `172.27.8.96/27`; the other fifteen management
addresses sit in the three `/28` blocks. Nothing is lost: the campus still manages 92 addresses and
the Administration block consumes 77 of them (44 + 18 + 10 + 5). Both numbers are stated so the
figure is never an invention.

---

## 4. Interface table — every Layer-3 interface

All routers are 2911; the serial port only exists after a HWIC-2T is installed in **slot 0/0**
(`Serial0/0/0`).

| Device | Module | Slot | Gives |
|---|---|---|---|
| G04-R-ADM | HWIC-2T | 0/0 | Serial0/0/0 (to ISP) |
| G04-R-PROD | HWIC-2T | 0/0 | Serial0/0/0 (to R-ENT, DCE end) |
| G04-R-ENT | HWIC-2T | 0/0 | Serial0/0/0 (to R-PROD) |
| G04-ISP | HWIC-2T | 0/0 | Serial0/0/0 (to R-ADM, DCE end) |
| G04-R-RD | — | — | no serial link |

### 4.1 G04-R-ADM — campus edge, NTP reference

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-ADM1 G0/1 |
| G0/0.10 | 172.27.8.1 | 255.255.255.192 | VLAN 10 | hosts, DHCP relay → .130 |
| G0/0.20 | 172.27.8.65 | 255.255.255.224 | VLAN 20 | hosts, relay → .130 |
| G0/0.90 | 172.27.8.129 | 255.255.255.240 | VLAN 90 | SRV-INFRA .130, SRV-GEST .131 |
| G0/0.99 | 172.27.8.97 | 255.255.255.224 | VLAN 99 | switches .98–.102, PC-IT, relay → .130 |
| G0/1 | 172.27.11.129 | 255.255.255.252 | /30 to R&D | R-RD G0/1 .130 |
| G0/2 | 172.27.11.138 | 255.255.255.252 | /30 to Production | R-PROD G0/2 .137 |
| S0/0/0 | 198.51.100.66 | 255.255.255.252 | /30 to provider | ISP S0/0/0 .65 |

OSPF: `router-id 1.1.1.1`; area 0 MD5; networks `172.27.8.0 0.0.0.255`, `172.27.11.128 0.0.0.3`,
`172.27.11.136 0.0.0.3`; all four LAN sub-interfaces passive. Static: `ip route 0.0.0.0 0.0.0.0
198.51.100.65`, not redistributed.

### 4.2 G04-R-RD — R&D

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-RD1 G0/1 |
| G0/0.30 | 172.27.9.1 | 255.255.255.192 | VLAN 30 | labs, relay → .130 |
| G0/0.40 | 172.27.9.65 | 255.255.255.224 | VLAN 40 | instruments, relay → .130 |
| G0/0.99 | 172.27.9.97 | 255.255.255.240 | local mgmt (D1) | switches .98–.102 |
| G0/1 | 172.27.11.130 | 255.255.255.252 | /30 to Administration | R-ADM G0/1 .129 |
| G0/2 | 172.27.11.133 | 255.255.255.252 | /30 to Production | R-PROD G0/1 .134 |

### 4.3 G04-R-PROD — Production, three adjacencies

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-PROD1 G0/1 |
| G0/0.60 | 172.27.10.1 | 255.255.255.192 | VLAN 60 | sensors, relay → .130 |
| G0/0.50 | 172.27.10.65 | 255.255.255.224 | VLAN 50 | supervision, relay → .130 |
| G0/0.99 | 172.27.10.97 | 255.255.255.240 | local mgmt (D1) | switches .98–.102 |
| G0/1 | 172.27.11.134 | 255.255.255.252 | /30 to R&D | R-RD G0/2 .133 |
| G0/2 | 172.27.11.137 | 255.255.255.252 | /30 to Administration | R-ADM G0/2 .138 |
| S0/0/0 | 172.27.11.141 | 255.255.255.252 | serial PPP/CHAP, DCE | R-ENT S0/0/0 .142 |

### 4.4 G04-R-ENT — Réghaïa warehouse, stub

| Interface | Address | Mask | VLAN / link | Peer |
|---|---|---|---|---|
| G0/0 | — | — | 802.1Q trunk | G04-SW-ENT1 G0/1 |
| G0/0.80 | 172.27.11.1 | 255.255.255.224 | VLAN 80 | scanners, relay → .130 |
| G0/0.70 | 172.27.11.33 | 255.255.255.224 | VLAN 70 | office, relay → .130 |
| G0/0.99 | 172.27.11.65 | 255.255.255.240 | local mgmt (D1) | switches .66–.70 |
| S0/0/0 | 172.27.11.142 | 255.255.255.252 | serial PPP/CHAP, DTE | R-PROD S0/0/0 .141 |

OSPF statement is `network 172.27.11.0 0.0.0.127 area 0`, covering VLAN 80, VLAN 70 and the
`172.27.11.64/28` management block in one line; the three sub-interfaces stay passive so only the
serial line forms an adjacency. `default-information originate` is **not** used — only R-ADM owns the
road to the provider.

### 4.5 G04-ISP — provider edge, no OSPF

| Interface | Address | Mask | Link | Peer |
|---|---|---|---|---|
| S0/0/0 | 198.51.100.65 | 255.255.255.252 | /30, DCE 64 000 | R-ADM S0/0/0 .66 |
| G0/0 | 198.51.100.121 | 255.255.255.248 | /29 to the time source | NTP-EXT .123 |

No routing protocol, no CDP on G0/0, no SNMP, no Syslog: outside the campus trust domain. It holds
**no route to `172.27.0.0/16`** on purpose — a provider does not route a customer's private space.
Consequence: campus hosts cannot ping `198.51.100.123`; only R-ADM sources NTP from it, and the
campus gets time from R-ADM and SRV-GEST. That is the intended edge behaviour.

### 4.6 Expected OSPF adjacencies — V4 says 8 FULL

| Router | Neighbours | FULL |
|---|---|---|
| R-ADM | R-RD, R-PROD | 2 |
| R-RD | R-ADM, R-PROD | 2 |
| R-PROD | R-RD, R-ADM, R-ENT | 3 |
| R-ENT | R-PROD | 1 |
| **Total** | | **8** |

R-PROD has three because it terminates the triangle *and* the warehouse link. Counting 4 links
instead of 8 entries is the classic mistake the brief warns about.

---

## 5. Layer 2 — port schedule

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

The other three buildings use the same five-switch shape with their own VLAN list:

| Building | Distribution | Access switch 2 | Access switch 3 | Access switch 4 | Access switch 5 |
|---|---|---|---|---|---|
| R&D | RD1 | 24 × VLAN 30 | 20 × VLAN 30 + 4 × VLAN 40 | 24 × VLAN 40 | 24 × VLAN 30 |
| Production | PROD1 | 24 × VLAN 60 | 20 × VLAN 60 + 4 × VLAN 50 | 24 × VLAN 50 | 24 × VLAN 60 |
| Warehouse | ENT1 | 24 × VLAN 80 | 20 × VLAN 80 + 4 × VLAN 70 | 24 × VLAN 70 | 24 × VLAN 80 |

Rules applied everywhere: native VLAN stays 1 and carries no user traffic; every access port is
`switchport mode access` + `spanning-tree portfast` + `no cdp enable`; unused ports are shut down;
inter-VLAN routing is done by 802.1Q sub-interfaces on the building router (no L3 switch, §4.1);
each building is a tree, the triangle is routed, so no loop exists between buildings.

---

## 6. Configuration files in this repository

Every block below is a template: secrets stay as placeholders. How to render and paste them is in
`configurations/README.md`; the rationale for each protocol is in §3–§5.

| File | Contents |
|---|---|
| `configurations/R-ADM.txt` | full R-ADM CLI (identity, ACL 10, 4 sub-interfaces, triangle, OSPF MD5, NTP/SNMP/Syslog) |
| `configurations/switches.txt` | G04-SW-ADM1…5 blocks |
| `configurations/switches-RD.txt` | G04-SW-RD1…5 |
| `configurations/switches-PROD.txt` | G04-SW-PROD1…5 |
| `configurations/switches-ENT.txt` | G04-SW-ENT1…5 |
| `configurations/R-RD.txt` | full R-RD CLI |
| `configurations/R-PROD.txt` | full R-PROD CLI (PPP/CHAP, DCE) |
| `configurations/R-ENT.txt` | full R-ENT CLI (PPP/CHAP, DTE) |
| `configurations/ISP.txt` | provider simulation |
| `packet-tracer/generated/` | rendered paste-ready copies (git-ignored, contains real secrets) |
| `packet-tracer/plan.json` | the exact device/module/link plan used for the live deploy |
| `packet-tracer/G04_Subject14.pkt` | **the master** |
| `diagrams/physical.{dot,png}` | physical topology |
| `diagrams/logical.{dot,png}` | logical topology |
| `tools/render-configs.sh` | substitutes the five secrets from `.secrets.local` |

Rendering paste-ready copies:

```sh
./tools/render-configs.sh     # writes packet-tracer/generated/*.txt
```

Then paste with `pt_cli` (or by hand) device by device. Never paste the placeholder version — it
contains no key.

Common block on every IOS device:

```
enable secret <ENABLE>
service password-encryption
username admin privilege 15 secret <ADMIN>
banner motd #G04 PharmaNova - Authorised access only#
service timestamps log datetime msec
service timestamps debug datetime msec
ip ssh version 2
access-list 10 permit <own management /28 or /27> 0.0.0.x
access-list 10 permit 172.27.8.96 0.0.0.31
line con 0
 login local
 exec-timeout 5 0
line vty 0 4
 login local
 transport input ssh
 access-class 10 in
 exec-timeout 5 0
```

Every router additionally: `ntp server 172.27.8.97` (primary; `.131` fallback intended but PT 9 kept one server — D6),
`snmp-server community <RO> RO`, `logging 172.27.8.131`.

Transit interfaces (triangle + warehouse serial) additionally carry:

```
ip ospf message-digest-key 1 md5 <KEY>
ip ospf network point-to-point
```

**`ip ospf network point-to-point` is mandatory on /30 transits.** Measured: on the default
broadcast network type the triangle links failed to reach FULL (observed 2WAY/EXSTART) in PT 9;
setting point-to-point brought the campus to 8/8 FULL. A `/30` between two routers is a
point-to-point link and the config now states it explicitly (correction #7: the earlier
2WAY/EXSTART explanation was inaccurate for a 2-router segment; the fix itself was kept).

---

## 7. Servers, hosts and provider time source (GUI configuration)

| Device | Address | Mask | Gateway | DNS | VLAN |
|---|---|---|---|---|---|
| G04-SRV-INFRA | 172.27.8.130 | 255.255.255.240 | 172.27.8.129 | 172.27.8.130 | 90 |
| G04-SRV-GEST | 172.27.8.131 | 255.255.255.240 | 172.27.8.129 | 172.27.8.130 | 90 |
| G04-NTP-EXT | 198.51.100.123 | 255.255.255.248 | 198.51.100.121 | — | provider |
| G04-PC-IT | 172.27.8.110 (static) | 255.255.255.224 | 172.27.8.97 | 172.27.8.130 | 99 |

Cabling: SRV-INFRA on SW-ADM4 Fa0/15, SRV-GEST Fa0/16, PC-IT on SW-ADM5 Fa0/1, NTP-EXT on ISP G0/0.

### 7.1 SRV-INFRA — DHCP (8 pools) + DNS

Services → DHCP → On. Pool name `serverPool` is pre-set in PT — delete it, then add:

| Pool | Default Gateway | DNS | Start IP | Mask | Max Users |
|---|---|---|---|---|---|
| V10 | 172.27.8.1 | 172.27.8.130 | 172.27.8.2 | 255.255.255.192 | 61 |
| V20 | 172.27.8.65 | 172.27.8.130 | 172.27.8.66 | 255.255.255.224 | 29 |
| V99 | 172.27.8.97 | 172.27.8.130 | *(no pool — mgmt static)* | 255.255.255.224 | — |
| V30 | 172.27.9.1 | 172.27.8.130 | 172.27.9.2 | 255.255.255.192 | 61 |
| V40 | 172.27.9.65 | 172.27.8.130 | 172.27.9.66 | 255.255.255.224 | 29 |
| V50 | 172.27.10.65 | 172.27.8.130 | 172.27.10.66 | 255.255.255.224 | 29 |
| V60 | 172.27.10.1 | 172.27.8.130 | 172.27.10.2 | 255.255.255.192 | 61 |
| V70 | 172.27.11.33 | 172.27.8.130 | 172.27.11.34 | 255.255.255.224 | 29 |
| V80 | 172.27.11.1 | 172.27.8.130 | 172.27.11.2 | 255.255.255.224 | 29 |

VLAN 90 has **no pool** — both servers are static. Nine pools is correct; the tenth VLAN is the
server VLAN. No pool exists on any router.

Services → DNS → On, Name `pharmanova.dz`, then add A records:

| Name | Address |
|---|---|
| r-adm | 172.27.8.97 |
| r-rd | 172.27.9.97 |
| r-prod | 172.27.10.97 |
| r-ent | 172.27.11.65 |
| sw-adm1 | 172.27.8.98 |
| sw-adm2 | 172.27.8.99 |
| sw-adm3 | 172.27.8.100 |
| sw-adm4 | 172.27.8.101 |
| sw-adm5 | 172.27.8.102 |
| srv-infra | 172.27.8.130 |
| srv-gest | 172.27.8.131 |

### 7.2 SRV-GEST — Syslog + SNMP manager + fallback NTP

* Services → SYSLOG → On. It is the target of `logging 172.27.8.131` on every device.
* Services → NTP → On, clock aligned with NTP-EXT.
* Desktop → MIB Browser: address `172.27.8.97` (or any device), community = the RO string,
  version **v2c**, then GET:

| Object | OID | Expected |
|---|---|---|
| sysName | 1.3.6.1.2.1.1.5.0 | `G04-R-ADM` (or the polled device) |
| sysUpTime | 1.3.6.1.2.1.1.3.0 | a growing value in hundredths of a second |
| ifOperStatus | 1.3.6.1.2.1.2.2.1.8 | `1` = up for the polled interface |

Port note for Q6/Q9: SNMP GET is **UDP 161 in both directions**; 162 is traps only. No SET is
performed — the community is read-only (D8).

### 7.3 NTP-EXT — provider reference clock

IP `198.51.100.123/29`, gateway `198.51.100.121`. Services → NTP → On, clock set to the lab date.
This is stratum 1; R-ADM is its client; every other device points at R-ADM.

### 7.4 The 9 campus hosts (8 DHCP + 1 static)

One representative host per VLAN 10/20/30/40/50/60/70/80/99 (8 DHCP + PC-IT static):

| Host | Switch port | VLAN | Observed lease |
|---|---|---|---|
| G04-PC-IT | SW-ADM5 Fa0/1 | 99 | 172.27.8.110 (static, mgmt) |
| G04-PC-ADM10 | SW-ADM2 Fa0/1 | 10 | 172.27.8.3 |
| G04-PC-QA20 | SW-ADM3 Fa0/21 | 20 | 172.27.8.67 |
| G04-PC-RD30 | SW-RD2 Fa0/1 | 30 | 172.27.9.2 |
| G04-PC-INSTR40 | SW-RD3 Fa0/21 | 40 | 172.27.9.66 |
| G04-PC-SUP50 | SW-PROD3 Fa0/21 | 50 | 172.27.10.68 |
| G04-PC-SENS60 | SW-PROD2 Fa0/1 | 60 | 172.27.10.2 |
| G04-PC-WH70 | SW-ENT4 Fa0/1 | 70 | 172.27.11.35 |
| G04-PC-SCAN80 | SW-ENT3 Fa0/1 | 80 | 172.27.11.3 |

Observed addresses differ from the "first free" ideal because PT hands them out sequentially and a
few were leased during testing; every one is inside its documented range with the correct mask,
gateway and DNS.

> **Opening the file later:** Packet Tracer does not persist DHCP leases in `.pkt`. The pools and
> the relay configuration is saved; DHCP hosts show `0.0.0.0` until `ipconfig /renew` is run (PC-IT is static)
> once per host. That is also the honest behaviour of a real DHCP client after a power cycle.

### 7.5 What must work from PC-IT

| Command | Expected |
|---|---|
| `ipconfig` | static `172.27.8.110`, mask `255.255.255.224`, gateway `.97`, DNS `.130` |
| `ping 172.27.8.97` | replies (own gateway) |
| `ping 172.27.8.130` / `.131` | replies |
| `nslookup srv-gest.pharmanova.dz` | 172.27.8.131 |
| `ssh -l admin 172.27.8.97` | password prompt, then `G04-R-ADM#` |
| `telnet 172.27.8.97` | refused — VTY accepts SSH only |
| `ping 172.27.9.97` / `172.27.10.97` / `172.27.11.65` | replies through OSPF |
| `ping 198.51.100.123` | **no reply, by design** — the provider does not route `172.27.0.0/16` |

---

## 8. The live build — what was actually done

Environment: Cisco Packet Tracer 9.0.1 on Linux (niri compositor), driven through the MCP bridge
(HTTP + file channel). Canvas confirmed empty before the build.

### 8.1 Devices (37)

| Class | Count | Names |
|---|---|---|
| Routers (2911) | 5 | G04-R-ADM, G04-R-RD, G04-R-PROD, G04-R-ENT, G04-ISP |
| Switches (2960-24TT) | 20 | G04-SW-{ADM,RD,PROD,ENT}1…5 |
| Servers (Server-PT) | 3 | G04-SRV-INFRA, G04-SRV-GEST, G04-NTP-EXT |
| Hosts (PC-PT) | 9 | G04-PC-IT, PC-ADM10, PC-QA20, PC-RD30, PC-INSTR40, PC-SUP50, PC-SENS60, PC-WH70, PC-SCAN80 |

Modules: HWIC-2T installed in slot **0/0** of R-ADM, R-PROD, R-ENT and ISP (the slot is a string,
and PT adds one `Power Distribution Device` object per modular chassis — the canvas reports 40
objects for 37 devices; that is normal).

### 8.2 Links (37)

| Link | Cable | Note |
|---|---|---|
| R-ADM G0/0 — SW-ADM1 G0/1 | straight | trunk |
| R-ADM G0/1 — R-RD G0/1 | cross | 172.27.11.128/30 |
| R-ADM G0/2 — R-PROD G0/2 | cross | 172.27.11.136/30 |
| R-RD G0/2 — R-PROD G0/1 | cross | 172.27.11.132/30 |
| R-PROD S0/0/0 — R-ENT S0/0/0 | serial | DCE on R-PROD |
| R-ADM S0/0/0 — ISP S0/0/0 | serial | DCE on ISP |
| ISP G0/0 — NTP-EXT Fa0 | cross | provider /29 |
| R-RD/R-PROD/R-ENT G0/0 — SW-<site>1 G0/1 | straight | building trunks |
| Each distribution G0/2 → access switch 2 G0/1 | cross | switch-to-switch |
| Each distribution Fa0/22/23/24 → switches 5/3/4 G0/1 | cross | switch-to-switch |
| 11 host links | straight | see §7.4 |

All 37 links were verified by the deploy tool (`Links: 37/37 verified`). Switch-to-switch links
must be **cross**, even though the ports are labelled Gigabit — PT validates the DTE/DCE rule and
warns otherwise.

### 8.3 Order of work (reproducible)

1. `pt_list_devices` / `pt_list_modules` — confirm 2911, 2960-24TT, Server-PT, PC-PT, HWIC-2T.
2. Write `packet-tracer/plan.json` (devices + modules + links only).
3. `pt_validate_plan` → `pt_live_deploy` (installs modules, powers on, places, cables, verifies).
4. Paste every router with `pt_cli` from `packet-tracer/generated/`, then every switch.
5. `crypto key generate rsa` alone on each IOS device, answer `1024`.
6. Server IPs and services, then the 8 DHCP hosts (PC-IT static).
7. `pt_fast_forward`, then OSPF/routing/VLAN/health checks.
8. `pt_save_project` → `packet-tracer/G04_Subject14.pkt`.

---

## 9. Verification — measured in the live file

| Check | Command / tool | Result |
|---|---|---|
| Devices and links | `pt_query_topology` | 40 canvas objects (37 devices + 3 power trays), **37/37 links verified** |
| OSPF adjacencies | `pt_read_ospf` | **8 neighbour(s), all FULL** — ADM 2, RD 2, PROD 3, ENT 1 |
| OSPF routes on R-ADM | `show ip route ospf` | `O 172.27.9.0/26`, `.64/27`, `.96/28`, `O 172.27.10.0/26`, `.64/27`, `.96/28`, `O 172.27.11.0/27`, `.32/27`, `.64/28`, `O 172.27.11.140/30` |
| Default route | `show ip route static` | `S* 0.0.0.0/0 [1/0] via 198.51.100.65` — only on R-ADM, not redistributed |
| ISP table | `pt_read_routes` | only `198.51.100.64/30` and `198.51.100.120/29` connected — no campus route, as designed |
| VLANs | `show vlan brief` on SW-ADM2/5 | VLANs 10/20/90/99 active, ports in the right VLAN, spare ports shut down |
| Trunks | `show interfaces trunk` / `show interfaces status` | G0/1 + the four distribution trunks, hosts connected at 100 Mb full |
| Health | `pt_health_check` | no down link, no duplicate IP; the only warning is the four router `G0/0` parents "without IP", which is the 802.1Q design |
| DHCP | `ipconfig /renew` on 8 DHCP hosts (PC-IT static) | 8 leases, correct mask/gateway/DNS per pool |
| DNS | `pt_server_dns` → `stored` | 11 A records stored in the zone |
| Syslog | `SyslogServer.getAllEntries()` | entries from SW-ADM3, SW-RD2, SW-RD3, SW-PROD3 and R-ADM with `12.13.2026 08:39:15.095 PM` style stamps — millisecond, same date |
| SSH | `show ip ssh` | `SSH Enabled - version 2.0` after RSA 1024 on all 25 IOS devices |
| Save | `pt_save_project` | 206 319 bytes, reopened once to confirm the configuration survives |

### 9.1 Packet Tracer facts measured during the build (worth quoting in the report)

1. `crypto key generate rsa modulus 1024` is **rejected**; run the command alone and answer `1024`.
2. A router needs `ip domain-name` before RSA keys can be generated (`% Please define a domain-name first`).
3. `logging trap informational` is **rejected** by PT 9 — the default level already is informational.
4. `logging source-interface` is **rejected** by PT 9; R-ADM's log source is therefore its VLAN-90
   address (`.129`) instead of the management address (`.97`). Real IOS supports the command.
5. `no ip domain-lookup` also stops `crypto key` name resolution problems; keep it.
6. On the broadcast OSPF network type, the triangle produced 2WAY/EXSTART instead of FULL; `ip ospf
   network point-to-point` on all transit and serial interfaces fixed it → 8/8 FULL.
7. Server-PT DHCP never leases the server's own address but will lease a gateway if the range covers
   it — the pools therefore start one address **after** the gateway.
8. PT does not persist DHCP leases in the `.pkt` (see §7.4).
9. The Server-PT NTP service has no upstream-client field, so no stratum can be claimed (D6).
10. `pt_cli` cannot capture screenshots on Linux (the GUI-presenting API is Windows-only) — proofs
    must be captured by hand in the PT window.

---

## 10. The Administration report page (content to paste into the group report)

Owner: **Mohamed Abd Elhak** · building: Administration, Rouiba campus · 92 managed addresses
campus-wide, 77 inside the Administration block (D12).

### 10.1 The building

Administration is the campus services building: management, quality assurance, IT and the server
room, plus the edge to the provider. It holds three user/service VLANs and the campus management
VLAN — 44 addresses for management and administration, 18 for quality assurance, 10 for the
servers. The two real servers live here: SRV-INFRA (DNS and the only DHCP server, `172.27.8.130`)
and SRV-GEST (Syslog, SNMP manager, backup time, `172.27.8.131`). Five 2960-24TT switches carry 73
access ports so the building's wired devices fit with growth; five per building, twenty campus-wide.

Because both servers sit in one VLAN, every other VLAN on the campus routes to VLAN 90 for a lease
and a name. That single sentence explains why this building is the campus single point of failure
and why its own link to the provider matters: R-ADM is the only device that talks to the reference
clock.

### 10.2 Decisions

**VLSM, computed, not copied.** The sizing rule gives 54 addresses for VLAN 10, 23 for VLAN 20, 25
for VLAN 99 and 13 for VLAN 90. The longest prefix that fits each is `/26`, `/27`, `/27`, `/28`.
VLAN 90 ends with exactly one spare address — that single line is the argument against FLSM.

**One management VLAN, honestly implemented.** VLAN 99 is `172.27.8.96/27`, gateway `.97` on R-ADM,
carrying the five Administration switch SVIs (`.98`–`.102`) and PC-IT. The other three buildings
each need a local management instance (`172.27.9.96/28`, `172.27.10.96/28`, `172.27.11.64/28`)
because the campus links are routed, not switched: a switch behind R-RD cannot ARP for a gateway in
`172.27.8.96/27` across a routed link. The alternative — giving every router an address in the same
`/27` — makes R-ADM hold a connected route for addresses behind another router and blackholes
management traffic. The intent of the brief is preserved; the cost is three extra gateways and
three ACL lines, documented rather than hidden.

**The provider route stays out of OSPF.** R-ADM alone owns `ip route 0.0.0.0/0 198.51.100.65` and
does not redistribute it. Advertising the default would make R-ADM the transit for traffic it was
never sized for, and would make a provider failure look like a campus routing failure.

**Centralised DHCP with relay.** No pool exists on any router. Every LAN sub-interface has
`ip helper-address 172.27.8.130`; the switch SVIs are static because a switch cannot be a DHCP
client for its management address and the server may be down.

**Time hierarchy.** NTP-EXT is stratum 1; R-ADM is stratum 2 and is the campus reference; every
other device is stratum 3 with `172.27.8.97` primary and `172.27.8.131` second. SRV-GEST is the
fallback source; Packet Tracer's server NTP has no upstream-client field, so no stratum is claimed
for it and the real-IOS equivalent is documented.

### 10.3 What fails here

DHCP, DNS, NTP and monitoring are central. If this building stops:

* **new** leases fail campus-wide within the lease renewal window — existing leases keep working
  until they expire, which is why the failure looks gradual;
* name resolution for `pharmanova.dz` fails everywhere;
* the campus loses its time reference: devices keep their last offset, then drift and log "Clock is
  unsynchronized", so the audit timeline breaks;
* SNMP polling and Syslog stop, so the next failure is invisible.

The warehouse is worse off than the campus: it has no second path at all, so its link failure can
only be detected — by `ifOperStatus` polling and by Syslog lines with millisecond stamps — never
routed around.

### 10.4 Q1 — Why a separate management VLAN?

So the control plane never shares a broadcast domain with users. Three consequences: SSH and SNMP
are filtered by one access list per management subnet (`access-list 10`), so no user PC reaches a
device login; a broadcast storm or spanning-tree event in a user VLAN cannot delay polling; and a
user VLAN that outgrows its prefix is renumbered without touching a single device address. If the
switches were managed from a user VLAN, any compromised workstation would sit on the same segment
as the logins, could scan the estate and brute-force it, management traffic would queue behind user
traffic, and an ACL could not distinguish an administrator from a user.
**Evidence:** `show vlan brief`, SSH from PC-IT, Telnet refused, `access-class 10` in the config.

### 10.5 Q4 — NTP stratum

Stratum is the distance from the reference clock; each level adds one. In this prototype NTP-EXT is
1, R-ADM is 2 (its client), and every other device is 3 (clients of R-ADM). All devices talking to
one internal reference means one offset, so Syslog lines from different devices can be ordered; it
also means only one device depends on the external link, so a provider failure is visible and
contained, and only one address has to be audited. SRV-GEST is listed second on every device as a
fallback source; Packet Tracer's server NTP service has no upstream-client field, so no stratum is
claimed for it — on real IOS the same box would poll `198.51.100.123` and be a genuine stratum-2
fallback.

### 10.6 Q10 — Administration policy

Local `admin` account with `privilege 15 secret`, `enable secret`, `service password-encryption`
for the remaining clear-text lines, SSH v2 with an RSA key, `transport input ssh` on every VTY,
`access-class 10 in` limiting management sources to the management subnets, MOTD banner, five
minute `exec-timeout`, and `copy running-config startup-config` as the last action on every device.
For an auditor: `show running-config` shows only hashes, `show ip ssh` shows version 2, and a Telnet
attempt is refused. The limits are stated, not hidden: `service password-encryption` is type-7
obfuscation and reversible, and SNMP v2c sends the community in clear text — the real protection is
`secret` and read-only SNMP, not the obfuscation. RSA is 1024 bits because Packet Tracer refuses
larger keys on these platforms; the graded property is SSH v2.

### 10.7 Q11 — Automation

An inventory with one line per device and group variables for the shared facts (domain, NTP server,
SNMP community reference, management gateway). Idempotence means the playbook converges the device
to the declared state and changes only what drifted, so a second run reports `changed=0`.
Configuration backup dumps `show running-config` per host into a repository, and `diff` against the
previous night is the drift report — the "documentable from the network itself" requirement applied
to configuration instead of topology.

```ini
[routers]
G04-R-ADM   ansible_host=172.27.8.97
G04-R-RD    ansible_host=172.27.9.97
G04-R-PROD  ansible_host=172.27.10.97
G04-R-ENT   ansible_host=172.27.11.65

[switches]
G04-SW-ADM1 ansible_host=172.27.8.98
G04-SW-ADM2 ansible_host=172.27.8.99
G04-SW-ADM3 ansible_host=172.27.8.100
G04-SW-ADM4 ansible_host=172.27.8.101
G04-SW-ADM5 ansible_host=172.27.8.102

[all:vars]
ansible_network_os=ios
ansible_connection=network_cli
ansible_user=admin
```

The inventory addresses are the management addresses of §2.3 — the same list the monitoring poller
uses, which is the point: one address per device, never a lease.

### 10.8 My rows in the V/P tables

| Id | Procedure | Expected | Obtained | Evidence |
|---|---|---|---|---|
| V1 | `show cdp neighbors detail` on all five routers | R-ADM: R-RD, R-PROD, SW-ADM1; ISP: nothing | *to capture* | CDP is per-interface by design (D7) |
| V2 | `show ntp status`, `show clock` on routers and switches | synchronized; R-ADM 2, others 3 | **partial** — PT serves stratum 1 and the peer is selected (reach 377) but the client does not converge; see §11.3 | screenshot to take |
| V3 | MIB Browser GET from SRV-GEST on router + switch | sysName, sysUpTime, ifOperStatus answer | SNMP RO applied on all 25 devices | screenshot to take |
| V4 | `show ip ospf neighbor`, `show ip ospf interface` | 8 FULL, MD5 active | **8/8 FULL verified** | `pt_read_ospf` output; screenshot to take |
| V5 | DHCP lease on a host per building | lease in the right subnet, DNS .130 | **8/8 DHCP hosts leased (PC-IT static .110, V99 has no pool)** | `ipconfig` output; screenshot to take |
| V6 | SSH from VLAN 99, Telnet attempt, `show running-config` | SSH works, Telnet refused, no clear text | SSH v2 enabled on all devices | screenshot to take |
| P2 | shut the warehouse serial link | ifOperStatus down + three Syslog lines in order | syslog path proven with three sources | run live for the video |
| P3 | remove `ip default-gateway` on a production switch | NTP and monitoring lost, device still answers inside its subnet | not run | run live for the video |

`Obtained` stays empty until the command has actually been run in front of the camera — an invented
row is the fastest way to lose the criterion, and the teacher may re-run any of them live.

### 10.9 R&D (Sifi Ahmed Chafie) — content from master config (owner to validate)

**Building.** R&D (`172.27.9.0/24`), router `G04-R-RD` (2911), 5 switches `G04-SW-RD1..RD5` (2960-24TT).
VLAN 30 RD-LABS `172.27.9.0/26` gw `.1` (35 devices), VLAN 40 RD-INSTR `172.27.9.64/27` gw `.65` (22 devices), local mgmt `172.27.9.96/28` gw `.97` (D1), switch SVIs `.98-.102`.

**Links.** G0/1 `172.27.11.130/30` <-> R-ADM `.129`; G0/2 `172.27.11.133/30` <-> R-PROD `.134`. OSPF area 0, router-id `2.2.2.2`, MD5 key id 1, `point-to-point` on transits, LANs passive.

**Config/evidence (measured 14 Dec 2026).** NTP set to `172.27.8.97` (D6; PT keeps one server). Switches SW-RD1..RD5 saved (`write memory` OK). SNMP RO configured; ACL-bound SNMP form rejected by PT 9 (see §11.0). CDP off on host/access ports, on infrastructure links.

**P1 (owner).** Change OSPF key on R-RD link to break adjacency, observe neighbour loss/reroute around triangle, restore key — capture `show ip ospf neighbor` before/during/after.

**Questions to lead (per part cards/corrections):** Q2, Q7 (and be ready for all Q1–Q12).

### 10.10 Production (Lamari Abd Rezak) — content from master config / part card

**Building.** Production (`172.27.10.0/24`), router `G04-R-PROD` (2911, HWIC-2T), switches `G04-SW-PROD1..PROD5`.
VLAN 60 CLEANROOM `172.27.10.0/26` gw `.1` (30), VLAN 50 PROD-SUP `172.27.10.64/27` gw `.65` (15), local mgmt `172.27.10.96/28` gw `.97` (D1), SVIs `.98-.102`.

**Links.** G0/1 `172.27.11.134/30` <-> R-RD `.133`; G0/2 `172.27.11.137/30` <-> R-ADM `.138`; S0/0/0 `172.27.11.141/30` <-> R-ENT `.142` (DCE, PPP/CHAP, clock 64000). OSPF rid `3.3.3.3`, area 0 MD5, point-to-point.

**Proofs to capture.** V4 three FULL adjacencies; serial up/up + CHAP; V5 lease in PROD VLAN; P2 warehouse link cut (serial down, adjacency lost, route withdrawn, Syslog order). P3 remove `ip default-gateway 172.27.10.97` on a PROD switch.

**Questions to lead:** Q5, Q8, Q12 (per errata/corrections mapping).

### 10.11 Warehouse (Kelanemer Marouane) — content from master config / part card

**Building.** Réghaïa warehouse (`172.27.11.0/24`), router `G04-R-ENT` (2911, HWIC-2T), switches `G04-SW-ENT1..ENT5`.
VLAN 80 WH-SCANNERS `172.27.11.0/27` gw `.1` (20), VLAN 70 WH-OFFICE `172.27.11.32/27` gw `.33` (12), local mgmt `172.27.11.64/28` gw `.65` (D1), SVIs `.66-.70`.

**Link.** S0/0/0 `172.27.11.142/30` <-> R-PROD `.141` (DTE, PPP/CHAP). Single path, no backup. OSPF rid `4.4.4.4`, area 0 MD5, point-to-point; passive on LANs.

**Proofs to capture.** V3 SNMP GET (sysName/sysUpTime/ifOperStatus) from SRV-GEST to R-ENT/warehouse switch; V5 lease via relay; P2 link cut shows ifOperStatus down + Syslog; P3 gateway removal on PROD switch (per brief) / local diagnosis.

**Questions to lead:** Q3, Q6, Q9 (per errata/corrections mapping).

### 10.12 Assembly of the group report PDF

Target file: `G04_Subject14_Report.pdf`. Cover page: Group 04 · class group 3 · four full names.
Every heading below needs content — the brief says a heading with nothing under it earns nothing.

| # | Section | Content required (§7.2, §5) | Source | Owner |
|---|---|---|---|---|
| 0 | Cover + task distribution | group, names, per-member hours and scope | this document | leader |
| 1 | Client presentation | PharmaNova, 300 employees, 4 sites, 4 IT staff, regulatory angle | brief §1 | leader |
| 2 | Context and problem | the four audit findings → documentable / traceable / secured / monitorable | brief §2 | leader |
| 3 | Requirements study | 226 devices, 10 segments, flows of §3.5, availability §3.6, security §3.7 | brief §3, §2 here | all |
| 4 | Architecture | devices, roles, links, **one rejected alternative with reason** | §3 here (D11) | ADM |
| 5 | Physical topology | devices, interfaces, modules, cable types | `diagrams/physical.png`, §8 here | ADM |
| 6 | Logical topology | VLANs, subnets, gateways, OSPF domain, edge route | `diagrams/logical.png` | ADM |
| 7 | IPv4 addressing plan | network, prefix, mask, first/last, broadcast, gateway, required, available | §2.1 here | ADM |
| 8 | Subnet calculation | growth 20 %, prefix choice, VLSM order, non-overlap proof | §2.1, §2.4 here | ADM |
| 9 | Interface table | every L3 interface of every router + peer | §4 here | ADM |
| 10 | Routing tables | planned **and** captured `show ip route`, two routers commented line by line | §9 here | ADM + RD |
| 11 | Configuration extracts | commented, secrets masked, one per protocol | `configurations/` | each owner |
| 12 | V1–V6 results | procedure, expected, obtained, screenshot, gap explained | §10.8, §11.1 | all |
| 13 | P1–P3 results | symptoms, approach, commands, cause, fix | failure runs | all |
| 14 | Q1–Q12 | from the prototype, none omitted | §10.4–§10.7 + owners | all |
| 15 | Conclusion | what the network proves against the audit findings | last | leader |

**Per-owner pages.** Mohamed (ADM): this §10, complete — answers **Q1, Q4, Q10, Q11**. R&D: VLAN
30/40, instruments, OSPF neighbour loss (P1) — answers Q2, Q7. Production: clean room, serial
PPP/CHAP, warehouse dependency — answers **Q5, Q8, Q12**. Warehouse: VLAN 70/80, stub link detection,
gateway failure (P3) — answers **Q3, Q6, Q9**. All twelve questions are answered by the group;
everyone must be able to answer any of them.

**Assembly rules.** One numbering only: the addresses in §2. If a capture shows a different
address, the capture is wrong, not the plan. Screenshots keep their file names, one caption each.
The OSPF key is masked in every extract and absent from every image and from the video. `Obtained`
cells are filled from real runs, never from the expected column. Export once the PDF opens on
another machine; check page count and image resolution.

---

## 11. Open items, honestly listed

### 11.0 Corrections applied from root notes (14 Dec 2026, measured)

Applied against the live `packet-tracer/G04_Subject14.pkt` (PT MCP) and saved to the repo path:

- **#1 switches not saved:** `write memory` / `copy running-config startup-config` performed on all 20 switches (ADM/RD/PROD/ENT, 5 each) — `[OK]` on each.
- **#4 R-RD NTP:** R-RD had only `ntp server 172.27.8.131`; corrected to `ntp server 172.27.8.97` (primary, D6). Verified then saved.
- **D6/PT limit (NTP):** PT 9 kept only one NTP server per device (adding a second replaced the first, measured on R-RD). All routers/switches (except R-ADM which uses `198.51.100.123`) set to `172.27.8.97`; design fallback `.131` documented, not configured.
- **#5 SNMP ACL (attempted):** `access-list 20 permit host 172.27.8.131` accepted, but `snmp-server community <RO> RO 20` was rejected by PT 9 IOS (`% Invalid input detected`) on router and 2960. ACL removed; RO community kept (read-only). Limitation documented (D8).
- **#6 V99 mgmt DHCP:** removed DHCP pool `V99` from SRV-INFRA; set `G04-PC-IT` static `172.27.8.110/27 gw 172.27.8.97 dns 172.27.8.130`. Confirmed by `ipconfig /all`.
- **#2 report mapping:** owner question mapping corrected in this doc (PROD Q5/Q8/Q12, ENT Q3/Q6/Q9).
- **#3 exposure:** `.pkt` contains OSPF MD5 key + SNMP community in clear (measured) — repo must be treated as sensitive until private/rotated; never in report/screenshots/video.
- **#7 OSPF p2p wording:** kept the p2p fix; corrected the inaccurate 2WAY/EXSTART explanation.
- **#8 PT version:** confirm PT 8.x acceptance with teacher (file saved with PT 9.0.1).

**End-state of the PT deliverable (`packet-tracer/G04_Subject14.pkt`):** full Subject 14 network present (5 routers/20 switches/3 servers/9 hosts, 37 links), OSPF 8/8 FULL verified earlier, 8 DHCP pools (V99 removed) + 11 DNS records, Syslog/NTP/SNMP-RO/SSH configured, all 25 IOS devices saved, PC-IT static `172.27.8.110`. Remaining (human/teacher, cannot be fabricated): V1–V6/P1–P3 screenshots, report PDF, video, repo privacy + secret rotation (corr. #3), PT 8.x acceptance (corr. #8).

### 11.1 Screenshots (the only deliverable that cannot be produced headless)

`pt_cli(capture=true)` cannot present a device window on Linux, so the four PNGs must be taken by
hand in the PT window. Exact commands and expected output:

* **`G04_ADM_V2_01.png`** — R-ADM: `show ntp associations` (peer `198.51.100.123`, st 1, reach 377)
  then `show clock`; a switch: `show ntp associations` (peer `172.27.8.97`).
* **`G04_ADM_V3_01.png`** — SRV-GEST → MIB Browser, address `172.27.8.97`, v2c, GET
  `1.3.6.1.2.1.1.5.0`, `1.3.6.1.2.1.1.3.0`, `1.3.6.1.2.1.2.2.1.8`; repeat against `172.27.8.98`.
* **`G04_ADM_V4_01.png`** — R-ADM: `show ip ospf neighbor` (2 FULL) and
  `show ip ospf interface GigabitEthernet0/1` ("Message digest authentication enabled").
* **`G04_ADM_V6_01.png`** — PC-IT: `telnet 172.27.8.97` refused, then `ssh -l admin 172.27.8.97`
  to `G04-R-ADM#`; second frame `show ip ssh` + `show running-config | include username|secret`.
* Every capture must show **prompt + command + output** in one picture, and the OSPF key must never
  be visible (a full `show running-config` would print it — use the `| include` filter).

### 11.2 The other buildings

R-RD, R-PROD, R-ENT and their 15 switches are configured in the master exactly as `interface-table`
§3–§5 and `switches-*.txt` describe, so there is **nothing to merge**. If a teammate delivers a
different sheet, the master wins and the sheet is re-typed — the report is built on one numbering.

### 11.3 NTP in Packet Tracer — the one measured gap

Measured live: R-ADM's association with `198.51.100.123` reaches **st 1, reach 377, peer selected**,
i.e. the provider clock is working and reachable, but `show ntp status` stays *"Clock is
unsynchronized, stratum 16"* and the reported offset never clears. PT 9 does not simulate a
complete NTP client state machine. Consequences:

* the report must say **"association established, synchronisation not simulated by PT 9"** rather
  than claiming stratum 2/3 in a screenshot;
* on real IOS the identical configuration (`ntp server 198.51.100.123` on R-ADM, `ntp server
  172.27.8.97` + `.131` everywhere else) yields stratum 2 and 3 — that is the design that is graded;
* the Syslog timeline still works because the server stamps entries with its own clock, which is
  why the Q5 evidence is valid regardless of client sync.

### 11.4 Remaining deliverables

| Item | Owner | State |
|---|---|---|
| Screenshots V2/V3/V4/V6 | Mohamed | manual, §11.1 |
| V1 CDP capture, V5 lease capture | Mohamed | run live |
| P2 (cut the warehouse serial link) | Warehouse member | run live, capture on SRV-GEST |
| P3 (remove a switch `ip default-gateway`) | Production member | run live |
| Report PDF assembly, Q1–Q12 from all four members | group leader | pending |
| Video 5–10 min, H.264/AAC, ≥ 1280×720, every member speaks | all four | pending |
| Submission through the Google Form | group leader | deadline **17 Dec 2026** |

---

## 12. Submission checklist

### 12.1 `G04_Subject14.pkt`

- [x] opens in Packet Tracer 9.0.1 (saved and reopened once)
- [x] every device named `G04-…`, banner carries G04 and PharmaNova
- [x] `show ip ospf neighbor` → 8 FULL entries (ADM 2, RD 2, PROD 3, ENT 1)
- [x] message-digest enabled on every triangle interface and the serial
- [x] warehouse serial link up, PPP, CHAP
- [x] 8 DHCP hosts obtain leases through the relay; PC-IT static (mgmt)
- [x] Syslog lines arriving at SRV-GEST with millisecond stamps
- [x] SSH v2 enabled on all 25 IOS devices, Telnet refused
- [x] CDP on across infrastructure links, off on host ports and the provider interface
- [ ] `show ntp status` synchronized everywhere — **PT limitation, §11.3**
- [x] `copy running-config startup-config` on every device (routers already saved; all 20 switches saved 14 Dec 2026 after correction #1) (`write memory` after each batch)
- [ ] screenshots V2/V3/V4/V6 — manual
- [ ] copy to `packet-tracer/backups/G04_Subject14_<date>.pkt` before the merge day

### 12.2 `G04_Subject14_Report.pdf`

- [ ] cover page: group 04, class group 3, members' full names
- [ ] task distribution table — four members, hours, what each owns
- [ ] client presentation, requirements study, constraint analysis
- [ ] architecture with at least one rejected alternative and the reason
- [ ] physical diagram and logical diagram, separate, readable
- [ ] IPv4 plan: network, prefix, dotted mask, first/last usable, broadcast, gateway, required,
      available, per subnet
- [ ] subnet calculation: growth, prefix choice, VLSM order, non-overlap check
- [ ] gateway and interface table for all five routers
- [ ] routing tables: planned and captured `show ip route`, at least two routers commented
- [ ] configuration extracts, commented, secrets masked
- [ ] all V1–V6 and P1–P3 rows: procedure, expected, obtained, screenshot, gap explained
- [ ] Q1–Q12 answered from the prototype
- [ ] conclusion
- [ ] the OSPF key appears nowhere (search the PDF text)
- [ ] the PDF opens on a machine that is not the author's

### 12.3 `G04_Subject14_Video.mp4`

- [ ] 5:00–10:00, MP4 H.264 + AAC, ≥ 1280×720
- [ ] every member appears, introduces himself by first and last name, explains one part
- [ ] live configuration in Packet Tracer, at least one failure triggered live
- [ ] no reading of the report
- [ ] OSPF key never on screen

### 12.4 Hygiene

- [ ] `git status` clean, nothing secret staged
- [ ] `.secrets.local` in no commit (`git log --all -- .secrets.local` empty)
- [ ] `packet-tracer/generated/` not committed
- [ ] the three files named exactly as above

---

## 13. My 2 minutes in the group video

Total video 5–10 min. My slot is 2:00, inserted after the addressing part, before the failure
demonstration. The rule that is graded: **do not read the report** — the screen shows Packet Tracer,
the numbers are said from memory.

| Time | On screen | Say |
|---|---|---|
| 0:00–0:05 | Admin building highlighted | "I am Mohamed Abd Elhak, I handle Administration — the building with the services." |
| 0:05–0:15 | `show vlan brief` | "Four VLANs: 44 devices for management and administration, 18 for quality assurance, 10 servers, and the management VLAN." |
| 0:15–0:35 | addressing table rows VLAN 10/20/90/99 | "Sizing rule: devices times 1.2, plus the gateway. VLAN 10 needs 54 addresses, so a /26. VLAN 90 needs 13, so a /28 — one spare, and that is why VLSM beats one mask everywhere." |
| 0:35–0:55 | diagram with the four management subnets | "VLAN 99 is one /27 in Administration, gateway .97 on R-ADM. The other buildings get a local management subnet, because these links are routed — a switch behind R-RD cannot reach a gateway in 172.27.8.96 across a routed serial link. Same intent, honest implementation." |
| 0:55–1:10 | R-ADM `show ip route` | "R-ADM alone has the default route to the provider, and it is not redistributed into OSPF. The edge is not a campus route." |
| 1:10–1:22 | R-ADM `show ntp associations` | "R-ADM points at the provider clock and the association is up — Packet Tracer does not finish the sync, but the hierarchy is one reference for the campus." |
| 1:22–1:33 | a switch `show ntp associations` | "Every other device points at R-ADM, then SRV-GEST as fallback. One reference, one offset, so the logs line up." |
| 1:33–1:45 | MIB Browser GET sysName | "SNMP read-only from SRV-GEST: GET is UDP 161, no read-write community anywhere." |
| 1:45–1:55 | R-ADM `show ip ospf neighbor` | "Two FULL adjacencies here, eight across the campus, MD5 key id 1 — no key, no adjacency." |
| 1:55–2:00 | warehouse link zoom | "If this building stops, DHCP, DNS, time and monitoring stop campus-wide — and the warehouse has no second path, so its failure can only be seen, not routed around." |

Common ways this slot loses marks: reading the table; saying "four adjacencies" (there are 8 FULL
entries, R-PROD has three); claiming SNMP uses 162 (161 for GET, 162 traps only); showing a config
with the key visible; quoting a screenshot that was not re-run.

---

## 14. File map of this repository

Every detailed document that used to sit in the tree was merged into `done.md` and deleted. What
remains is **one engineering record (`done.md`), one orientation file (`explain.md`), a short
`README.md` per folder, the configuration sources, the diagrams, the plan and the master `.pkt`.**

| Path | Contents |
|---|---|
| `done.md` | this file — design, addressing, configurations, live build, report, video, checklist |
| `explain.md` | whole-project explanation, architecture, working-directory map |
| `configurations/README.md` | folder purpose, placeholders, render → paste workflow |
| `diagrams/README.md` | what each drawing shows, regenerate commands |
| `packet-tracer/README.md` | how to open the master, what is not persisted, plan and backups |
| `screenshots/README.md` | naming and capture rules for V1–V6 and P1–P3 |
| `tools/README.md` | what the scripts read and write |
| `packet-tracer/backups/README.md` | dated-copy convention and restore procedure |
| `Subject14_Brief.pdf` | the brief, untouched |
| `configurations/*.txt` | paste-ready CLI per device (placeholders, no secrets) |
| `diagrams/physical.{dot,png}` | physical topology (source + PNG) |
| `diagrams/logical.{dot,png}` | logical topology (source + PNG) |
| `packet-tracer/plan.json` | device/module/link plan used for the live deploy |
| `packet-tracer/G04_Subject14.pkt` | **the master file** (37 devices, 37 links) |
| `packet-tracer/generated/` | rendered configs with real secrets (git-ignored) |
| `packet-tracer/backups/` | dated copies of the master |
| `screenshots/` | the proofs (manual capture, §11.1) — still empty |
| `G04_Subject14_Administration_Mohamed-Abdelhak.pdf` | the earlier printed part guide (untracked) |
| `tools/render-configs.sh` | secret substitution |

### 14.1 Secrets

The five lab secrets (`<ENABLE>`, `<ADMIN>`, `<RO>`, `<KEY>`, `<CHAP>`) live in `.secrets.local`,
git-ignored and mode 600: never in the report, never in the video, never in a screenshot. The
committed `configurations/*.txt` keep the placeholders on purpose; `tools/render-configs.sh` writes
the real values only into `packet-tracer/generated/`, which is also git-ignored. The OSPF key is
typed identically on all four routers and appears in no artifact.
