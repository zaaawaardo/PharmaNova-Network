# Explain — G04 · Subject 14 · PharmaNova Algérie

This is the **whole-project explanation**: what the network is, why it is built that way, how the
pieces fit, and how the repository is laid out on disk. It is written for someone who opens the
repository cold — a teammate, a teacher, or the group a year from now.

Read this file first. Then:

| If you want… | Read |
|---|---|
| the complete engineering record, every table and every measurement | `done.md` |
| to see the network running | open `packet-tracer/G04_Subject14.pkt` |
| to retype a device | `configurations/<device>.txt` |
| the picture | `diagrams/physical.png`, `diagrams/logical.png` |
| the assignment | `Subject14_Brief.pdf` |

**Deliverables of the module** (submitted through the Google Form, deadline 17 Dec 2026):
`G04_Subject14_Report.pdf`, `G04_Subject14.pkt`, `G04_Subject14_Video.mp4`.
Only the second one exists today; the report and the video are still to be produced.

---

## 1. The client and the problem

PharmaNova Algérie is a pharmaceutical manufacturer with **300 employees across four sites** and a
four-person IT team:

| Site | Block | What is there |
|---|---|---|
| Administration (Rouiba) | 172.27.8.0/24 | management, quality assurance, IT, server room, provider edge |
| R&D (Rouiba) | 172.27.9.0/24 | laboratories and analytical instruments |
| Production (Rouiba) | 172.27.10.0/24 | clean-room sensors and production supervision |
| Warehouse (Réghaïa) | 172.27.11.0/24 | storage office and Wi-Fi scanners |

A previous audit produced four findings, and the whole design answers them:

1. the network is **not documentable** — nobody can say what is plugged where;
2. incidents are **not traceable** — logs have no common clock;
3. access is **not secured** — shared passwords, Telnet, no management separation;
4. the estate is **not monitorable** — no SNMP, failures are discovered by users.

The four-person team is the constraint that shapes everything: one management address per device,
centralised services, and no design that needs a specialist to operate.

---

## 2. What the brief demands

| Requirement | Number | Where it is satisfied |
|---|---|---|
| Addressable devices | 226, with 20 % growth | `done.md` §2.1, §2.5 |
| Segments | 10 user/service VLANs | `done.md` §2 |
| Growth rule | `ceil((hosts+other) × 1.20) + 1 gateway` | VLSM table |
| Availability | no building may be isolated by one link | routed triangle + serial stub |
| Security | SSH, ACLs, read-only monitoring, no clear-text secrets | §9 below |
| Documentability | topology reconstructable from the devices themselves | CDP policy, naming |
| Traceability | one time reference, millisecond log stamps | NTP hierarchy + Syslog |
| Monitorability | SNMP on every router and switch | read-only community |

---

## 3. Architecture

### 3.1 Devices — 37 in the live file

| Class | Model | Count | Role |
|---|---|---|---|
| Routers | Cisco 2911 | 5 | one per site + provider simulation |
| Switches | Cisco 2960-24TT | 20 | five per building |
| Servers | Server-PT | 3 | DHCP/DNS, Syslog/SNMP/NTP, provider clock |
| Hosts | PC-PT | 9 | one representative host per user VLAN |

Four routers carry a **HWIC-2T** in slot `0/0` to obtain `Serial0/0/0`: R-ADM and ISP (provider
link), R-PROD and R-ENT (warehouse link).

### 3.2 Three different link types, on purpose

```
        NTP-EXT
           |
         [ISP]                      provider simulation, no campus routes
           | serial 198.51.100.64/30
        [R-ADM] ----cross---- [R-RD]
           |  \                  /
           |   \                /
           |    cross        cross
           |     \            /
           |      [R-PROD] ---
           |          | serial 172.27.11.140/30 (PPP/CHAP)
           |      [R-ENT]
           |
      [SW-ADM1] --trunk-- other ADM switches
```

* **Routed triangle** between R-ADM, R-RD and R-PROD: three point-to-point `/30` links. No campus
  link is a switched LAN, so no spanning-tree domain spans the campus and every path is routed.
* **Serial stub** to the warehouse: one PPP link with CHAP, the only path to Réghaïa — a failure is
  detectable but not routable around, which the report states instead of hiding.
* **Switched trees inside each building**: one distribution switch, four access switches, 802.1Q
  trunks, access ports to hosts. A building is a tree, so no loop exists inside it.

### 3.3 Why 20 switches and not 4

The brief counts one management address per switch (20) and each building needs 73–96 access ports
for its documented device count. Five 2960-24TT per building gives 96 ports and matches the count
the report claims. One switch per building would be cheaper in Packet Tracer but would contradict
the brief's own numbers.

### 3.4 Where routing happens

Inter-VLAN routing is done by **802.1Q sub-interfaces on the building router** — no Layer-3 switch,
no VLAN interface doing routing. That is the brief's architecture, and it keeps one policy point per
building.

---

## 4. Addressing

`172.27.8.0/22` — four contiguous `/24`, one per site. Transit and provider links are collected in
`172.27.11.128/25` so the routing domain is visible at a glance.

### 4.1 VLSM, computed

The rule is applied literally: required = ceil((hosts + other) × 1.20) + 1 gateway, then the longest
prefix that fits. Worked example, VLAN 10: 44 devices → 53 → 54 addresses → `/26` (62 usable).
VLAN 90 (servers): 10 → 12 → 13 → `/28` (14 usable, **one spare**). That single spare is the
argument against one mask everywhere: a `/27` would have burned 17 addresses the production VLAN
needed; a `/29` cannot hold ten servers plus a gateway.

| VLAN | Name | Site | Subnet | Gateway |
|---|---|---|---|---|
| 10 | MGMT-ADMIN | ADM | 172.27.8.0/26 | 172.27.8.1 |
| 20 | QA | ADM | 172.27.8.64/27 | 172.27.8.65 |
| 90 | SERVERS | ADM | 172.27.8.128/28 | 172.27.8.129 |
| 99 | NET-MGMT | ADM | 172.27.8.96/27 | 172.27.8.97 |
| 30 | RD-LABS | R&D | 172.27.9.0/26 | 172.27.9.1 |
| 40 | RD-INSTR | R&D | 172.27.9.64/27 | 172.27.9.65 |
| 99 | local mgmt | R&D | 172.27.9.96/28 | 172.27.9.97 |
| 60 | CLEANROOM | PROD | 172.27.10.0/26 | 172.27.10.1 |
| 50 | PROD-SUP | PROD | 172.27.10.64/27 | 172.27.10.65 |
| 99 | local mgmt | PROD | 172.27.10.96/28 | 172.27.10.97 |
| 80 | WH-SCANNERS | ENT | 172.27.11.0/27 | 172.27.11.1 |
| 70 | WH-OFFICE | ENT | 172.27.11.32/27 | 172.27.11.33 |
| 99 | local mgmt | ENT | 172.27.11.64/28 | 172.27.11.65 |

### 4.2 The one honest deviation (D1)

The brief gives VLAN 99 a single subnet on R-ADM and says every switch in every building is
addressed from it. That cannot work here: the campus links are **routed**, so a switch behind R-RD
cannot ARP for a gateway in `172.27.8.96/27` on another router's segment. VLAN 99 keeps that subnet
and carries the five Administration switches plus PC-IT; each other building gets a local `/28`
management sub-interface on its own router. Intent preserved (control plane separate, one ACL point
per building, fixed addresses), cost stated: three extra gateways and three ACL lines. Full argument
and the rejected workarounds are in `done.md` D1.

### 4.3 Transit and provider links

| Link | Subnet | End A | End B |
|---|---|---|---|
| R-ADM — R-RD | 172.27.11.128/30 | .129 R-ADM | .130 R-RD |
| R-RD — R-PROD | 172.27.11.132/30 | .133 R-RD | .134 R-PROD |
| R-PROD — R-ADM | 172.27.11.136/30 | .137 R-PROD | .138 R-ADM |
| R-PROD — R-ENT (serial, PPP/CHAP) | 172.27.11.140/30 | .141 R-PROD (DCE) | .142 R-ENT |
| R-ADM — ISP (provider) | 198.51.100.64/30 | .66 R-ADM | .65 ISP (DCE) |
| ISP — NTP-EXT | 198.51.100.120/29 | .121 ISP | .123 NTP-EXT |

Everything static (switches, servers, gateways, management addresses) has its own register in
`done.md` §2.3 — a switch cannot be a DHCP client for its management address, and the server may be
down.

---

## 5. Layer 2

| Building | Distribution | Access 2 | Access 3 | Access 4 | Access 5 |
|---|---|---|---|---|---|
| ADM | ADM1 (trunks + R-ADM) | 24 × V10 | 20 × V10 + 4 × V20 | 14 × V20 + 10 × V90 | V99 for PC-IT |
| R&D | RD1 | 24 × V30 | 20 × V30 + 4 × V40 | 24 × V40 | 24 × V30 |
| PROD | PROD1 | 24 × V60 | 20 × V60 + 4 × V50 | 24 × V50 | 24 × V60 |
| ENT | ENT1 | 24 × V80 | 20 × V80 + 4 × V70 | 24 × V70 | 24 × V80 |

Rules applied on every switch: native VLAN stays 1 and carries no user traffic; every trunk carries
all VLANs; every access port is `switchport mode access` + `spanning-tree portfast` + `no cdp
enable`; unused ports are administratively shut down; **`line vty 0 4`** because the 2960 exposes
five VTY lines (D4). Switch-to-switch links are physically **cross-over** even on Gigabit ports —
Packet Tracer validates the DTE/DCE rule and warns otherwise.

---

## 6. Layer 3 — OSPF

* One area, area 0; `router-id` = site number (`1.1.1.1` R-ADM … `5.5.5.5` ISP has none).
* MD5 authentication, key id 1, identical key on all four campus routers — no key, no adjacency.
* `ip ospf network point-to-point` on every transit and serial interface. **Measured necessity:** on
  the default broadcast type the triangle sat in 2WAY/EXSTART; the point-to-point type produced
  **8/8 FULL**.
* LAN sub-interfaces are passive; only the four transit links and the serial run OSPF.
* The default route exists **only on R-ADM** (`ip route 0.0.0.0/0 198.51.100.65`) and is **not
  redistributed**. Advertising it would make R-ADM transit for traffic it was never sized for.

Expected and measured adjacencies: R-ADM 2, R-RD 2, R-PROD 3, R-ENT 1 — eight entries, not four
links.

---

## 7. The edge

`G04-ISP` is a simulation of the provider: two interfaces, no OSPF, no SNMP, no Syslog, no CDP
towards the time source. It holds **no route to `172.27.0.0/16`** — a provider does not route a
customer's private space. Consequence: campus hosts cannot ping `198.51.100.123`; only R-ADM sources
NTP from it. That is intended behaviour and is demonstrated in the video rather than hidden.

`G04-NTP-EXT` is the stratum-1 reference clock at `198.51.100.123/29`, gateway `198.51.100.121`.

---

## 8. Services

| Service | Where | Design point |
|---|---|---|
| DHCP | SRV-INFRA `172.27.8.130` | 8 pools, one per user VLAN (V10/20/30/40/50/60/70/80; V99 mgmt static, VLAN 90 static) ; every LAN sub-interface has `ip helper-address`; **no pool on any router** |
| DNS | SRV-INFRA | zone `pharmanova.dz`, 11 A records (4 routers, 5 ADM switches, 2 servers) |
| NTP | hierarchy | NTP-EXT stratum 1 → R-ADM stratum 2 → every other device points to `.97` (stratum 3 when synced; `.131` fallback intended but PT 9 keeps one server — D6) |
| Syslog | SRV-GEST `172.27.8.131` | every device sends there; stamps carry milliseconds (`12.13.2026 08:39:15.095 PM`) |
| SNMP | every router/switch | **read-only** community only; GET is UDP 161, traps 162; no SET is ever performed |

The DHCP lease detail that matters when the file is reopened: **Packet Tracer does not persist leases
in `.pkt`**. Pools and relays survive; the 8 DHCP hosts show `0.0.0.0` until `ipconfig /renew` is run (PC-IT is static)
once per host. Same behaviour as a real client after a power cycle.

---

## 9. Security

| Control | Implementation | Limit stated |
|---|---|---|
| Local admin | `username admin privilege 15 secret`, `enable secret` | — |
| Clear-text leftovers | `service password-encryption` | type-7, reversible — the real protection is `secret` |
| Remote access | SSH v2, RSA 1024, `transport input ssh`, Telnet refused | PT refuses larger keys; SSH v2 is what is graded |
| Management ACL | `access-class 10 in` on VTY, one permit per management subnet | four lines instead of one, consequence of D1 |
| CDP | on for infrastructure links, **off** on host ports and the provider interface | per interface, never `no cdp run` |
| SNMP | `snmp-server community <RO> RO` | v2c sends the community in clear text — stated in the report |
| Secrets | placeholders in git, real values in `.secrets.local` (600, ignored) | OSPF key appears in no report, video or screenshot |

The OSPF key is typed identically on four routers and is the one string that must never reach an
artifact.

---

## 10. Working-directory architecture

This section is the map of **what lives where on disk**, why, and how the files flow into each
other.

### 10.1 Tree

```
PharmaNova-Network/
├── done.md                      ← complete engineering record (admin part + master build)
├── explain.md                   ← this file: whole-project explanation + this map
├── Subject14_Brief.pdf          ← the assignment, untouched
├── .secrets.local               ← 5 real secrets, mode 600, GIT-IGNORED, never committed
├── .gitignore                   ← secrets, rendered configs, generated PDFs, PT noise
│
├── configurations/              ← source of truth for CLI, secrets as <PLACEHOLDERS>
│   ├── README.md                ← what the folder is, placeholders, render → paste workflow
│   ├── R-ADM.txt                ← campus edge + NTP reference + 4 sub-interfaces + ACL 10
│   ├── R-RD.txt                 ← R&D router
│   ├── R-PROD.txt               ← Production router (triangle + serial DCE + PPP/CHAP)
│   ├── R-ENT.txt                ← Warehouse router (serial DTE + stub OSPF)
│   ├── ISP.txt                  ← provider simulation
│   ├── switches.txt             ← SW-ADM1…ADM5
│   ├── switches-RD.txt          ← SW-RD1…RD5
│   ├── switches-PROD.txt        ← SW-PROD1…PROD5
│   └── switches-ENT.txt         ← SW-ENT1…ENT5
│
├── diagrams/                    ← Graphviz source is the truth, PNG is generated
│   ├── README.md                ← what each drawing shows, regenerate commands
│   ├── physical.dot / .png      ← devices, models, modules, interfaces, cable types
│   └── logical.dot  / .png      ← VLANs, subnets, gateways, OSPF domain, edge route
│
├── packet-tracer/
│   ├── README.md                ← how to open the master, what is not persisted, plan/backups
│   ├── G04_Subject14.pkt        ← THE MASTER: 37 devices, 37 links, configured and saved
│   ├── plan.json                ← device/module/link plan used for the live deploy
│   ├── backups/                 ← dated copies of the master before any edit
│   │   └── README.md            ← naming and restore procedure
│   └── generated/               ← GIT-IGNORED: rendered configs with REAL secrets
│       ├── R-ADM.txt … ISP.txt
│       └── cmds/*.json          ← per-device command arrays served to pt_cli
│
├── screenshots/                 ← V1–V6 / P1–P3 proofs (manual capture, still empty)
│   └── README.md                ← naming, the capture rule, what to capture where
├── tools/
│   ├── README.md                ← what each script reads and writes
│   └── render-configs.sh        ← .secrets.local → packet-tracer/generated/
└── G04_Subject14_Administration_Mohamed-Abdelhak.pdf
                                 ← earlier printed part guide, generated, NOT tracked
```

### 10.2 The flow

```
Subject14_Brief.pdf
        │  design decisions, addressing, interface table
        ▼
    done.md  ──────────────►  diagrams/*.dot ──dot──► *.png
        │
        │  hand-written CLI with <PLACEHOLDERS>
        ▼
configurations/*.txt
        │  tools/render-configs.sh  +  .secrets.local
        ▼
packet-tracer/generated/*.txt  +  cmds/*.json      (git-ignored)
        │  pt_cli, device by device
        ▼
packet-tracer/G04_Subject14.pkt  ──►  screenshots/  ──►  report + video
```

### 10.3 What each path is for, and what must never happen

| Path | Committed? | Purpose | Rule |
|---|---|---|---|
| `done.md` | yes | the full record: decisions, tables, configs, build log, verification, report material | update it when a measured fact changes |
| `explain.md` | yes | orientation for a cold reader + this map | keep it free of secrets and measurements it cannot back |
| `*/README.md` | yes | what each folder contains and how to use it — one per folder | keep it in sync when a file is added, renamed or deleted |
| `configurations/` | yes | retyping a device from scratch, reviewable in git | placeholders only — no secret ever |
| `packet-tracer/generated/` | **no** | paste-ready copies with the real secrets | regenerated, never edited by hand |
| `packet-tracer/G04_Subject14.pkt` | yes (binary) | the deliverable | save under a **distinct name**; never open the old empty `project.pkt` |
| `packet-tracer/plan.json` | yes | recreates the topology on a clean PT | modules and ports must match reality |
| `diagrams/*.dot` | yes | drawing source | edit the `.dot`, regenerate the PNG |
| `screenshots/` | when taken | the graded proofs | prompt + command + output in one frame |
| `.secrets.local` | **never** | the five real values | mode 600, in `.gitignore`, check before every push |
| `G04_Subject14_*.pdf` | **no** | generated deliverables | listed in `.gitignore` |

### 10.4 Rendering the real configuration

```sh
./tools/render-configs.sh        # writes packet-tracer/generated/*.txt and cmds/*.json
```

It substitutes `<ENABLE>`, `<ADMIN>`, `<RO>`, `<KEY>` and `<CHAP>` from `.secrets.local`. The
committed templates stay useless to a reader of the public repository, which is the point: the
remote is public and a key committed once is published forever.

### 10.5 Regenerating the diagrams

```sh
cd diagrams
dot -Tpng -Gdpi=140 physical.dot -o physical.png
dot -Tpng -Gdpi=140 logical.dot  -o logical.png
```

Never edit a PNG by hand — the `.dot` is the source of truth.

---

## 11. Opening the file and demonstrating it

1. Open `packet-tracer/G04_Subject14.pkt` in Packet Tracer 9.x. The canvas shows **37 devices and
   37 links** (plus three power trays for the modular routers — normal).
2. Wait for the links to come up (green triangles). OSPF re-forms on its own.
3. Run `ipconfig /release` then `ipconfig /renew` on the 8 DHCP hosts (PC-IT is static `172.27.8.110`) — leases are not stored in the file.
4. Checks worth showing:

| Check | Command | Expected |
|---|---|---|
| adjacencies | `show ip ospf neighbor` on any router | 2 / 2 / 3 / 1 FULL depending on router |
| routes | `show ip route ospf` on R-ADM | all ten remote subnets, `O` |
| edge | `show ip route static` on R-ADM | `S* 0.0.0.0/0 via 198.51.100.65` |
| provider isolation | `pt_read_routes` on ISP | only its two connected links |
| VLANs | `show vlan brief` on any access switch | the building's VLANs, ports assigned |
| trunk | `show interfaces trunk` on a distribution switch | G0/1 + four access trunks |
| leases | `ipconfig` on a host | address in its subnet, gateway, DNS `.130` |
| names | `nslookup srv-gest.pharmanova.dz` from PC-IT | `172.27.8.131` |
| remote access | `ssh -l admin 172.27.8.97` from PC-IT | password prompt → `G04-R-ADM#` |
| refused | `telnet 172.27.8.97` from PC-IT | connection refused (SSH only) |
| logs | Services → Syslog on SRV-GEST | lines from many devices, millisecond stamps |

---

## 12. What is proven, what is open

**Proven in the live file:** 37/37 links; all 25 IOS devices configured with zero rejected lines;
OSPF 8/8 FULL; complete OSPF and static routing tables; 8 DHCP pools and 8 leases (PC-IT static); 11 DNS records;
Syslog entries with millisecond stamps; SSH v2 + RSA 1024 on every device; save and reopen.

**Open, and not to be claimed otherwise:**

* **NTP client sync never completes in Packet Tracer 9** — the association reaches `st 1`,
  `reach 377`, peer selected, but `show ntp status` stays *unsynchronized, stratum 16*. The hierarchy
  is correct for real IOS; the simulator does not finish the state machine.
* **Screenshots V1–V6 and failure runs P2/P3 are not captured.** `pt_cli` cannot present a device
  window on Linux, so they must be taken by hand in the PT window.
* **SSH login, `nslookup` and Telnet refusal were never run from a host** — configured, not
  demonstrated.
* **SNMP has not been queried from the MIB Browser** — the community is set, the GET is not proven.
* **`copy run start` was not swept on all 20 switches** — routers were saved; the switch sweep is
  pending (the `.pkt` itself keeps the configuration either way).
* **The build is a prototype**: 37 devices with 9 representative hosts, not 226 hosts. The plan is
  sized for 226; the file proves the design, not the head-count.
* **Report PDF and video do not exist yet.**

The engineering is done; the graded evidence is not. That is the honest state of this repository.

---

## 13. Document map

| File | What it answers |
|---|---|
| `explain.md` | what the project is, how it works, where everything lives |
| `done.md` | the measured record: decisions D1–D12, VLSM tables, interface table, port map, configs, servers, build log, verification, report page, video script, checklist |
| `configurations/README.md` | how to use the CLI templates, the placeholders, the render step |
| `diagrams/README.md` | what each drawing shows, how to regenerate it |
| `packet-tracer/README.md` | how to open the master, what is not persisted, plan and backups |
| `screenshots/README.md` | naming and capture rules for V1–V6 and P1–P3 |
| `tools/README.md` | what the scripts read and write, verification |
| `Subject14_Brief.pdf` | the assignment itself |
| `configurations/*.txt` | the exact CLI per device, with secret placeholders |
| `diagrams/physical.png` | devices, modules, interfaces, cables, addresses |
| `diagrams/logical.png` | VLANs, subnets, gateways, OSPF domain, edge |
| `packet-tracer/G04_Subject14.pkt` | the working network |
