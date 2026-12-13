# Build log — master `.pkt`

One entry per session. Every entry says what was done, what was proven, and what is still open.
The teacher may break the network live, so this file records **verified facts only** — nothing is
ticked until the command has been run.

## Session 1 — 2026-12-13 (design and configuration text)

**Environment check.** `pt_bridge_status` → *"Packet Tracer is NOT connected over any channel."*
No topology was drawn and no command was pasted. This session produced the design and the
paste-ready configuration only.

### Done and verifiable in this repository

| Item | Proof in the repo |
|---|---|
| Address plan, 10 VLANs + 5 transit `/30` | `addressing/ip-addressing.md`, non-overlap proof §6 |
| VLAN and management design | `addressing/vlan-plan.md`, decision D1 |
| Full L3 interface table | `addressing/interface-table.md` §2–§6 |
| OSPF statement plan, 8 expected FULL entries | `addressing/interface-table.md` §7 |
| R-ADM CLI | `configurations/R-ADM.txt` |
| Five ADM switches CLI | `configurations/switches.txt` |
| Server, DNS, DHCP, Syslog, SNMP, NTP steps | `configurations/servers.md` |
| Interface contract for the other three routers | `configurations/R-{RD,PROD,ENT}.txt` |
| Merge procedure and acceptance checks | `configurations/MERGE-GUIDE.md` |
| Physical and logical diagrams | `diagrams/` |
| Secrets isolated from git | `.secrets.local` (ignored, mode 600), `tools/render-configs.sh` |

### Not done — blocked, not forgotten

| Item | Blocker |
|---|---|
| Draw the topology, 5 routers + 20 switches + 3 servers + 9 hosts | PT not connected to the MCP bridge |
| Install HWIC-2T, cable 22 links, `no shutdown` everything | same |
| Paste R-ADM and the five switches | same |
| Server-PT: 9 DHCP pools, DNS zone, Syslog, NTP, MIB browser | same |
| `crypto key generate rsa` on every device | same |
| `copy running-config startup-config` audit on every device | same |
| Screenshots V2, V3, V4, V6 | same |
| Merge with R-RD / R-PROD / R-ENT sheets | no sheets received |
| V1, V5, P1–P3 | need the merged network |

### Exact resume point

1. Open Packet Tracer with Extensions → MCP BUILDER, then `pt_bridge_status` must report connected.
2. `pt_list_devices` → confirm 2911, 2960-24TT, Server-PT, PC-PT exist in this PT build.
3. `pt_list_modules` → confirm HWIC-2T; `pt_add_device` ×5 routers, ×20 switches, ×3 servers, ×9 PCs.
4. Install modules with the devices powered off, then cable from `packet-tracer/topology.md` §2.
5. `pt_fast_forward` so links come up, then paste `packet-tracer/generated/R-ADM.txt`.
6. Paste one switch block at a time, in the order ADM1 → ADM2 → ADM3 → ADM4 → ADM5.
7. Configure the servers from `configurations/servers.md`, then run the `show` checks in
   `configurations/R-ADM.txt` and `configurations/switches.txt` §VERIFY.
8. Save `packet-tracer/G04_Subject14.pkt` and copy to `packet-tracer/backups/G04_Subject14_13Dec.pkt`.
9. Capture the four proofs into `screenshots/` using `screenshots/README.md`.

### Notes recorded during design (for the report, not for the console)

* The brief's single campus-wide VLAN 99 cannot work over routed links; D1 records the analysis,
  the chosen per-site management instances, and how to reverse the decision in one minute.
* `logging trap informational` replaces `debugging` so the Q5 timeline is readable (D5).
* The VLAN 99 DHCP pool starts at `.111` because `.98`–`.102` are switch SVIs (D3).
* SRV-GEST is the fallback NTP source with its clock aligned to the provider; PT's server service
  exposes no upstream-client field, so no stratum is claimed for it (D6).
* The warehouse CHAP secret is separate from the OSPF key and lives in `.secrets.local` as `CHAP`.

---

## Session template

```
## Session N — YYYY-MM-DD

Environment: pt_bridge_status = connected / file-bridge / not connected

Done:
  - …
Verified (command → output):
  - …
Open / blocked:
  - …
Next session starts at: step … of packet-tracer/topology.md
```
