# abap_samples
ABAP RAP sample repo + business objects

## Status

| Version | What changed |
|---|---|
| `mvp-2026-03` (tag) | The original MVP samples. |
| Increment 1 | Paging, filtering, sorting and counting in the custom-entity query. Authorization for every business object. Access controls for the CDS views. |
| Increment 1 fixes | Syntax fixes found by activating increment 1 in the S4N sandbox (SAP_BASIS 816): authorization additions in the unmanaged BDEF, the save-API validation, and the journal-entry console class. |
| Increment 2 | The two ways to post to an SAP business object, with their checks: the facades' precheck and `RETURN` handling, strict mode 1 for the facades, the journal-entry class's commit check and document number, and a class that posts one entry through the facade. |

Increment 1, with its fixes, was activated in the S4N sandbox (SAP_BASIS 816) on 24 Sep 2026. Every object compiled without syntax errors. Increment 2 has not been activated yet.

The samples target ABAP Platform 2022 and later (`strict ( 2 )`). The exceptions:

- The journal-entry facades use late numbering in a managed business object, which needs 7.57 or later.
- The journal-entry facades use strict mode 1 (`strict;`). The BAPI they call checks authorizations inside the save, and `strict ( 2 )` turns that into a runtime error. See "Two ways to post" below.
- The unmanaged custom-entity sample authorizes its create-by-association and its actions at operation level (`authorization : instance`), which needs 7.58 or later.

## Two ways to post to an SAP business object

| | Flavor 1: released RAP BO interface | Flavor 2: BAPI in the saver |
|---|---|---|
| When | The system has a released interface for the job, such as `I_JournalEntryTP`. Always the first choice. | No released interface covers the job. Standard ABAP only. |
| Sample | `ZCL_HOW_JOURNALENTRY_BO` (package `Z_HOWARD_RAP_FACADE_JOURNALS`) | `ZI_HOW_DEMO_BAPI_FACADE` (package `Z_HOWARD_STD_RAP_FACADE`) |
| Check before posting | The interface's own check: `EXECUTE validate` before `EXECUTE post`. | `create ( precheck )` runs the company-code authorization check and `BAPI_ACC_DOCUMENT_CHECK`, and maps the `RETURN` messages to `failed` and `reported`. |
| Posting | EML `EXECUTE post`. | `BAPI_ACC_DOCUMENT_POST`, called directly in the saver's `adjust_numbers`, because the document number is the BO's key (late numbering). A BO that keeps its own key would call its BAPI in `save_modified`. |
| Errors in the save | The consumer checks the `FAILED` and `REPORTED` of `COMMIT ENTITIES`. | The saver inherits from `cl_abap_behavior_saver_failed` and maps `RETURN` to `failed` and `reported`; it never ignores `RETURN` and never `ASSERT`s on it. |
| Commit | Only the transaction owner commits, with `COMMIT ENTITIES BEGIN ... END`, and reads the document number with `CONVERT KEY` in between. Inside a behavior pool, nothing commits. | RAP commits. No `COMMIT WORK`, no `BAPI_TRANSACTION_COMMIT`, and no `CALL FUNCTION ... DESTINATION`: RFC is not allowed in the save phase. |

The BAPI is called directly in each saver, with no wrapper class, to keep it simple and visible. In the facade, the precheck and `adjust_numbers` build the same document; keep the two mappings in step.

**ABAP for Cloud Development takes Flavor 1 only.** BAPIs and other unreleased function modules and classes can't be called there, and neither can a wrapper around one. Check that an API is released on your system before you use it. If no released API covers the job, the job can't be done in ABAP Cloud.

`ZI_HOW_DEMO_FACADE` (package `Z_HOWARD_API_CUSTOM_NO_DBSAVE`) is a template of Flavor 2 with the BAPI call left for you to fill in.

## Try the facade

`ZCL_HOW_DEMO_BAPI_FACADE_RUN` posts one journal entry through `ZI_HOW_DEMO_BAPI_FACADE`, the way a Fiori app or an API consumer would. Run it with F9 in ADT. It posts a real document, so use a sandbox.

1. Set its `company_code` constant to a company code whose chart of accounts has the facade's demo accounts (`0061002000`, `0021311000`) and profit center `YB600`.
2. Run it. The output says one of three things:
   - the posted document number;
   - the precheck rejected the entry, and why (authorization, or `BAPI_ACC_DOCUMENT_CHECK`);
   - the posting failed in the save, with the BAPI's messages.

## Authorization

- **`ZDXC_RAP`** is a new authorization object with one field, `ACTVT` (01 create, 02 change, 03 display, 06 delete). It protects the samples built on custom tables and the custom-entity query. To try them, give your user a PFCG role that includes `ZDXC_RAP`.
- **The journal-entry facades** use SAP's `F_BKPF_BUK` (company code). Global authorization checks whether a user may post at all. The precheck checks the actual company code before the entry reaches the transactional buffer. RAP doesn't allow authorization checks in a validation on save or in the saver methods, so the check is not in a validation.
- **The BAPI checks its own authorization objects** too: `BAPI_ACC_DOCUMENT_CHECK` in the precheck, and `BAPI_ACC_DOCUMENT_POST` in the save. Besides `F_BKPF_BUK`, expect objects such as `F_BKPF_KOA` (account type) and `F_BKPF_BLA` (document type), depending on the lines. Record them with the authorization trace (transaction `STAUTHTRACE`) while you run `ZCL_HOW_DEMO_BAPI_FACADE_RUN`, and add them to the role. SAP's RAP640 exercise 6 describes the same steps for a service binding.
- **Every CDS view with business data has an access control.** Custom entities bypass access controls, so the query provider checks display authorization itself and returns no rows to users without it.

## Known gaps

These are scheduled for later increments. Don't copy them into real code.

- The facade's G/L accounts, profit center, currency and amounts are fixed demo lines for the S4N sandbox. A real facade maps the lines from its own entities.
- The unmanaged business object has empty `lock`, `save`, `adjust_numbers`, `cba_Child` and read-by-association methods, and its actions don't fill `result`.
- `zbp_i_how_demo_rap_ce` is an unused behavior pool left over from an earlier version: the BDEF names `zbp_i_how_demo_rap_ce_unman` instead. Remove it once it has been reviewed.
