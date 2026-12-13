# Group report — assembly outline

Target file: `G04_Subject14_Report.pdf`. Cover page: Group 04 · class group 3 · four full names.
Every heading below needs content — the brief says a heading with nothing under it earns nothing.

| # | Section | Content required (§7.2, §5) | Source in this repo | Owner |
|---|---|---|---|---|
| 0 | Cover + task distribution | group, names, per-member hours and scope | this table | leader |
| 1 | Client presentation | PharmaNova, 300 employees, 4 sites, 4 IT staff, regulatory angle | brief §1 | leader |
| 2 | Context and problem | the four audit findings → documentable / traceable / secured / monitorable | brief §2 | leader |
| 3 | Requirements study | 226 devices, 10 segments, flows of §3.5, availability §3.6, security §3.7 | brief §3, `addressing/ip-addressing.md` | all |
| 4 | Architecture | devices, roles, links, **one rejected alternative with reason** | `DESIGN-DECISIONS.md` | ADM |
| 5 | Physical topology | devices, interfaces, modules, cable types | `diagrams/physical.png`, `packet-tracer/topology.md` | ADM |
| 6 | Logical topology | VLANs, subnets, gateways, OSPF domain, edge route | `diagrams/logical.png` | ADM |
| 7 | IPv4 addressing plan | network, prefix, mask, first/last, broadcast, gateway, required, available | `addressing/ip-addressing.md` §1 | ADM |
| 8 | Subnet calculation | growth 20 %, prefix choice, VLSM order, non-overlap proof | `addressing/ip-addressing.md` §6 | ADM |
| 9 | Interface table | every L3 interface of every router + peer | `addressing/interface-table.md` | ADM |
| 10 | Routing tables | planned **and** captured `show ip route`, two routers commented line by line | merge day | ADM + RD |
| 11 | Configuration extracts | commented, secrets masked, one per protocol | `configurations/` | each owner |
| 12 | V1–V6 results | procedure, expected, obtained, screenshot, gap explained | `screenshots/`, `report/administration-page.md` §6 | all |
| 13 | P1–P3 results | symptoms, approach, commands, cause, fix | merge day + failure runs | all |
| 14 | Q1–Q12 | from the prototype, none omitted | `report/administration-page.md` Q1/Q4/Q10/Q11 + owners | all |
| 15 | Conclusion | what the network proves against the audit findings | last | leader |

## Per-owner pages

| Member | Page | Questions to defend |
|---|---|---|
| Mohamed (ADM) | `report/administration-page.md` — complete | Q1, Q4, Q10, Q11 |
| R&D | VLAN 30/40, instruments, OSPF neighbour loss (P1) | Q2, Q7 |
| Production | clean room, serial PPP/CHAP, warehouse dependency | Q8, Q9 |
| Warehouse | VLAN 70/80, stub link detection, gateway failure (P3) | Q3, Q5, Q12 |

All twelve questions are answered by the group; everyone must be able to answer any of them.

## Assembly rules

* One numbering only: the addresses in `addressing/ip-addressing.md`. If a capture shows a
  different address, the capture is wrong, not the plan.
* Screenshots keep their file names, one caption each.
* The OSPF key is masked in every extract and absent from every image and from the video.
* `Obtained` cells are filled from real runs, never from the expected column.
* Export once the PDF opens on another machine; check page count and image resolution.
