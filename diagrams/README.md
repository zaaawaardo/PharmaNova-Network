# Diagrams

Two drawings, deliberately separate — the brief asks for physical **and** logical, not one drawing
with everything on it (§5 item 3).

| File | Shows | Used in |
|---|---|---|
| `physical.png` (`physical.dot`) | devices, models, modules, interfaces, cable types, addresses per link | report §architecture |
| `logical.png` (`logical.dot`) | VLANs, subnets, gateways, free addresses, OSPF domain, edge route | report §addressing, video part 3 |

Regenerate after any change:

```sh
cd diagrams
dot -Tpng -Gdpi=140 physical.dot -o physical.png
dot -Tpng -Gdpi=140 logical.dot  -o logical.png
```

Graphviz is the source of truth: never edit the PNG by hand.

## What the physical drawing proves

* five 2911 routers, four with a HWIC-2T, and which serial end is the clock (DCE on ISP and on
  R-PROD);
* five 2960-24TT per building, 20 campus-wide, matching the 20 management addresses;
* every cable type: cross-over on the routed triangle, straight on trunks and access ports,
  serial on the two PPP links, cross-over to the provider time source;
* the management SVIs (`.98`–`.102`, `.66`–`.70`) printed on each switch block.

## What the logical drawing proves

* each VLAN with its subnet, gateway, device count and free addresses — the same numbers as
  `addressing/ip-addressing.md`, so the report cannot drift from the configuration;
* OSPF area 0 on the three triangle links and the warehouse serial link, MD5 key id 1;
* the provider `/30` outside OSPF, with the default route only on R-ADM;
* the management-VLAN decision D1, drawn instead of hidden in prose.

## V1 — the diagram rebuilt from CDP

V1 does not grade these files: it grades `show cdp neighbors detail` output. Capture it on all
five routers after the merge and confirm:

| From | Must see (design) | Must **not** see |
|---|---|---|
| R-ADM | R-RD, R-PROD, SW-ADM1 | ISP, PC-IT |
| R-RD | R-ADM, R-PROD, SW-RD1 | any host |
| R-PROD | R-RD, R-ADM, R-ENT, SW-PROD1 | hosts |
| R-ENT | R-PROD, SW-ENT1 | hosts |
| ISP | nothing | R-ADM, NTP-EXT |

If CDP shows a host, an access port still has CDP enabled. If it shows ISP on the R-ADM serial
line, `no cdp enable` is missing on `S0/0/0`.
