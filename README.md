# abap_samples
ABAP RAP sample repo + business objects

## Status

| Version | What changed |
|---|---|
| `mvp-2026-03` (tag) | The original MVP samples. |
| Increment 1 | Paging, filtering, sorting and counting in the custom-entity query. Authorization for every business object. Access controls for the CDS views. |

Increment 1 has not been activated in a system yet. Pull it into a sandbox with abapGit and activate it before you rely on it.

The samples target ABAP Platform 2022 and later (`strict ( 2 )`). Late numbering in managed business objects, which the journal-entry facades use, needs release 7.57 or later.

## Authorization

- **`ZDXC_RAP`** is a new authorization object with one field, `ACTVT` (01 create, 02 change, 03 display, 06 delete). It protects the samples built on custom tables and the custom-entity query. To try them, give your user a PFCG role that includes `ZDXC_RAP`.
- **The journal-entry facades** use SAP's `F_BKPF_BUK` (company code). Global authorization checks whether a user may post at all. A validation checks the actual company code before the posting runs.
- **Every CDS view with business data has an access control.** Custom entities bypass access controls, so the query provider checks display authorization itself and returns no rows to users without it.

## Known gaps

These are scheduled for later increments. Don't copy them into real code.

- The facades don't check the BAPI's `RETURN` table, and their G/L accounts, profit center and amounts are hard-coded.
- The unmanaged business object has empty `lock`, `save`, `adjust_numbers`, `cba_Child` and read-by-association methods, and its actions don't fill `result`.
- The save-API validation checks only the first record, and against another view (`zi_how_dmo_man_facade_01`).
- `zbp_i_how_demo_rap_ce` is an unused behavior pool left over from an earlier version.
