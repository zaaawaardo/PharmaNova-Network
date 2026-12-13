# `diagrams/` — topology drawings

**What this folder is.** The two required drawings: one physical, one logical. They are kept
separate on purpose — the brief asks for physical **and** logical, not one picture with everything
on it.

## Files

| File | Shows | Used for |
|---|---|---|
| `physical.dot` → `physical.png` | devices, models, modules, interfaces, cable types, address per link, which serial end is DCE | report §architecture, video |
| `logical.dot` → `logical.png` | VLANs, subnets, gateways, free addresses, OSPF domain, the single edge route | report §addressing, video |

The `.dot` file is the **source of truth**. The `.png` is generated output.

## Regenerate

```sh
cd diagrams
dot -Tpng -Gdpi=140 physical.dot -o physical.png
dot -Tpng -Gdpi=140 logical.dot  -o logical.png
```

Requires Graphviz (`dot`). Never edit a PNG by hand — the next regeneration would erase the edit.
Change the `.dot`, regenerate, commit both.

## What the physical drawing proves

* five 2911 routers, four with a HWIC-2T, and which end of each serial link is the clock;
* five 2960-24TT per building, twenty campus-wide, matching the twenty management addresses;
* every cable type: cross-over on the routed triangle, straight on trunks and access ports,
  serial on the two PPP links, cross-over to the provider time source;
* the three management subnets beyond Administration, and where the provider stops.

## What the logical drawing proves

* the `172.27.8.0/22` block cut into four `/24`, one per site;
* the VLSM result per VLAN, with gateway and free addresses visible;
* the routed triangle and the single warehouse stub;
* that the default route exists only on R-ADM and is not redistributed.

Numbers in the drawings must match `../done.md` §2 and §4. If a drawing and the tables disagree,
the tables win; fix the `.dot`.
