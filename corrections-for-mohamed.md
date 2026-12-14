# Corrections proposed for `done.md` / `explain.md` (from the R&D owner)

These files belong to Mohamed: nothing in them was edited. Each line below says what to change and
why; every point was checked in the master on 14 Dec 2026 (Packet Tracer 9.0.1 + MCP).

| # | File · section | Now says | Should say | Evidence |
|---|---|---|---|---|
| 1 | done.md §12.1 | `[x] copy running-config startup-config on every device` | `[ ]`: the 20 switches were never saved | `startup-config` of SW-RD1 and SW-ADM2 is empty |
| 2 | done.md §10.9 "Per-owner pages" | PROD Q8, Q9 · ENT Q3, Q5, Q12 (Q6 missing) | PROD **Q5, Q8, Q12** · ENT **Q3, Q6, Q9** (as on the four part cards) | part-card PDFs, last line |
| 3 | done.md §3 D10, §14.1, explain.md §9 | "the OSPF key appears in no artifact" | the `.pkt` stores the OSPF key and the SNMP community in clear, and the repo is public: make it private, then change both | `pt_backup_config` on R-RD / R-ADM |
| 4 | done.md §6 / configurations/R-RD.txt vs .pkt | `ntp server 172.27.8.97` + `.131` | the saved R-RD has only `ntp server 172.27.8.131`; re-add `.97` (or document that PT keeps one server) | R-RD startup-config |
| 5 | done.md §3 D8 | SNMP RO, no ACL | `snmp-server community <RO> RO 20` + `access-list 20 permit host 172.27.8.131` on all devices (brief §3.5: reads come from SRV-GEST) | design review |
| 6 | done.md §3 D3, §7.1 | VLAN 99 DHCP pool `.111–.126`, PC-IT on DHCP | PC-IT static (e.g. 172.27.8.110), remove pool V99 — Q2 says management addresses are fixed | design review |
| 7 | done.md §6 "point-to-point is mandatory" | broadcast type left links in 2WAY (DROTHER vs DR) / EXSTART | keep the fix, drop the explanation: on a 2-router /30 there is a DR and a BDR, never 2WAY; EXSTART usually means an MTU mismatch | OSPF theory |
| 8 | explain.md header / brief §4.3 | file saved in PT 9.0.1 | confirm with the teacher that PT 9 is accepted (brief says 8.x); a 9.0 file may not open in 8.x | brief §4.3 |

Corrected copies of the five group PDFs (original pages + one errata page) are in
`docs/pdfs/*_v2.1_errata.pdf`.
