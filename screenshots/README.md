# `screenshots/` — the graded proofs

**What this folder is.** Where the V1–V6 and P1–P3 captures live. It is currently **empty**: no
proof has been taken yet. This is the last evidence layer between "the network is built" and "the
network is proven".

## Naming

```
G04_<part>_<test>_<nn>.png        e.g.  G04_ADM_V4_01.png
```

`<part>` is `ADM`, `RD`, `PROD`, `ENT`; `<test>` is `V1…V6` or `P1…P3`; `<nn>` is a two-digit
counter when a test needs several frames.

## The rule that decides whether a capture counts

**Prompt + command + output in the same picture.** A cropped output without the device prompt
proves nothing — the teacher may ask which device it came from and re-run it live.

## What must be captured, and where

| Test | Device | Commands / action |
|---|---|---|
| V1 | any router | `show cdp neighbors detail` — R-ADM must show R-RD, R-PROD, SW-ADM1; ISP must show nothing |
| V2 | R-ADM + one switch | `show ntp associations`, `show clock` — association up; PT 9 does not converge |
| V3 | SRV-GEST | Desktop → MIB Browser, v2c, GET `1.3.6.1.2.1.1.5.0`, `…1.3.0`, `…2.2.1.8` on a router, then a switch |
| V4 | any router | `show ip ospf neighbor` (2/2/3/1 FULL) and `show ip ospf interface <transit>` |
| V5 | one host per building | `ipconfig` — address in its subnet, gateway, DNS `.130` |
| V6 | PC-IT | `telnet 172.27.8.97` refused, then `ssh -l admin 172.27.8.97`, then `show ip ssh` |
| P1 | R-RD | shut the link to R-PROD (`172.27.11.132/30`), capture the neighbour loss and recovery |
| P2 | R-PROD / SRV-GEST | shut the warehouse serial link, capture three Syslog lines in order |
| P3 | a PROD switch | remove `ip default-gateway`, show remote management lost, local traffic still works, restore |

## Before you capture

* `ipconfig /renew` on every host you intend to photograph — leases are not stored in the `.pkt`.
* Never show a password, an OSPF key or an SNMP community. Use `show running-config | include …`
  filters, never a bare `show running-config`.
* Capture at a readable size; a 720p-or-better frame is required for the video anyway.

## After you capture

Drop the PNG here with the exact name above, add one caption line in the report, and fill the
`Obtained` cell from the screenshot — never from the expected column. Details and full command
lists: `../done.md` §11.1.
