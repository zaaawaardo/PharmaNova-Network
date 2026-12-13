# Design decisions — G04 · PharmaNova

Every line of configuration later in this repository is a consequence of a decision recorded
here. The brief asks for exactly this: *no unexplained configuration earns credit* (§5). Each
entry gives the decision, the reason, what it fixes, and the alternative that was rejected.
Entries marked **⚠ DEVIATION** depart from a literal sentence of the brief; they are listed
again in `report/administration-page.md` so the group can defend or reverse them.

---

## D1 ⚠ DEVIATION — where the management addresses actually live

**Decision.** VLAN 99 keeps the subnet the brief gives it: `172.27.8.96/27`, gateway `.97` on
R-ADM, and it carries the management SVIs of the five Administration switches (`.98`–`.102`)
plus PC-IT. Each of the other three buildings gets **one local management sub-interface** on its
router, carved from that building's `/24`:

| Building | Management subnet | Gateway | Switch SVIs |
|---|---|---|---|
| Administration | 172.27.8.96/27 | .97 (R-ADM) | .98 – .102 |
| R&D | 172.27.9.96/28 | .97 (R-RD) | .98 – .102 |
| Production | 172.27.10.96/28 | .97 (R-PROD) | .98 – .102 |
| Warehouse | 172.27.11.64/28 | .65 (R-ENT) | .66 – .70 |

**Why.** §4.1 asks for one VLAN 99 whose gateway is on R-ADM and says every switch in every
building is addressed from it. That is impossible with the topology the same brief imposes:
§3.3 states that no campus link is a switched LAN — the triangle is three routed point-to-point
links. A switch in R&D addressed `172.27.8.99/27` with gateway `.97` cannot ARP for `.97`,
because `.97` is not on its segment and router links do not carry VLAN 99. Two workarounds were
tested on paper and rejected:

* give every router an address inside `172.27.8.96/27`. R-ADM would then hold a connected route
  for the whole `/27` and try to ARP for addresses that sit behind another router — traffic
  blackholes. A dozen static `/32` host routes on every router "fixes" it and is unreviewable.
* bridge the triangle into one Layer-2 domain. Directly contradicts §3.3.

**What it preserves.** The intent of §4.1 — the control plane in its own subnet, one ACL point
per building, no management address sharing a user VLAN, fixed addresses for SNMP/NTP/Syslog.
The ACL line simply becomes one per management subnet instead of one campus-wide.

**Cost.** Four gateways and four ACL lines instead of one. Management polling from SRV-GEST
crosses the triangle, as §4.1 already accepts. `172.27.8.96/27` is still sized on the brief's
*20-switch* count (§3.2, Q2) so the documented arithmetic is unchanged: 20 → 25 → `/27`.

**How to reverse it** if the group insists on the literal reading: delete the three `/28`
management sub-interfaces, put the 15 remote switch SVIs in `172.27.8.96/27`, and accept that
V3 will only poll the five Administration switches. The rest of this repository does not change.

---

## D2 — twenty switches, five per building

**Decision.** Five 2960-24TT per building, 20 campus-wide, matching the 20 management addresses
of §3.2 and the "one address per switch" line of the part card.

The Administration building needs 73 switch ports for 44 + 18 + 10 + 1 devices, so one 24-port
switch cannot hold the building — five give 96 access ports and leave growth. Topology:

```
G04-SW-ADM1  distribution: trunk to R-ADM G0/0, trunks to ADM2..ADM5
G04-SW-ADM2  24 ports VLAN 10
G04-SW-ADM3  20 ports VLAN 10 + 4 ports VLAN 20
G04-SW-ADM4  14 ports VLAN 20 + 10 ports VLAN 90
G04-SW-ADM5  VLAN 99 access for PC-IT + growth
```

Alternative rejected: one switch per building. Cheaper in PT, but then the report would claim 20
management addresses with 4 devices installed — an invented figure, and the brief says explicitly
that invented data loses the mark.

---

## D3 — the VLAN 99 DHCP pool moves to `.111`

The earlier guide started the pool at `.101`. With five switch SVIs on `.98`–`.102` that range
collides. Pool is now `.111`–`.126`, 16 leases, first lease to PC-IT. Consequence: nothing else
in VLAN 99 may be dynamic, which is correct — infrastructure addresses are static by rule (Q2).

---

## D4 — `line vty 0 4`, not `0 15`

The 2911 exposes 16 VTY lines but the 2960 exposes five by default, and `line vty 0 15` is
rejected on some Packet Tracer switch builds. `0 4` is valid on both, so the same block pastes
everywhere. If a device accepts `0 15`, extending it changes nothing functionally.

---

## D5 — `logging trap informational`

The draft used `debugging`, which floods SRV-GEST during P2/P3 and buries the exact three lines
Q5 needs. `informational` keeps link-state and adjacency messages and makes the timeline
readable. The severity is stated in the report so the choice is visible.

---

## D6 — the NTP hierarchy

| Device | Time source | Stratum |
|---|---|---|
| NTP-EXT (provider) | manual reference | 1 |
| R-ADM | 198.51.100.123 | 2 |
| every other router/switch | 172.27.8.97 primary, 172.27.8.131 second | 3 |
| SRV-GEST (fallback) | NTP service on, clock aligned with NTP-EXT | not asserted |

R-ADM is the single campus reference, as §3.5 and §4.1 require: one reference, one offset, one
device depending on the provider link, one address to audit. Every other device lists
`172.27.8.131` second, so a dead R-ADM still leaves a time source on the wire.

SRV-GEST is a **fallback source, not a certified stratum-2 server**, and the report says so. In
Packet Tracer the Server-PT NTP service exposes only on/off plus a clock setting: there is no
upstream-client field, so no stratum can be claimed for it without inventing one. On real IOS the
same box would run `ntp server 198.51.100.123` and be genuinely stratum 2 — that is the documented
alternative and the honest reading of the brief's "backup NTP" (§3.4).

---

## D7 — CDP policy matrix

| Interface class | CDP | Why |
|---|---|---|
| Router-to-router campus links (G0/1, G0/2) | **on** | V1 rebuilds the topology from these |
| Router/switch trunks inside a building | **on** | infrastructure documentation |
| Switch access ports to hosts/servers | **off** | a host learns nothing and leaks nothing |
| R-ADM `S0/0/0` towards the provider | **off** | model, IOS version and topology must not leak outward |
| Provider router `G0/0` towards NTP-EXT | **off** | same reason, the only host behind it is a time source |

The policy is per interface, never `no cdp run` — §3.7 and Q3 demand the interface-level
justification. LLDP is the vendor-neutral alternative, noted in Q3.

---

## D8 — SNMP is read-only, read-write is absent

`snmp-server community <RO> RO` on every router and switch. No `RW` string: monitoring is the
only requirement (§3.4/§3.5) and an RW community in clear text is a back door on a regulated
network. "Absent" is the defensible answer the brief explicitly allows; a justified SET is not
attempted. The community stays readable in `show running-config` — the report says so instead of
claiming v2c is secure (Q6/Q10).

---

## D9 — RSA 1024 in Packet Tracer

`crypto key generate rsa` with 1024 bits. PT 8.x refuses 2048 on several platforms; SSH v2 is
what is graded, not the modulus. Stated as a lab limitation in Q10.

---

## D10 — secrets never enter git

Committed configuration keeps `<ENABLE>`, `<ADMIN>`, `<RO>`, `<KEY>` placeholders. Real values
live in `.secrets.local` (git-ignored, mode 600) and are rendered into
`packet-tracer/generated/` (git-ignored) by `tools/render-configs.sh`. The repository has a
GitHub remote, so a key committed once would be published forever. The OSPF key is issued to the
three other members privately and appears in no report, video or screenshot.

---

## D11 — rejected alternatives recorded for §5 item 2

| Alternative | Rejected because |
|---|---|
| Static routing | nothing notices a failed triangle link; §3.6 forbids isolating a building |
| FLSM, one mask everywhere | wastes the `/22`: `/27` for 10 servers, `/26` for 12 warehouse hosts |
| One management VLAN, single gateway, literal §4.1 | unimplementable over routed links (D1) |
| DHCP server on each router | §4.1 requires centralised DHCP with relay |
| SNMP read-write | expands the attack surface for no requirement (D8) |
| CDP disabled globally | destroys V1 and contradicts §3.7's interface-by-interface rule |

---

## D12 — reconciling "92 devices" with D1

The part card's 92 = VLAN 10 (44) + VLAN 20 (18) + VLAN 90 (10) + VLAN 99 (20 switches). With
D1, only the five Administration switches sit in `172.27.8.96/27`; the other fifteen management
addresses sit in the three `/28` blocks. Nothing is lost: the campus still manages 92 addresses
and the Administration block consumes 77 of them (44 + 18 + 10 + 5). The report page states both
numbers so the figure is never an invention.
