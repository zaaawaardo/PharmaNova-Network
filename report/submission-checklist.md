# Submission checklist — Wednesday 16 December, form closes 17 December

Three deliverables, one submission, by the group leader through the Google Form. No e-mail, no
USB stick, no chat.

## 1. `G04_Subject14.pkt`

- [ ] opens on a clean Packet Tracer 8.x of the frozen build
- [ ] every device named `G04-…`, banner carries G04 and PharmaNova
- [ ] `show ip ospf neighbor` → 8 FULL entries (ADM 2, RD 2, PROD 3, ENT 1)
- [ ] `show ip ospf interface` → message-digest enabled on every triangle interface and the serial
- [ ] warehouse serial link up, PPP, CHAP authenticated, lease obtained by a warehouse host
- [ ] `show ntp status` synchronized everywhere, strata 2 / 3
- [ ] SNMP GET answers on every router and all 20 switches
- [ ] Syslog lines arriving at SRV-GEST with millisecond stamps
- [ ] SSH works from VLAN 99, Telnet refused on every device
- [ ] CDP on across infrastructure links, off on host ports and on the provider interface
- [ ] `copy running-config startup-config` was the last action on **every** device
- [ ] close and reopen the file, then re-run three checks (adjacency, NTP, SSH)
- [ ] copy to `packet-tracer/backups/G04_Subject14_<date>.pkt`

## 2. `G04_Subject14_Report.pdf`

- [ ] cover page: group 04, class group 3, members' full names
- [ ] task distribution table — four members, hours, what each owns
- [ ] client presentation, requirements study, constraint analysis
- [ ] architecture with at least one rejected alternative and the reason
- [ ] physical diagram and logical diagram, separate, readable
- [ ] IPv4 plan: network, prefix, dotted mask, first/last usable, broadcast, gateway, required,
      available, per subnet (§5 item 4)
- [ ] subnet calculation: growth, prefix choice, VLSM order, non-overlap check
- [ ] gateway and interface table for all five routers
- [ ] routing tables: planned **and** captured `show ip route`, at least two routers commented
      line by line
- [ ] configuration extracts, commented, with the secrets masked
- [ ] all V1–V6 and P1–P3 rows: procedure, expected, obtained, screenshot, gap explained
- [ ] Q1–Q12, each answered from the prototype, none omitted
- [ ] conclusion
- [ ] the OSPF key appears nowhere (search the PDF text)
- [ ] the PDF opens on a machine that is not the author's

## 3. `G04_Subject14_Video.mp4`

- [ ] 5:00–10:00, not 4:59, not 10:01
- [ ] MP4 H.264 video, AAC audio, ≥ 1280×720
- [ ] eight parts of §7.3 covered
- [ ] every member appears, introduces himself by first and last name, explains one technical part
- [ ] speaking time balanced
- [ ] live configuration shown in Packet Tracer, at least one failure triggered live
- [ ] no reading of the report, no slideshow of screenshots
- [ ] OSPF key never visible on screen

## 4. Hygiene before pressing submit

- [ ] `git status` clean, nothing secret staged:
      `git grep -n "PNA-G04" -- . ':!*.local'` returns nothing
- [ ] `.secrets.local` not in any commit: `git log --all -- .secrets.local` is empty
- [ ] `packet-tracer/generated/` not committed
- [ ] the three files named exactly as above
- [ ] one member downloads all three from the form after submission and opens them

## 5. Group-level gaps still open on 13 December

| Item | Owner | State |
|---|---|---|
| R-RD / R-PROD / R-ENT configurations | R&D, Production, Warehouse members | not received |
| Their 15 switch management SVIs and local VLANs | same | not received |
| Their DHCP pools added to SRV-INFRA (V30–V80) | Mohamed, on merge | pending |
| P1 (OSPF key change on R-RD) | R&D member, run on the master | pending |
| P2 (cut the warehouse link) | Warehouse member, capture on SRV-GEST | pending |
| P3 (remove a production switch default gateway) | Production member | pending |
| Video editing and the 2-minute slot | all four | pending |
| Report assembly and PDF export | group leader | pending |
