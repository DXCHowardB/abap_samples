# abap_samples
ABAP RAP sample repo + business objects

## Status

| Version | What changed |
|---|---|
| `mvp-2026-03` (tag) | The original MVP samples. |
| Increment 1 | Paging, filtering, sorting and counting in the custom-entity query. Authorization for every business object. Access controls for the CDS views. |
| Increment 1 fixes | Syntax fixes found by activating increment 1 in the S4N sandbox (SAP_BASIS 816): authorization additions in the unmanaged BDEF, the save-API validation, and the journal-entry console class. |

Increment 1 is being activated in the S4N sandbox (SAP_BASIS 816). Until that finishes, treat any object not yet confirmed there as unverified.

The samples target ABAP Platform 2022 and later (`strict ( 2 )`). Two need newer releases:

- The journal-entry facades use late numbering in a managed business object, which needs 7.57 or later.
- The unmanaged custom-entity sample authorizes its create-by-association and its actions at operation level (`authorization : instance`), which needs 7.58 or later.

## Authorization

- **`ZDXC_RAP`** is a new authorization object with one field, `ACTVT` (01 create, 02 change, 03 display, 06 delete). It protects the samples built on custom tables and the custom-entity query. To try them, give your user a PFCG role that includes `ZDXC_RAP`.
- **The journal-entry facades** use SAP's `F_BKPF_BUK` (company code). Global authorization checks whether a user may post at all. A validation checks the actual company code before the posting runs.
- **Every CDS view with business data has an access control.** Custom entities bypass access controls, so the query provider checks display authorization itself and returns no rows to users without it.

## Known gaps

These are scheduled for later increments. Don't copy them into real code.

- The facades don't check the BAPI's `RETURN` table, and their G/L accounts, profit center and amounts are hard-coded.
- The unmanaged business object has empty `lock`, `save`, `adjust_numbers`, `cba_Child` and read-by-association methods, and its actions don't fill `result`.
- `zbp_i_how_demo_rap_ce` is an unused behavior pool left over from an earlier version. It does not compile (the BDEF names a different behavior pool, and it redefines `save_modified`, which an unmanaged BO does not have). Remove it once it has been reviewed.
