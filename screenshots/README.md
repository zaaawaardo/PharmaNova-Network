# Screenshots — the four Administration proofs

Naming is fixed by the part card: `G04_<part>_<test>_<nn>.png`, e.g. `G04_ADM_V4_01.png`.
Every capture must show **the device prompt, the command and its output in the same picture** —
a cropped output without the prompt proves nothing.

Nothing is captured until the network works. The commands and expected results are below so the
capture is a 30-second job, not an experiment.

---

## G04_ADM_V2_01.png — NTP synchronisation (V2)

Device: **G04-R-ADM**, CLI.

```
show ntp status
show clock
```

Expected:

```
Clock is synchronized, stratum 2, reference is 198.51.100.123
nominal freq is 250.0000 Hz, actual freq is 250.0000 Hz, precision is 2**10
...
*16:42:07.318 UTC Sun Dec 13 2026
```

Then one switch, to prove the hierarchy:

```
show ntp status        ->  stratum 3, reference 172.27.8.97
```

Caption: *R-ADM is stratum 2 as a client of the provider clock; every other device is stratum 3
and points at R-ADM, so one offset is applied to the whole campus.*

Wait a few minutes after configuration — PT's NTP needs simulation time to converge.

---

## G04_ADM_V3_01.png — SNMP GET (V3)

Device: **G04-SRV-GEST**, Desktop → MIB Browser.

| Field | Value |
|---|---|
| Address | 172.27.8.97 |
| Community | the RO string (never in the screenshot if it can be avoided) |
| Version | v2c |
| OID 1 | 1.3.6.1.2.1.1.5.0 → sysName = `G04-R-ADM` |
| OID 2 | 1.3.6.1.2.1.1.3.0 → sysUpTime, a growing value |
| OID 3 | 1.3.6.1.2.1.2.2.1.8 → ifOperStatus = 1 (up) |

A second GET against `172.27.8.98` (SW-ADM1) proves the switch is polled too.

Caption: *SRV-GEST polls the router and a switch read-only; GET is UDP 161, 162 is traps only.*

---

## G04_ADM_V4_01.png — authenticated OSPF (V4)

Device: **G04-R-ADM**, CLI.

```
show ip ospf neighbor
show ip ospf interface GigabitEthernet0/1
```

Expected:

```
Neighbor ID     Pri   State           Dead Time   Address         Interface
2.2.2.2           1   FULL/BDR        00:00:37    172.27.11.130   GigabitEthernet0/1
3.3.3.3           1   FULL/DR         00:00:33    172.27.11.137   GigabitEthernet0/2
...
Message digest authentication enabled
Youngest key id is 1
```

Two FULL entries on R-ADM; eight across the campus (ADM 2, RD 2, PROD 3, ENT 1).

Caption: *Two adjacencies on the campus edge, MD5 key id 1 active — no key, no adjacency.*

---

## G04_ADM_V6_01.png — administration policy (V6)

Device: **G04-PC-IT**, Command Prompt.

```
ssh -l admin 172.27.8.97
<password>
show ip ssh
exit
telnet 172.27.8.97
```

Expected: the SSH session reaches `G04-R-ADM#` and `show ip ssh` reports
`SSH Enabled - version 2.0`; the telnet attempt fails (`Connection refused` / `% Connection
refused by remote host`).

Second frame: **G04-R-ADM**, `show running-config | include secret|username|service password`.
The file must show `enable secret 5 $1$…` and `username admin privilege 15 secret 5 $1$…` — no
clear text. Keep the OSPF key lines **out of the frame** (`show running-config | include secret`
does not print them, but a full config capture does).

Caption: *SSH v2 from VLAN 99 works, Telnet is refused, and the configuration stores hashes only.
Note: `service password-encryption` is type 7 obfuscation, the real protection is `secret`.*

---

## File hygiene

| Rule | Why |
|---|---|
| PNG, readable at 1280×720 | the video requirement, and the PDF prints it |
| prompt + command + output visible | a cropped result can be staged |
| no OSPF key, no clear-text password | the key must appear nowhere |
| no invented rows | the teacher can break the network live |
| one caption per image | the report grades the explanation, not the picture |

Store the PNGs in this folder with the exact names and list them in
`report/administration-page.md` §Proof.
