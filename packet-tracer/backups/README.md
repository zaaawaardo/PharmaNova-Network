# `packet-tracer/backups/` — dated copies of the master

**What this folder is.** A safety net for `../G04_Subject14.pkt`. The master is a binary: a bad
edit cannot be reviewed in a diff, so the rule is "copy first, edit second".

## Convention

```sh
cp G04_Subject14.pkt backups/G04_Subject14_2026-12-16.pkt
```

Date in ISO order so the listing sorts chronologically. One copy per editing session is enough;
delete copies older than the submission once everything is verified.

## When to take one

* before opening the master for any change;
* before a demo where a device will be reloaded or shut down;
* before the final save that will be submitted.

## Restoring

Close the current project in Packet Tracer, then **File → Open** the dated copy and save it back
under the master name. Do not try to repair a damaged canvas by hand.

Nothing here is secret — the file itself contains the configuration, which is why the folder is
tracked and why the `.pkt` must never contain a clear-text key beyond the lab values already in
`.secrets.local`.
