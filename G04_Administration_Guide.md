# G04 · Subject 14 · Administration part, step by step

> **SUPERSEDED on 2026-12-13.** This draft was written before the addressing and interface
> tables were finalised. It is kept for reference only. Use, in this order:
> `DESIGN-DECISIONS.md` → `addressing/` → `configurations/` (rendered by `tools/render-configs.sh`).
> Concrete differences that would break the build if this file were pasted as-is:
> the VLAN 99 DHCP pool now starts at `.111` (not `.101`), `line vty 0 4` replaces `0 15`,
> `logging trap informational` replaces `debugging`, five ADM switches carry `.98`–`.102`,
> and VLAN 99 reaches remote buildings through local management sub-interfaces (D1).

Replace every `<...>` with your own value:

| Placeholder | Meaning |
|---|---|
| `<ENABLE>` | enable secret |
| `<ADMIN>` | password of user `admin` |
| `<RO>` | SNMP read-only string |
| `<KEY>` | OSPF MD5 key (give it to the other 3 privately) |

The commands have not been tested in your Packet Tracer version. If one is rejected, note the exact error.

---

## Step 0 — Ask the group first
- [ ] **VLAN 99:** one subnet on R-ADM cannot reach switches behind other routers. Does each building get its own management subnet?
- [ ] Collect from the others: VLAN 30–80 subnets and gateways, switch management IPs, router port choices.

## Step 1 — Devices
| Qty | Device | Names |
|---|---|---|
| 5 | Router 2911 | G04-R-ADM, G04-R-RD, G04-R-PROD, G04-R-ENT, G04-ISP |
| 1 | Switch 2960 | G04-SW-ADM |
| 3 | Server | G04-SRV-INFRA, G04-SRV-GEST, G04-NTP-EXT |
| 1 | PC | G04-PC-IT |

On **R-ADM, ISP, R-PROD, R-ENT**: Physical tab → power off → drag in **HWIC-2T** → power on.

## Step 2 — Cables
| Cable | From | To |
|---|---|---|
| Straight | R-ADM G0/0 | SW-ADM G0/1 |
| Cross-over | R-ADM G0/1 | R-RD G0/1 |
| Cross-over | R-ADM G0/2 | R-PROD G0/2 |
| Cross-over | R-RD G0/2 | R-PROD G0/1 |
| Serial DCE (click ISP first) | ISP S0/0/0 | R-ADM S0/0/0 |
| Serial DCE (click R-PROD first) | R-PROD S0/0/0 | R-ENT S0/0/0 |
| Cross-over | ISP G0/0 | NTP-EXT |
| Straight | SW-ADM Fa0/21 | SRV-INFRA |
| Straight | SW-ADM Fa0/22 | SRV-GEST |
| Straight | SW-ADM Fa0/24 | PC-IT |

Red dots on router links are normal until configured. Save as `G04_Subject14.pkt`.

## Step 3 — ISP and NTP-EXT
Router → CLI tab. If asked about the setup dialog, type `no`.

```
enable
configure terminal
hostname G04-ISP
interface s0/0/0
 ip address 198.51.100.65 255.255.255.252
 clock rate 64000
 no shutdown
interface g0/0
 ip address 198.51.100.121 255.255.255.248
 no shutdown
end
copy running-config startup-config
```

**NTP-EXT:** Desktop → IP Configuration: `198.51.100.123`, mask `255.255.255.248`, gateway `198.51.100.121`. Services → NTP → On, check the date and time.

## Step 4 — R-ADM
Paste block A:

```
enable
configure terminal
hostname G04-R-ADM
no ip domain-lookup
ip domain-name pharmanova.dz
enable secret <ENABLE>
service password-encryption
username admin privilege 15 secret <ADMIN>
banner motd #G04 PharmaNova - Authorised access only#
```

Then run this **alone** and answer `1024`:

```
crypto key generate rsa
```

Paste block B:

```
ip ssh version 2
access-list 10 permit 172.27.8.96 0.0.0.31
line con 0
 login local
 exec-timeout 5 0
line vty 0 15
 login local
 transport input ssh
 access-class 10 in
 exec-timeout 5 0
interface g0/0
 no shutdown
interface g0/0.10
 encapsulation dot1q 10
 ip address 172.27.8.1 255.255.255.192
 ip helper-address 172.27.8.130
interface g0/0.20
 encapsulation dot1q 20
 ip address 172.27.8.65 255.255.255.224
 ip helper-address 172.27.8.130
interface g0/0.90
 encapsulation dot1q 90
 ip address 172.27.8.129 255.255.255.240
interface g0/0.99
 encapsulation dot1q 99
 ip address 172.27.8.97 255.255.255.224
 ip helper-address 172.27.8.130
interface g0/1
 ip address 172.27.11.129 255.255.255.252
 ip ospf message-digest-key 1 md5 <KEY>
 no shutdown
interface g0/2
 ip address 172.27.11.138 255.255.255.252
 ip ospf message-digest-key 1 md5 <KEY>
 no shutdown
interface s0/0/0
 ip address 198.51.100.66 255.255.255.252
 no cdp enable
 no shutdown
exit
ip route 0.0.0.0 0.0.0.0 198.51.100.65
router ospf 1
 router-id 1.1.1.1
 area 0 authentication message-digest
 network 172.27.8.0 0.0.0.255 area 0
 network 172.27.11.128 0.0.0.3 area 0
 network 172.27.11.136 0.0.0.3 area 0
 passive-interface g0/0.10
 passive-interface g0/0.20
 passive-interface g0/0.90
 passive-interface g0/0.99
exit
service timestamps log datetime msec
service timestamps debug datetime msec
ntp server 198.51.100.123
snmp-server community <RO> RO
logging host 172.27.8.131
logging trap debugging
end
copy running-config startup-config
```

## Step 5 — SW-ADM
Paste block A:

```
enable
configure terminal
hostname G04-SW-ADM
ip domain-name pharmanova.dz
enable secret <ENABLE>
service password-encryption
username admin privilege 15 secret <ADMIN>
banner motd #G04 PharmaNova - Authorised access only#
```

Run alone, answer `1024`:

```
crypto key generate rsa
```

Paste block B:

```
ip ssh version 2
vlan 10
vlan 20
vlan 90
vlan 99
exit
interface range fa0/1-10
 switchport mode access
 switchport access vlan 10
 no cdp enable
interface range fa0/11-15
 switchport mode access
 switchport access vlan 20
 no cdp enable
interface range fa0/21-22
 switchport mode access
 switchport access vlan 90
 no cdp enable
interface fa0/24
 switchport mode access
 switchport access vlan 99
 no cdp enable
interface g0/1
 switchport mode trunk
interface vlan 99
 ip address 172.27.8.98 255.255.255.224
 no shutdown
exit
ip default-gateway 172.27.8.97
access-list 10 permit 172.27.8.96 0.0.0.31
line con 0
 login local
 exec-timeout 5 0
line vty 0 15
 login local
 transport input ssh
 access-class 10 in
 exec-timeout 5 0
exit
service timestamps log datetime msec
service timestamps debug datetime msec
ntp server 172.27.8.97
ntp server 172.27.8.131
snmp-server community <RO> RO
logging host 172.27.8.131
logging trap debugging
end
copy running-config startup-config
```

## Step 6 — Servers and PC
Both servers: mask `255.255.255.240`, gateway `172.27.8.129`, DNS `172.27.8.130`.

### SRV-INFRA (`172.27.8.130`)
Services → DHCP → On. Fill each pool and click **Add**. DNS server is `172.27.8.130` in all pools.

| Pool | Gateway | Start IP | Mask | Max |
|---|---|---|---|---|
| V10 | 172.27.8.1 | 172.27.8.2 | 255.255.255.192 | 61 |
| V20 | 172.27.8.65 | 172.27.8.66 | 255.255.255.224 | 29 |
| V99 | 172.27.8.97 | 172.27.8.101 | 255.255.255.224 | 26 |
| V30 to V80 | from teammates | | | |

Servers stay static. Services → DNS → On, add A records:

| Name | Address |
|---|---|
| r-adm.pharmanova.dz | 172.27.8.97 |
| sw-adm.pharmanova.dz | 172.27.8.98 |
| srv-infra.pharmanova.dz | 172.27.8.130 |
| srv-gest.pharmanova.dz | 172.27.8.131 |

### SRV-GEST (`172.27.8.131`)
Services → SYSLOG → On. Services → NTP → On, same date and time as NTP-EXT (this is the backup NTP).

### PC-IT
Desktop → IP Configuration → DHCP. It should get `172.27.8.101` or higher.

## Step 7 — Check your building
| From | Command | Expected |
|---|---|---|
| PC-IT | `ping 172.27.8.97` | replies |
| PC-IT | `ping 172.27.8.130` and `.131` | replies (first may time out) |
| PC-IT | `nslookup srv-gest.pharmanova.dz` | 172.27.8.131 |
| R-ADM | `ping 198.51.100.123` | replies |
| SW-ADM | `show vlan brief` | ports in the right VLANs |

If something fails, check in this order: cable → `show ip interface brief` → VLAN/trunk → IP and mask → gateway.

## Step 8 — Merge the other three sheets
1. Save a dated copy first: `G04_Subject14_14Dec.pkt`.
2. Add their switches and hosts.
3. Paste each sheet into the right device. Check that `vlan` and `no shutdown` lines are there.
4. Run `crypto key generate rsa` on each device.
5. Add their DHCP pools and DNS records.
6. `copy running-config startup-config` on every device.
7. Write a fix list: problem, owner, date. Faults in other buildings go back to their owner.

## Step 9 — Screenshots
Show the device prompt, command and output together. Wait a few minutes for NTP.

| File | What to capture |
|---|---|
| `G04_ADM_V2_01.png` | R-ADM: `show ntp status` then `show clock` (synchronised, stratum 2) |
| `G04_ADM_V3_01.png` | SRV-GEST → Desktop → MIB Browser: address `172.27.8.97`, community `<RO>`, v2c. GET sysName and sysUpTime |
| `G04_ADM_V4_01.png` | R-ADM: `show ip ospf neighbor` (2 FULL) and `show ip ospf interface g0/1` |
| `G04_ADM_V6_01.png` | PC-IT: `ssh -l admin 172.27.8.97` works, `telnet 172.27.8.97` refused |

For the "no clear-text secret" proof, capture the top part of `show running-config`. Keep the OSPF key lines out of the picture. The SNMP string is readable in the config, so do not claim that everything is hidden.

## Step 10 — Your report page
Edit into your own words and only keep what your tests confirm.

**The building.** The administration site has 92 devices in four VLANs (10, 20, 90, 99). It hosts the two servers and connects the campus to the provider through R-ADM.

**Decisions.** The server VLAN needs 13 addresses (10 devices, 20 % growth, gateway), so a /28 with 14 usable addresses is enough. Network management uses VLAN 99, separate from users. The default route to the provider is not advertised into OSPF, because the other devices do not need to reach it: they take their time from R-ADM.

**Proof.** The four screenshots, with one caption each.

**What fails here.** DHCP, DNS, NTP and monitoring are central. If this building stops, new leases and name resolution fail and monitoring is lost. Existing leases keep working until they expire.

## Step 11 — Your 2-minute clip
| Time | Say |
|---|---|
| 0:00–0:15 | "I am Mohamed Abd Elhak. I handle Administration, the building with the services." |
| 0:15–1:10 | VLSM sizes, the management VLAN, the provider route kept out of OSPF |
| 1:10–1:45 | Show stratum 2, one SNMP GET, two FULL neighbours |
| 1:45–2:00 | "If this building stops, DHCP, DNS, time and monitoring stop for the campus." |

## Step 12 — Your questions
**Q1. Why a separate management VLAN?** It keeps device addresses apart from users. If switches were managed from a user VLAN, any user PC could reach the login, scan the switches or try passwords, and a broadcast problem among users could cut management. A VLAN alone does not filter, so access list 10 limits SSH to VLAN 99. *Evidence:* `show vlan brief`, SSH from PC-IT, refusal from a user PC.

**Q4. NTP stratum.** Stratum is the distance from the reference clock. In our lab NTP-EXT is 1, R-ADM is 2 and the other devices are 3. Using R-ADM gives one internal time source, only one device talks to the provider, and devices stay consistent with each other if the provider link fails. *Evidence:* `show ntp status` on R-ADM and on a switch.

**Q10. Administration policy.** Local `admin` account, `enable secret`, `service password-encryption`, SSH v2 only from VLAN 99, banner, 5-minute timeout, configurations saved. To prove it to an auditor, show the running and startup configs of every device, `show ip ssh`, and a refused Telnet. Limits: type 7 encryption is reversible, and SNMP v2c strings stay readable. *Evidence:* V6.

**Q11. Automation (Ansible).** An inventory lists the 10 devices in groups. Idempotence means running a playbook again changes only what differs. Configs can be backed up on a schedule and compared.

```
[routers]
G04-R-ADM  ansible_host=172.27.8.97
G04-R-RD   ansible_host=<ip>
G04-R-PROD ansible_host=<ip>
G04-R-ENT  ansible_host=<ip>

[switches]
G04-SW-ADM ansible_host=172.27.8.98
# add the other switches
```

## Step 13 — Submit (Wed 16)
- [ ] Every device saved
- [ ] Close and reopen the `.pkt`, then retest
- [ ] Read the four report pages
- [ ] Watch the whole video: 5 to 10 minutes, MP4, at least 1280×720
- [ ] Report PDF includes Q1 to Q12
- [ ] OSPF key appears nowhere in the report or video
- [ ] Submit the three files through the Google Form:
  `G04_Subject14_Report.pdf`, `G04_Subject14.pkt`, `G04_Subject14_Video.mp4`
