# Servers, PC and provider time source — GUI configuration

The devices below are configured through **Desktop / Services**, not the CLI. Each section gives
the exact tab, the field values and what the device must show afterwards.

| Device | Address | Mask | Gateway | DNS | VLAN |
|---|---|---|---|---|---|
| G04-SRV-INFRA | 172.27.8.130 | 255.255.255.240 | 172.27.8.129 | 172.27.8.130 | 90 |
| G04-SRV-GEST | 172.27.8.131 | 255.255.255.240 | 172.27.8.129 | 172.27.8.130 | 90 |
| G04-NTP-EXT | 198.51.100.123 | 255.255.255.248 | 198.51.100.121 | — | provider |
| G04-PC-IT | DHCP (first lease .111) | /27 | 172.27.8.97 | 172.27.8.130 | 99 |

Cabling: SRV-INFRA on SW-ADM4 Fa0/15, SRV-GEST on Fa0/16, PC-IT on SW-ADM5 Fa0/1,
NTP-EXT on ISP G0/0.

---

## 1. G04-SRV-INFRA — DHCP + DNS (172.27.8.130)

### 1.1 Static address
Desktop → IP Configuration → Static:
`172.27.8.130` / `255.255.255.240` / gateway `172.27.8.129` / DNS `172.27.8.130`.

### 1.2 DHCP — ten pools, all DNS pointing at itself
Services → DHCP → **On**. For each row: fill, click **Add**, then confirm it appears in the pool
list. Pool name `serverPool` is pre-set — edit it instead of leaving a duplicate.

| Pool | Default Gateway | DNS Server | Start IP | Subnet Mask | Max Users |
|---|---|---|---|---|---|
| V10 | 172.27.8.1 | 172.27.8.130 | 172.27.8.2 | 255.255.255.192 | 61 |
| V20 | 172.27.8.65 | 172.27.8.130 | 172.27.8.66 | 255.255.255.224 | 29 |
| V99 | 172.27.8.97 | 172.27.8.130 | 172.27.8.111 | 255.255.255.224 | 16 |
| V30 | 172.27.9.1 | 172.27.8.130 | 172.27.9.2 | 255.255.255.192 | 61 |
| V40 | 172.27.9.65 | 172.27.8.130 | 172.27.9.66 | 255.255.255.224 | 29 |
| V50 | 172.27.10.65 | 172.27.8.130 | 172.27.10.66 | 255.255.255.224 | 29 |
| V60 | 172.27.10.1 | 172.27.8.130 | 172.27.10.2 | 255.255.255.192 | 61 |
| V70 | 172.27.11.33 | 172.27.8.130 | 172.27.11.34 | 255.255.255.224 | 29 |
| V80 | 172.27.11.1 | 172.27.8.130 | 172.27.11.2 | 255.255.255.224 | 29 |

VLAN 90 has no pool — both servers are static. Nine pools is correct; the tenth VLAN is the
server VLAN. No pool exists on any router (§4.1).

### 1.3 DNS — zone `pharmanova.dz`
Services → DNS → **On**, Name `pharmanova.dz`, then add A records (name without the zone suffix):

| Name | Type | Address |
|---|---|---|
| r-adm | A Record | 172.27.8.97 |
| r-rd | A Record | 172.27.9.97 |
| r-prod | A Record | 172.27.10.97 |
| r-ent | A Record | 172.27.11.65 |
| sw-adm1 | A Record | 172.27.8.98 |
| sw-adm2 | A Record | 172.27.8.99 |
| sw-adm3 | A Record | 172.27.8.100 |
| sw-adm4 | A Record | 172.27.8.101 |
| sw-adm5 | A Record | 172.27.8.102 |
| srv-infra | A Record | 172.27.8.130 |
| srv-gest | A Record | 172.27.8.131 |

### 1.4 What must work
* PC-IT requests DHCP and receives `172.27.8.111` or higher, gateway `.97`, DNS `.130`.
* `nslookup srv-gest.pharmanova.dz` from PC-IT returns `172.27.8.131`.
* A warehouse host (V5) obtains a lease through `ip helper-address` on R-ENT.

---

## 2. G04-SRV-GEST — Syslog + SNMP manager + backup NTP (172.27.8.131)

### 2.1 Static address
`172.27.8.131` / `255.255.255.240` / gateway `172.27.8.129` / DNS `172.27.8.130`.

### 2.2 Syslog receiver
Services → SYSLOG → **On**. This is the target of `logging 172.27.8.131` on every device.
After P2, the panel must show lines from at least three devices with the same date and
millisecond timestamps (Q5).

### 2.3 NTP — fallback reference
Services → NTP → **On**, set the clock to the same value as NTP-EXT. Every device lists
`ntp server 172.27.8.131` second, so a dead R-ADM still leaves time on the wire.

Packet Tracer's server NTP service has no upstream-client field, so its stratum is **not
asserted** (D6). If the build exposes an upstream server field, point it at `198.51.100.123`; on
real IOS the command is `ntp server 198.51.100.123` and the box becomes stratum 2.

### 2.4 SNMP manager (MIB Browser)
Desktop → MIB Browser. Address `172.27.8.97` (or any device), community = the RO string,
version **v2c**, then GET:

| Object | OID | Expected |
|---|---|---|
| sysName | 1.3.6.1.2.1.1.5.0 | `G04-R-ADM` (or the polled device) |
| sysUpTime | 1.3.6.1.2.1.1.3.0 | a growing value in hundredths of a second |
| ifOperStatus | 1.3.6.1.2.1.2.2.1.8 | `1` = up for the polled interface |

Port note for Q6/Q9: SNMP GET is **UDP 161 in both directions**; 162 is traps only. No SET is
performed — the community is read-only (D8).

---

## 3. G04-NTP-EXT — provider reference clock

Desktop → IP Configuration → `198.51.100.123` / `255.255.255.248` / gateway `198.51.100.121`.
Services → NTP → **On**, set the date and time to the lab date. This is stratum 1; R-ADM becomes
stratum 2 and every other device stratum 3.

---

## 4. G04-PC-IT — the administration workstation (VLAN 99)

Desktop → IP Configuration → **DHCP**. Expected lease: `172.27.8.111`, mask
`255.255.255.224`, gateway `172.27.8.97`, DNS `172.27.8.130`.

Tests from the Command Prompt:

| Command | Expected |
|---|---|
| `ping 172.27.8.97` | replies (own gateway) |
| `ping 172.27.8.130` and `.131` | replies |
| `nslookup srv-gest.pharmanova.dz` | 172.27.8.131 |
| `ssh -l admin 172.27.8.97` | password prompt, then `G04-R-ADM#` |
| `telnet 172.27.8.97` | refused — VTY accepts SSH only |
| `ping 172.27.9.97` | replies through OSPF once the merge is done |

`ssh` and `telnet` exist in PT's PC Command Prompt; both are used in the V6 capture.

---

## 5. Credentials

Everything above logs in with the `admin` account from `.secrets.local` (`<ADMIN>`), never with
the enable secret typed at the console. The enable secret is needed only after `enable`.
