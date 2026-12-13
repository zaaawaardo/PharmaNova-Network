# `configurations/` — device CLI, paste-ready

**What this folder is.** The source of truth for every router and switch command line in the
project. One file per device class, secrets written as placeholders. These are the files you read,
review, diff and paste — the live network itself is `../packet-tracer/G04_Subject14.pkt`.

**It is not the running network.** Editing a `.txt` here changes nothing until it is rendered and
typed into a device.

## Files

| File | Devices | Contents |
|---|---|---|
| `R-ADM.txt` | G04-R-ADM | campus edge, 4 sub-interfaces, triangle links, serial to ISP, static default, OSPF MD5, ACL 10, NTP/SNMP/Syslog |
| `R-RD.txt` | G04-R-RD | VLAN 30/40, local management `172.27.9.97`, two transit links |
| `R-PROD.txt` | G04-R-PROD | VLAN 50/60, management `.97`, three transits, serial DCE with PPP/CHAP |
| `R-ENT.txt` | G04-R-ENT | VLAN 70/80, management `.65`, serial DTE, stub OSPF |
| `ISP.txt` | G04-ISP | provider simulation, no campus routes, CDP off to the time source |
| `switches.txt` | G04-SW-ADM1…5 | five building blocks |
| `switches-RD.txt` | G04-SW-RD1…5 | five building blocks |
| `switches-PROD.txt` | G04-SW-PROD1…5 | five building blocks |
| `switches-ENT.txt` | G04-SW-ENT1…5 | five building blocks |

Twenty switches, five routers, 25 devices in total.

## Placeholders

| Placeholder | Meaning |
|---|---|
| `<ENABLE>` | `enable secret` |
| `<ADMIN>` | password of local user `admin` |
| `<RO>` | SNMP read-only community |
| `<KEY>` | OSPF MD5 key, identical on the four campus routers |
| `<CHAP>` | PPP CHAP password on the warehouse serial link |

No real value may ever appear in this folder. The repository is public.

## How to use

```sh
../tools/render-configs.sh        # from the repo root: ./tools/render-configs.sh
```

The script reads `.secrets.local` and writes the substituted copies to
`../packet-tracer/generated/`, which is git-ignored. Paste **generated**, never the template —
the template has no key and no password.

Then, per device, either paste by hand in the PT CLI tab or through the automation bridge
(`pt_cli`), one device at a time.

## Rules already encoded in these files

* `line vty 0 4`, not `0 15` — the 2960 exposes five VTY lines.
* `transport input ssh` and `access-class 10 in` on every VTY.
* `ip ospf network point-to-point` on every transit and serial interface. Without it the triangle
  sat in 2WAY/EXSTART instead of FULL.
* `service timestamps log datetime msec` so Syslog entries can be ordered.
* `ntp server 172.27.8.97` then `172.27.8.131` on every device.
* `snmp-server community <RO> RO` — read-only, never RW.
* CDP per interface: on for infrastructure, off on host ports and the provider edge.

## Two Packet Tracer traps

1. `crypto key generate rsa` must be run **alone**; answer `1024` at the prompt. The one-line
   `... modulus 1024` form is rejected by PT 9, and `ip domain-name` must be set first.
2. `logging trap informational` is rejected by PT 9 — the default level already is informational,
   so the command is deliberately absent.

Full rationale for every line: `../done.md` §3 (decisions), §4 (interface table), §5 (port
schedule).
