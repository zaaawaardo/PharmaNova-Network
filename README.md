# PharmaNova Algérie — G04 · Subject 14

Campus network design and build for the RP module mini-project, Group 04, class group 3.

**Deadline: Thursday 17 December 2026** — three files through the Google Form:
`G04_Subject14_Report.pdf`, `G04_Subject14.pkt`, `G04_Subject14_Video.mp4`.

My part (**Administration — Mohamed Abd Elhak**): R-ADM, the two servers, the campus MD5 key,
the master `.pkt`, the merge and the submission. Part card: 92 addresses, 12.5 h, 7 configs.

## Repository map

| Path | Contents | State |
|---|---|---|
| `README.md` | this file — project map and status | done |
| `DESIGN-DECISIONS.md` | every design decision, the alternative rejected, the reason | done |
| `addressing/vlan-plan.md` | VLANs, site blocks, management design, growth reserve | done |
| `addressing/ip-addressing.md` | full IPv4 table: subnets, masks, ranges, gateways, DHCP pools | done |
| `addressing/interface-table.md` | every L3 interface of every router + peer + OSPF statements | done |
| `configurations/R-ADM.txt` | G04-R-ADM CLI, paste-ready with placeholders | done |
| `configurations/switches.txt` | G04-SW-ADM1…5 CLI, paste-ready with placeholders | done |
| `configurations/servers.md` | SRV-INFRA / SRV-GEST / PC-IT GUI configuration | done |
| `configurations/R-RD.txt`, `R-PROD.txt`, `R-ENT.txt` | interface contract the merge needs from the owners | skeleton |
| `configurations/ISP.txt` | provider simulation CLI | done |
| `configurations/MERGE-GUIDE.md` | merge day, step by step, with the checks after each step | done |
| `packet-tracer/topology.md` | devices, modules, cables, port schedule | done |
| `packet-tracer/build-log.md` | build checklist and what remains blocked | in progress |
| `diagrams/physical.{dot,md,png}` | physical topology (devices, ports, cables) | done |
| `diagrams/logical.{dot,md,png}` | logical topology (VLANs, subnets, OSPF domain) | done |
| `screenshots/README.md` | the four ADM proofs: exact command, expected output, file name | done |
| `report/administration-page.md` | my report page, Q1/Q4/Q10/Q11, V and P rows | done |
| `report/video-script-2min.md` | the 2-minute clip, second by second | done |
| `report/submission-checklist.md` | acceptance before the form | done |
| `G04_Administration_Guide.md` | earlier draft guide — superseded by `configurations/` | reference |

`addressing/ip-addressing.xlsx` was an empty 0-byte placeholder and has been replaced by
`addressing/ip-addressing.md`.

## Secrets — read this before touching anything

The four lab secrets (`<ENABLE>`, `<ADMIN>`, the SNMP RO community, the OSPF MD5 key) live in
**`.secrets.local`**, which is git-ignored and must stay that way:

* never in the report, never in the video, never in a screenshot;
* the MD5 key is issued **once** and typed identically on all four routers;
* the committed `configurations/*.txt` keep the placeholders on purpose.

Render paste-ready copies into `packet-tracer/generated/` (also ignored):

```sh
./tools/render-configs.sh
```

Then paste `packet-tracer/generated/R-ADM.txt` into the device. Never paste the placeholder
version — it contains no key.

## Status at 2026-12-13

| Item | State |
|---|---|
| Design (addressing, VLANs, interfaces, topology) | complete |
| ADM configuration text | complete, untested in Packet Tracer |
| Packet Tracer build | **blocked: PT not connected to the MCP bridge** |
| Screenshots V2/V3/V4/V6 | **blocked: need the build** |
| Teammates' configs, merge | **blocked: no sheets received** |

The build resumes at `packet-tracer/build-log.md` — open PT with
Extensions → MCP BUILDER, then run the checklist top to bottom.
