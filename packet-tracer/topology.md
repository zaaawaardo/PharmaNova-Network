# Master topology specification

Everything here is derived from `addressing/interface-table.md` and `diagrams/`. Build order is
fixed: devices → modules → cables → addresses → `copy run start`.

> **MCP rule for the live build:** before deploying, run `pt_list_devices` to confirm the real
> model names and port lists, `pt_get_device_details` for any port that is not obvious, and
> `pt_list_modules` before installing a HWIC-2T. Never invent a port name.

## 1. Devices

### Routers — Cisco 2911

| Name | Role | Module | Serial port |
|---|---|---|---|
| G04-R-ADM | Administration, campus edge, NTP reference | HWIC-2T slot 0 | S0/0/0 → ISP |
| G04-R-RD | R&D | — | — |
| G04-R-PROD | Production, DR of the triangle, warehouse DCE | HWIC-2T slot 0 | S0/0/0 → R-ENT |
| G04-R-ENT | Réghaïa warehouse | HWIC-2T slot 0 | S0/0/0 → R-PROD |
| G04-ISP | Provider simulation | HWIC-2T slot 0 | S0/0/0 → R-ADM |

Install modules with the device **powered off** (Physical tab), then power on. `pt_install_modules_batch`
handles several at once.

### Switches — Cisco 2960-24TT, five per building (20 total)

| Building | Names | Distribution | Access |
|---|---|---|---|
| Administration | G04-SW-ADM1 … ADM5 | ADM1 | ADM2–ADM5 |
| R&D | G04-SW-RD1 … RD5 | RD1 | RD2–RD5 |
| Production | G04-SW-PROD1 … PROD5 | PROD1 | PROD2–PROD5 |
| Warehouse | G04-SW-ENT1 … ENT5 | ENT1 | ENT2–ENT5 |

Twenty switches = the twenty management addresses of §3.2 (D2). Each building switch carries its
site's VLANs plus the local VLAN 99 management instance (D1).

### Servers and hosts

| Name | Model | Where | Role |
|---|---|---|---|
| G04-SRV-INFRA | Server-PT | SW-ADM4 Fa0/15 | DHCP (9 pools) + DNS zone `pharmanova.dz` |
| G04-SRV-GEST | Server-PT | SW-ADM4 Fa0/16 | Syslog + SNMP manager + backup NTP |
| G04-NTP-EXT | Server-PT | ISP G0/0 | stratum-1 reference, provider side |
| G04-PC-IT | PC-PT | SW-ADM5 Fa0/1 | administration workstation, VLAN 99 |
| G04-PC-ADM10 | PC-PT | SW-ADM2 Fa0/1 | VLAN 10 representative |
| G04-PC-QA20 | PC-PT | SW-ADM3 Fa0/21 | VLAN 20 representative |
| G04-PC-RD30 | PC-PT | SW-RD2 Fa0/1 | VLAN 30 representative |
| G04-PC-INSTR40 | PC-PT | SW-RD3 Fa0/1 | VLAN 40 representative |
| G04-PC-SUP50 | PC-PT | SW-PROD3 Fa0/1 | VLAN 50 representative |
| G04-PC-SENS60 | PC-PT | SW-PROD2 Fa0/1 | VLAN 60 representative |
| G04-PC-WH70 | PC-PT | SW-ENT2 Fa0/1 | VLAN 70 representative |
| G04-PC-SCAN80 | PC-PT | SW-ENT3 Fa0/1 | VLAN 80 representative (Wi-Fi scanner, wired for repeatable tests) |

One representative host per user VLAN is enough for V5 (lease through the relay) and for the
Q5 timeline. A WRT300N access point on VLAN 80 is the optional extension if time allows; the test
host stays wired so a screenshot can be reproduced by the teacher.

## 2. Cable schedule

| # | From | To | Cable |
|---|---|---|---|
| 1 | R-ADM G0/0 | SW-ADM1 G0/1 | straight |
| 2 | R-ADM G0/1 | R-RD G0/1 | cross |
| 3 | R-ADM G0/2 | R-PROD G0/2 | cross |
| 4 | R-RD G0/2 | R-PROD G0/1 | cross |
| 5 | R-PROD S0/0/0 | R-ENT S0/0/0 | serial, **DCE on R-PROD** |
| 6 | R-ADM S0/0/0 | ISP S0/0/0 | serial, **DCE on ISP** |
| 7 | ISP G0/0 | NTP-EXT Fa0 | cross |
| 8 | SW-ADM1 G0/2 | SW-ADM2 G0/1 | straight |
| 9 | SW-ADM1 Fa0/23 | SW-ADM3 G0/1 | straight |
| 10 | SW-ADM1 Fa0/24 | SW-ADM4 G0/1 | straight |
| 11 | SW-ADM1 Fa0/22 | SW-ADM5 G0/1 | straight |
| 12 | SW-ADM4 Fa0/15 | SRV-INFRA Fa0 | straight |
| 13 | SW-ADM4 Fa0/16 | SRV-GEST Fa0 | straight |
| 14 | SW-ADM5 Fa0/1 | PC-IT Fa0 | straight |
| 15 | SW-ADM2 Fa0/1 | PC-ADM10 Fa0 | straight |
| 16 | SW-ADM3 Fa0/21 | PC-QA20 Fa0 | straight |
| 17 | R-RD G0/0 | SW-RD1 G0/1 | straight |
| 18 | SW-RD1 G0/2 | SW-RD2 G0/1 | straight |
| 19 | R-PROD G0/0 | SW-PROD1 G0/1 | straight |
| 20 | SW-PROD1 G0/2 | SW-PROD2 G0/1 | straight |
| 21 | R-ENT G0/0 | SW-ENT1 G0/1 | straight |
| 22 | SW-ENT1 G0/2 | SW-ENT2 G0/1 | straight |

Remaining access-switch trunks follow the same pattern (distribution G0/2 → access G0/1 until the
gigabit port is used, then Fa0/22–24 on the distribution).

## 3. Interface and address quick reference

| Router | LAN gateway(s) | Triangle | Serial | Edge |
|---|---|---|---|---|
| R-ADM | .1 / .65 / .129 / .97 | 172.27.11.129, 172.27.11.138 | 198.51.100.66 | default → .65 |
| R-RD | 172.27.9.1 / .65 / .97 | 172.27.11.130, 172.27.11.133 | — | — |
| R-PROD | 172.27.10.1 / .65 / .97 | 172.27.11.134, 172.27.11.137 | 172.27.11.141 (DCE) | — |
| R-ENT | 172.27.11.1 / .33 / .65 | — | 172.27.11.142 (DTE) | — |
| ISP | 198.51.100.121 | — | 198.51.100.65 (DCE) | — |

## 4. Canvas layout

Rows, top to bottom: provider (`ISP`, `NTP-EXT`) → campus routers in a triangle → distribution
switches → access switches → hosts. Keep 120 px between rows and 90 px between columns;
`pt_auto_layout` can be used if the canvas was built by hand, then re-check the labels.

## 5. Files

| File | When |
|---|---|
| `packet-tracer/G04_Subject14.pkt` | the single master, only one editor |
| `packet-tracer/backups/G04_Subject14_13Dec.pkt` | end of the ADM build |
| `packet-tracer/backups/G04_Subject14_14Dec.pkt` | after the merge |
| `packet-tracer/backups/G04_Subject14_15Dec.pkt` | after V/P runs |

Never hand the master to a teammate. They send text; the master is edited by one person.
