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
    ELSE.
      "If working with local objects within ABAP environment.
      "You need to commit the entities to make the changes effective in the database.
      "If you are working with RAP objects, the commit is done automatically in the RAP LUW.
      COMMIT ENTITIES BEGIN
             RESPONSE OF I_JournalEntryTP
             FAILED DATA(commits_failed)
             REPORTED DATA(commits_reported).

      COMMIT ENTITIES END.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
