# `tools/` — repository scripts

**What this folder is.** Small, dependency-free helpers. Nothing here touches the network by
itself; the scripts only read committed files and write to ignored folders.

| File | What it does |
|---|---|
| `render-configs.sh` | substitutes the secrets from `.secrets.local` into `../packet-tracer/generated/` |

## `render-configs.sh`

```sh
./tools/render-configs.sh
```

1. Locates the repository root from its own path, so it can be run from anywhere.
2. Refuses to run if `.secrets.local` is missing.
3. Sources `.secrets.local` and aborts if `ENABLE`, `ADMIN`, `RO` or `KEY` is unset (`CHAP` is
   optional).
4. Renders every `configurations/*.txt` with `sed`, replacing `<ENABLE>`, `<ADMIN>`, `<RO>`,
   `<KEY>`, `<CHAP>`.
5. Writes the result to `packet-tracer/generated/` with mode `700` on the directory.

Output is **git-ignored on purpose**. The committed templates must stay useless to a reader of the
public repository; the rendered copies are the only files that may contain real values.

### Verify a render

```sh
grep -c '<' packet-tracer/generated/*.txt     # 0 hits in every file = all placeholders replaced
```

A non-zero count means a placeholder name is missing from `.secrets.local` or misspelled in a
template.

## Rules for this folder

* POSIX `sh`, no Python, no external packages — it must run on any lab machine.
* Never write secrets anywhere except `packet-tracer/generated/`.
* Any new script must state in its header what it reads and what it writes.

Secrets and the render workflow: `../done.md` §6 and §14.1.
