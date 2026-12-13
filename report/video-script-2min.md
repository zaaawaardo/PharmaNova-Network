# My 2 minutes in the group video

Total group video: 5–10 min, MP4 H.264/AAC, ≥ 1280×720, sound checked, every member speaks and
introduces himself by first and last name. My slot is 2:00; the group's edit inserts it after the
addressing part, before the failure demonstration.

Rule that is graded: I must not read the report. The screen shows Packet Tracer, the numbers are
said from memory.

| Time | On screen | Say |
|---|---|---|
| 0:00–0:05 | Admin building highlighted in the topology | "I am Mohamed Abd Elhak, I handle Administration — the building with the services." |
| 0:05–0:15 | VLAN list or `show vlan brief` | "Four VLANs: 44 devices for management and administration, 18 for quality assurance, 10 servers, and the management VLAN." |
| 0:15–0:35 | `addressing/ip-addressing.md` table, VLAN 10/20/90/99 rows | "Sizing rule: devices times 1.2, plus the gateway. VLAN 10 needs 54 addresses, so a /26. VLAN 90 needs 13, so a /28 — one spare, and that is why VLSM beats one mask everywhere." |
| 0:35–0:55 | diagram with the four management subnets | "VLAN 99 is one /27 in Administration, gateway .97 on R-ADM. The other buildings get a local management subnet, because these links are routed — a switch behind R-RD cannot reach a gateway in 172.27.8.96 across a routed serial link. Same intent, honest implementation." |
| 0:55–1:10 | R-ADM `show ip route` | "R-ADM alone has the default route to the provider, and it is not redistributed into OSPF. The edge is not a campus route." |
| 1:10–1:22 | `show ntp status` on R-ADM | "R-ADM is stratum 2, a client of the provider clock. Clock is synchronized." |
| 1:22–1:33 | `show ntp status` on a switch | "Every other device is stratum 3, pointing at R-ADM. One reference, one offset, so the logs line up." |
| 1:33–1:45 | MIB Browser GET sysName | "SNMP read-only from SRV-GEST: GET is UDP 161, no read-write community anywhere." |
| 1:45–1:55 | `show ip ospf neighbor` on R-ADM | "Two FULL adjacencies here, eight across the campus, MD5 key id 1 — no key, no adjacency." |
| 1:55–2:00 | topology, warehouse link zoom | "If this building stops, DHCP, DNS, time and monitoring stop campus-wide — and the warehouse has no second path, so its failure can only be seen, not routed around." |

## Preparation checklist

- [ ] PT in simulation-safe state, all windows closed except the one needed
- [ ] `show ntp status` already converged (wait after the build, do not fake the wait)
- [ ] the four proof files open in a second window, in capture order
- [ ] the OSPF key is nowhere on screen — check every window before recording
- [ ] microphone test, 30 seconds, then delete the test
- [ ] one take per beat, the group edits; do not re-record the whole thing for one stumble

## Common ways this slot loses marks

| Mistake | Consequence |
|---|---|
| reading the table | "not a reading of the report" |
| saying "four adjacencies" | there are 8 FULL entries, R-PROD has three |
| claiming SNMP uses 162 | 161 for GET both ways, 162 traps only |
| showing a full config with the key visible | key must appear nowhere |
| quoting a screenshot that was not re-run | the teacher may break the network live |
