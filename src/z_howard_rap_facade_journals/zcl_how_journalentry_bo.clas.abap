CLASS zcl_how_journalentry_bo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES:
      if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_how_journalentry_bo IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA journal_entries TYPE TABLE FOR ACTION IMPORT I_JournalEntryTP~post.
    DATA journal_entry   LIKE LINE OF journal_entries.
    DATA gl_item         LIKE LINE OF journal_entry-%param-_glitems.

    TRY.
        " %cid is character-like; a byte-like X16 UUID cannot go through to_upper( ).
        DATA(cid) = CONV abp_behv_cid( cl_system_uuid=>create_uuid_c32_static( ) ).
      CATCH cx_uuid_error.
        ASSERT 1 = 0.
    ENDTRY.

    journal_entry-%param-CompanyCode         = '1710'.
    journal_entry-%param-DocumentReferenceID = 'BKFF'.

    " sample data
    " Below test and display to console and sample coding
    APPEND VALUE #(
        %cid   = cid
        %param = VALUE #( companycode                  = '1710'
                          documentreferenceid          = 'BKFF'
                          createdbyuser                = sy-uname
                          businesstransactiontype      = 'RFBU'
                          accountingdocumenttype       = 'WL'
                          documentdate                 = sy-datlo
                          postingdate                  = sy-datlo
                          accountingdocumentheadertext = 'BO Object Sample'
                          _glitems                     = VALUE #( profitcenter = 'US10_TGY1'
                                                                  ( glaccountlineitem = '001'
                                                                    glaccount         = '13600000'
                                                                    " costcenter = 'US10_TGY1'
                                                                    _currencyamount   = VALUE #(
                                                                        ( CurrencyRole           = '00'
                                                                          JournalEntryItemAmount = '-100.55'
                                                                          Currency               = 'USD' ) ) )

                                                                  ( glaccountlineitem = '002'
                                                                    glaccount         = '51600000'
                                                                    costcenter        = 'US10_TGY1'
                                                                    _currencyamount   = VALUE #(
                                                                        ( CurrencyRole           = '00'
                                                                          JournalEntryItemAmount = '100.55'
                                                                          Currency               = 'USD' ) ) ) ) ) )
           TO journal_entries.

    READ ENTITIES OF I_JournalEntryTP
         ENTITY journalentry
         EXECUTE validate FROM CORRESPONDING #( journal_entries )
         RESULT DATA(validate_result)
         FAILED DATA(validate_failed)
         REPORTED DATA(validate_reported).

    IF validate_failed IS NOT INITIAL.
      "* Get errors and write in log
      LOOP AT validate_reported-JournalEntry REFERENCE INTO DATA(validate_error).
        out->write( validate_error->%msg->if_message~get_text( ) ).
      ENDLOOP.
      RETURN.
    ENDIF.

    MODIFY ENTITIES OF I_JournalEntryTP
           ENTITY JournalEntry
           EXECUTE Post
           FROM journal_entries
           FAILED DATA(failed_journals)
           REPORTED DATA(reported_journals)
           MAPPED DATA(mapped_journals).

    IF failed_journals IS NOT INITIAL.
      LOOP AT reported_journals-JournalEntry REFERENCE INTO DATA(journal_error).
        "* Get errors and write in log
        out->write( journal_error->%msg->if_message~get_text( ) ).
      ENDLOOP.
      " Discard what the failed request left in the transactional buffer.
      ROLLBACK ENTITIES.
      RETURN.
    ENDIF.

    " This class is the transaction owner, so it commits. Inside a behavior pool
    " you never commit: RAP does it at the end of the LUW. COMMIT ENTITIES BEGIN
    " ... END is the variant in which the preliminary %pid can be converted into
    " the final key, which is the number of the posted document.
    COMMIT ENTITIES BEGIN
      RESPONSE OF I_JournalEntryTP
      FAILED DATA(commit_failed)
      REPORTED DATA(commit_reported).

    IF commit_failed IS INITIAL.
      LOOP AT mapped_journals-JournalEntry INTO DATA(mapped_journal).
        CONVERT KEY OF I_JournalEntryTP
          FROM mapped_journal-%pid
          TO DATA(journal_key).
        out->write( |Posted journal entry { journal_key-AccountingDocument } in company code { journal_key-CompanyCode }, fiscal year { journal_key-FiscalYear }.| ).
      ENDLOOP.
    ELSE.
      LOOP AT commit_reported-JournalEntry REFERENCE INTO DATA(commit_error).
        IF commit_error->%msg IS BOUND.
          out->write( commit_error->%msg->if_message~get_text( ) ).
        ENDIF.
      ENDLOOP.
    ENDIF.

    COMMIT ENTITIES END.

    " After a failure in the save the transactional buffer still holds the entry.
    IF commit_failed IS NOT INITIAL.
      ROLLBACK ENTITIES.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
