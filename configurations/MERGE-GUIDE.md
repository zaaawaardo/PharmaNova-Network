# Merge guide — assembling the master `.pkt`

Run this on the merge day (Mon 14), never on the only copy. The master file is
`packet-tracer/G04_Subject14.pkt`; every merge produces a dated copy first.

## 0. Before touching the master

- [ ] `cp packet-tracer/G04_Subject14.pkt packet-tracer/backups/G04_Subject14_14Dec.pkt`
- [ ] confirm every device still says `G04-…` and every prompt is at `#`
- [ ] `./tools/render-configs.sh` — the rendered files contain the real key
- [ ] have the three owners' `R-*.txt` in `configurations/` and **read them** before pasting

## 1. Topology baseline the merge must not change

| Link | Ends | Media |
|---|---|---|
| R-ADM G0/1 — R-RD G0/1 | 172.27.11.128/30 | cross-over |
| R-RD G0/2 — R-PROD G0/1 | 172.27.11.132/30 | cross-over |
| R-PROD G0/2 — R-ADM G0/2 | 172.27.11.136/30 | cross-over |
| R-PROD S0/0/0 — R-ENT S0/0/0 | 172.27.11.140/30 | serial DCE (PROD) |
| R-ADM S0/0/0 — ISP S0/0/0 | 198.51.100.64/30 | serial DCE (ISP) |
| ISP G0/0 — NTP-EXT | 198.51.100.120/29 | cross-over |

If an owner used a different address or port, **the master wins** and the owner re-types; the
report is built on one numbering only.

## 2. Paste order

For each router, in this order, and check after each one:

1. identity / secrets / banner / timestamps / SSH — expect `show ip ssh` = version 2 enabled
2. LAN sub-interfaces — expect `show ip interface brief` all `up up`
3. triangle interfaces with `ip ospf message-digest-key 1 md5 <KEY>` — expect `up up`
4. `router ospf 1` block — expect `show ip ospf neighbor` to grow
5. services: NTP, SNMP, logging — expect `show ntp associations`
6. `end` + `copy running-config startup-config`

`crypto key generate rsa` must be run **alone** on each device, answer `1024`, before
`ip ssh version 2` matters.

## 3. Checks that decide whether the merge worked

| Check | Command | Expected |
|---|---|---|
| Adjacencies | `show ip ospf neighbor` on R-PROD | 3 FULL; 2 on ADM and RD; 1 on ENT |
| MD5 active | `show ip ospf interface G0/1` | "Message digest authentication enabled" |
| Routing | `show ip route ospf` on R-ADM | `O 172.27.9.0/24`, `O 172.27.10.0/24`, `O 172.27.11.64/28`, `O 172.27.11.0/27`… |
| Warehouse link | `show interfaces S0/0/0` on R-PROD | `up up`, `Encapsulation PPP`, LCP Open |
| Relay | `show ip interface G0/0.30` on R-RD | `Helper address is 172.27.8.130` |
| DNS/DHCP | PC in R&D → `ipconfig` | lease from `172.27.9.0/26`, DNS `172.27.8.130` |
| Time | `show ntp status` everywhere | synchronized, stratum 3 |
| Monitoring | MIB Browser from SRV-GEST | sysName answers on all 20 switches |
| Saved | `show startup-config \| include hostname` | one hit per device |

Twenty management addresses answering is the acceptance line of the part card. If a warehouse
switch does not answer, walk it in this order: SVI `no shutdown` → `ip default-gateway .65` →
trunk → R-ENT sub-interface → serial PPP → OSPF.

## 4. Adding the other buildings' DHCP and DNS

1. SRV-INFRA → DHCP: add the pools of `addressing/ip-addressing.md` §4 (V30, V40, V50, V60, V70,
   V80). Nine pools total.
2. SRV-INFRA → DNS: add `sw-rd1…5`, `sw-prod1…5`, `sw-ent1…5` (addresses .98–.102 and .66–.70).
3. Re-test one host per building — that is also V5.

## 5. Fix list (append to `packet-tracer/build-log.md`)

| Date | Device | Symptom | Command that proved it | Cause | Owner | Fixed |
|---|---|---|---|---|---|---|
| | | | | | | |

A fault in another building goes back to its owner with the command output, not with "it does not
work".

## 6. Close the file

- [ ] `copy running-config startup-config` on every device, last action of the session
- [ ] save the `.pkt`, close it, reopen it, re-run three checks from §3
- [ ] copy to `packet-tracer/backups/G04_Subject14_<date>.pkt`
- [ ] never edit the master on the day of submission
