# Administration — report page

Owner: **Mohamed Abd Elhak** · building: Administration, Rouiba campus · 92 managed addresses
campus-wide, 77 inside the Administration block (D12).

---

## 1. The building

The Administration site is the campus services building: management, quality assurance, IT and the
server room, plus the edge to the provider. It holds three user/service VLANs and the campus
management VLAN — 44 addresses for management and administration, 18 for quality assurance,
10 for the servers, and the device-management addresses. The two real servers live here:
**SRV-INFRA** (DNS and the only DHCP server, `172.27.8.130`) and **SRV-GEST** (Syslog, SNMP
manager, backup time, `172.27.8.131`). Five 2960-24TT switches carry 73 access ports so the
building's 72 wired devices fit with growth; the 2960 count is five per building, twenty campus
wide.

Because both servers sit in one VLAN, every other VLAN on the campus routes to VLAN 90 for a
lease and a name. That single sentence explains why this building is the campus single point of
failure and why its own link to the provider matters: R-ADM is the only device that talks to the
reference clock.

## 2. Decisions

**VLSM, computed, not copied.** The sizing rule `ceil((hosts + other) × 1.20) + 1 gateway` gives
54 addresses for VLAN 10, 23 for VLAN 20, 25 for VLAN 99 and 13 for VLAN 90. The longest prefix
that fits each is `/26`, `/27`, `/27`, `/28`. VLAN 90 ends with exactly one spare address: a
`/29` cannot hold ten servers plus a gateway, and a `/27` would have burned seventeen addresses
that a production VLAN needed. That single line is the argument against FLSM.

**One management VLAN, honestly implemented.** VLAN 99 is `172.27.8.96/27`, gateway `.97` on
R-ADM, sized on the brief's twenty-switch count. It carries the five Administration switch SVIs
(`.98`–`.102`) and PC-IT. The other three buildings each need a **local management instance** —
`172.27.9.96/28`, `172.27.10.96/28`, `172.27.11.64/28` — because the campus links are routed, not
switched: a switch behind R-RD cannot ARP for a gateway in `172.27.8.96/27` across a routed
serial or cross-over link. The alternative, giving every router an address in the same `/27`,
makes R-ADM hold a connected route for addresses that sit behind another router and blackholes
management traffic. The intent of the brief — control plane separated from users, one ACL per
management subnet, fixed addresses for SNMP/NTP/Syslog — is preserved; the cost is three extra
gateways and three ACL lines, documented rather than hidden.

**The provider route stays out of OSPF.** R-ADM alone owns `ip route 0.0.0.0/0 198.51.100.65`
and does not redistribute it. The other devices need the provider only as their time reference
and reach it through R-ADM. Advertising the default would make R-ADM the transit for traffic it
was never sized for, and would make a provider failure look like a campus routing failure.

**Centralised DHCP with relay.** No pool exists on any router. Every LAN sub-interface has
`ip helper-address 172.27.8.130`; the switch SVIs are static because a switch cannot be a DHCP
client for its management address and the server may be down.

**Time hierarchy.** NTP-EXT is stratum 1; R-ADM is stratum 2 and is the campus reference; every
other device is stratum 3 with `172.27.8.97` primary and `172.27.8.131` second. SRV-GEST is the
fallback source with its clock aligned to the provider; Packet Tracer's server NTP service has no
upstream-client field, so no stratum is claimed for it and the real-IOS equivalent is documented.

## 3. Proof

| File | What it shows | One-line caption |
|---|---|---|
| `screenshots/G04_ADM_V2_01.png` | `show ntp status` + `show clock` on R-ADM, `show ntp status` on a switch | R-ADM is stratum 2, the switch stratum 3 — one offset for the campus |
| `screenshots/G04_ADM_V3_01.png` | MIB Browser from SRV-GEST: sysName, sysUpTime, ifOperStatus | read-only SNMP GET, UDP 161, answered by router and switch |
| `screenshots/G04_ADM_V4_01.png` | `show ip ospf neighbor` + `show ip ospf interface G0/1` | two FULL adjacencies on the edge, MD5 key id 1 active |
| `screenshots/G04_ADM_V6_01.png` | SSH from PC-IT works, Telnet refused, `show running-config` hashes | SSH v2 only, no clear-text secret in the configuration |

## 4. What fails here

DHCP, DNS, NTP and monitoring are central. If this building stops:

* **new** leases fail campus-wide within the lease renewal window — existing leases keep working
  until they expire, which is why the failure looks gradual;
* name resolution for `pharmanova.dz` fails everywhere;
* the campus loses its time reference: devices keep their last offset, then drift and log
  "Clock is unsynchronized", so the audit timeline breaks;
* SNMP polling and Syslog stop, so the next failure is invisible.

The warehouse is worse off than the campus: it has no second path at all, so its link failure can
only be detected — by `ifOperStatus` polling and by the Syslog lines with millisecond stamps —
never routed around.

---

## 5. Questions I lead

### Q1 — Why a separate management VLAN?

So the control plane never shares a broadcast domain with users. Three consequences: SSH and SNMP
are filtered by one access list per management subnet (`access-list 10`), so no user PC reaches a
device login; a broadcast storm or a spanning-tree event in a user VLAN cannot delay polling;
and a user VLAN that outgrows its prefix is renumbered without touching a single device address.
If the switches were managed from a user VLAN, any compromised workstation would sit on the same
segment as the logins, could scan the estate and brute-force it, management traffic would queue
behind user traffic, and an ACL could not distinguish an administrator from a user.
**Evidence:** `show vlan brief`, SSH from PC-IT, Telnet refused, `access-class 10` in the config.

### Q4 — NTP stratum

Stratum is the distance from the reference clock; each level adds one. In this prototype NTP-EXT
is 1, R-ADM is 2 (its client), and every other device is 3 (clients of R-ADM). All devices talking
to one internal reference means one offset, so Syslog lines from different devices can be ordered;
it also means only one device depends on the external link, so a provider failure is visible and
contained, and only one address has to be audited. SRV-GEST is listed second on every device as a
fallback source; Packet Tracer's server NTP service has no upstream-client field, so I do not
claim a stratum for it — on real IOS the same box would poll `198.51.100.123` and be a genuine
stratum-2 fallback. **Evidence:** `show ntp status` on R-ADM (stratum 2) and on a switch (3).

### Q10 — Administration policy

Local `admin` account with `privilege 15 secret`, `enable secret`, `service password-encryption`
for the remaining clear-text lines, SSH v2 with an RSA key, `transport input ssh` on every VTY,
`access-class 10 in` limiting management sources to the management subnets, MOTD banner, five
minute `exec-timeout`, and `copy running-config startup-config` as the last action on every
device. For an auditor: `show running-config` shows only hashes, `show ip ssh` shows version 2,
and a Telnet attempt is refused. The limits are stated, not hidden: `service password-encryption`
is type-7 obfuscation and reversible, and SNMP v2c sends the community in clear text — the real
protection is `secret` and read-only SNMP, not the obfuscation. RSA is 1024 bits because Packet
Tracer refuses larger keys on these platforms; the graded property is SSH v2.

### Q11 — Automation

An inventory with one line per device and group variables for the shared facts (domain, NTP
server, SNMP community reference, management gateway). Idempotence means the playbook converges
the device to the declared state and changes only what drifted, so a second run reports
`changed=0`. Configuration backup dumps `show running-config` per host into a repository, and
`diff` against the previous night is the drift report — which is exactly the "documentable from
the network itself" requirement, applied to configuration instead of topology.

```ini
[routers]
G04-R-ADM   ansible_host=172.27.8.97
G04-R-RD    ansible_host=172.27.9.97
G04-R-PROD  ansible_host=172.27.10.97
G04-R-ENT   ansible_host=172.27.11.65

[switches]
G04-SW-ADM1 ansible_host=172.27.8.98
G04-SW-ADM2 ansible_host=172.27.8.99
G04-SW-ADM3 ansible_host=172.27.8.100
G04-SW-ADM4 ansible_host=172.27.8.101
G04-SW-ADM5 ansible_host=172.27.8.102

[all:vars]
ansible_network_os=ios
ansible_connection=network_cli
ansible_user=admin
```

The inventory addresses are the management addresses of `addressing/ip-addressing.md` §3 — the
same list the monitoring poller uses, which is the point: one address per device, never a lease.

---

## 6. My rows in the V/P tables

| Id | Procedure | Expected | Obtained | Evidence |
|---|---|---|---|---|
| V2 | `show ntp status`, `show clock` on 4 routers + 20 switches | synchronized; R-ADM 2, others 3 | *to fill after build* | `G04_ADM_V2_01.png` |
| V3 | MIB Browser GET from SRV-GEST on router + every switch | sysName, sysUpTime, ifOperStatus answer | *to fill* | `G04_ADM_V3_01.png` |
| V4 | `show ip ospf neighbor`, `show ip ospf interface` | 8 FULL, MD5 active | *to fill* | `G04_ADM_V4_01.png` |
| V6 | SSH from VLAN 99, Telnet attempt, `show running-config` | SSH works, Telnet refused, no clear text | *to fill* | `G04_ADM_V6_01.png` |
| P2 | shut the warehouse serial link (run on the master) | ifOperStatus down + three Syslog lines in coherent order | *to fill* | screenshot from SRV-GEST |
| P3 | remove `ip default-gateway` on a production switch | NTP and monitoring lost, device still answers inside its subnet | *to fill* | switch + SRV-GEST |

`Obtained` stays empty until the command has actually been run — an invented row is the fastest
way to lose the criterion, and the teacher may re-run any of them live.

---

## 7. The deviation I must state aloud

The brief asks for one campus-wide management VLAN. The implemented design keeps one `/27` in
Administration and adds a local management instance per remote building, because the campus links
are routed. I present it as a design decision with its cost and its alternative, not as an
oversight, and the numbers in `addressing/ip-addressing.md` are the same ones the brief asks for.
