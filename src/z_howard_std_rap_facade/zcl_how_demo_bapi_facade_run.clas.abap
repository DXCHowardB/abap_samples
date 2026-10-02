"! <p class="shorttext synchronized">Posts one journal entry through ZI_HOW_DEMO_BAPI_FACADE</p>
"! Run it with F9 in ADT, the way a Fiori app or an API consumer would use the facade:
"! create, then commit. It posts a real document, so use a sandbox such as S4N.
"! The output says where a failure happened: in the precheck (authorization or
"! BAPI_ACC_DOCUMENT_CHECK) or in the save (BAPI_ACC_DOCUMENT_POST in adjust_numbers).
CLASS zcl_how_demo_bapi_facade_run DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
    " A company code whose chart of accounts has the facade's demo G/L accounts
    " (0061002000, 0021311000) and profit center YB600. Change it to fit your system.
    CONSTANTS company_code TYPE bukrs VALUE '1710'.
ENDCLASS.



CLASS zcl_how_demo_bapi_facade_run IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    MODIFY ENTITIES OF zi_how_demo_bapi_facade
      ENTITY BapiFacade
      CREATE FIELDS ( CompanyCode DocumentDate PostingDate AccountingDocumentType BonusRecipient )
      WITH VALUE #( ( %cid                   = 'FACADE_RUN_1'
                      CompanyCode            = company_code
                      DocumentDate           = sy-datum
                      PostingDate            = sy-datum
                      AccountingDocumentType = 'SA'
                      BonusRecipient         = 'FACADE-RUN' ) )
      MAPPED DATA(mapped)
      FAILED DATA(failed)
      REPORTED DATA(reported).

    IF failed IS NOT INITIAL.
      out->write( `The precheck rejected the entry:` ).
      LOOP AT reported-bapifacade INTO DATA(precheck_message).
        IF precheck_message-%msg IS BOUND.
          out->write( precheck_message-%msg->if_message~get_text( ) ).
        ENDIF.
      ENDLOOP.
      ROLLBACK ENTITIES.
      RETURN.
    ENDIF.

    " This class is the transaction owner, so it commits. COMMIT ENTITIES BEGIN
    " ... END is the variant in which the preliminary ID can be converted into
    " the final key: the number of the document the BAPI posted.
    COMMIT ENTITIES BEGIN
      RESPONSE OF zi_how_demo_bapi_facade
      FAILED DATA(commit_failed)
      REPORTED DATA(commit_reported).

    IF commit_failed IS INITIAL.
      LOOP AT mapped-bapifacade INTO DATA(new_entry).
        CONVERT KEY OF zi_how_demo_bapi_facade
          FROM new_entry-%pid
          TO DATA(document_key).
        out->write( |Posted document { document_key-AccountingDocument } in company code { document_key-CompanyCode }, fiscal year { document_key-FiscalYear }.| ).
      ENDLOOP.
    ELSE.
      out->write( `The posting failed in the save:` ).
      LOOP AT commit_reported-bapifacade INTO DATA(save_message).
        IF save_message-%msg IS BOUND.
          out->write( save_message-%msg->if_message~get_text( ) ).
        ENDIF.
      ENDLOOP.
    ENDIF.

    COMMIT ENTITIES END.

    " After a failure in the late save the transactional buffer still holds the
    " entry; roll it back before doing anything else in this session.
    IF commit_failed IS NOT INITIAL.
      ROLLBACK ENTITIES.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
