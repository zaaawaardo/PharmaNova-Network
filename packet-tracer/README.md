# `packet-tracer/` — the deliverable and its build inputs

**What this folder is.** The actual network file plus everything needed to recreate or verify it.

| Path | Tracked | Contents |
|---|---|---|
| `G04_Subject14.pkt` | yes | **the master file**: 37 devices, 37 links, 25 IOS devices configured, saved 13 Dec 2026 |
| `plan.json` | yes | device / module / link plan used for the live deploy — recreates the topology on a clean PT |
| `backups/` | yes (`.gitkeep`) | dated copies of the master before any edit |
| `generated/` | **no** | rendered configs and per-device command JSONs, containing the real secrets |

## What is inside `G04_Subject14.pkt`

* 5 × 2911 (R-ADM, R-RD, R-PROD, R-ENT, ISP), 4 with HWIC-2T in slot `0/0`
* 20 × 2960-24TT, five per building
* 3 × Server-PT (SRV-INFRA `.130`, SRV-GEST `.131`, NTP-EXT `198.51.100.123`)
* 9 × PC-PT, one representative host per user VLAN
* OSPF area 0 with MD5, point-to-point on every transit — **8/8 adjacencies FULL**
* 8 DHCP pools (V10/20/30/40/50/60/70/80; V99 mgmt static) and an 11-record DNS zone on SRV-INFRA; Syslog and NTP on SRV-GEST
* SSH v2 + RSA 1024, ACL 10, NTP client, SNMP read-only and Syslog on all 25 IOS devices

PT reports **40 canvas objects** because each modular router adds a `Power Distribution Device`.
That is normal.

## Opening it

1. Start Packet Tracer first.
2. **File → Open** → `G04_Subject14.pkt`.
3. Do **not** launch PT by double-clicking the file or passing it as an argument — that behaviour
   previously wiped the canvas.
4. Wait for the links to come up; OSPF re-forms by itself.

### Two things that are not stored in the file

* **DHCP leases.** PT does not persist them. DHCP hosts show `0.0.0.0` until `ipconfig /release` +
  `ipconfig /renew` is run on each (PC-IT is static `172.27.8.110`). The pools and relays are saved.
* **NTP synchronisation.** The configuration is correct, but PT 9 never converges: the association
  reaches `st 1`, `reach 377`, peer selected, while `show ntp status` stays *unsynchronized,
  stratum 16*. Say "association established, simulator does not finish sync" — never claim
  stratum 2/3 as an obtained result.

## `plan.json`

Machine-readable deploy plan: `devices` (37), `modules` (4 × HWIC-2T, slot `"0/0"`), `links` (37
with exact port pairs and cable type), plus DHCP/static-route/OSPF sections. Validated with
`pt_validate_plan` before the live deploy. Use it to rebuild from zero, never to "fix" the master.

## `generated/` (git-ignored)

Output of `../tools/render-configs.sh`: the same CLI templates with the real `<ENABLE>`, `<ADMIN>`,
`<RO>`, `<KEY>`, `<CHAP>` values substituted, plus `cmds/*.json` command arrays served to `pt_cli`.
It is ignored because it contains secrets. Never commit it, never copy it into a report or a
screenshot.

## `backups/`

Before any edit to the master, copy it:

```sh
cp G04_Subject14.pkt backups/G04_Subject14_2026-12-16.pkt
```

If a session goes wrong, reopen the dated copy instead of repairing by hand.
