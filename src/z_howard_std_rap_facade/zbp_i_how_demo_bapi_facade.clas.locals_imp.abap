CLASS lhc_BapiFacade DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR BapiFacade RESULT result.

    METHODS validateCompanyCodeAuth FOR VALIDATE ON SAVE
      IMPORTING keys FOR BapiFacade~validateCompanyCodeAuth.
ENDCLASS.

CLASS lhc_BapiFacade IMPLEMENTATION.

  METHOD get_global_authorizations.
    " May this user post journal entries at all? A new entry has no company
    " code yet at this point; validateCompanyCodeAuth checks the actual one.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' DUMMY
        ID 'ACTVT' FIELD '01'.
      result-%create = COND #( WHEN sy-subrc = 0
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.
  ENDMETHOD.

  METHOD validateCompanyCodeAuth.
    " Runs before the point of no return, so a missing authorization stops the
    " save with a message instead of failing inside the posting.
    READ ENTITIES OF zi_how_demo_bapi_facade IN LOCAL MODE
      ENTITY BapiFacade
      FIELDS ( CompanyCode )
      WITH CORRESPONDING #( keys )
      RESULT DATA(journal_entries).

    LOOP AT journal_entries INTO DATA(journal_entry).
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' FIELD journal_entry-CompanyCode
        ID 'ACTVT' FIELD '01'.
      IF sy-subrc <> 0.
        APPEND VALUE #( %tky = journal_entry-%tky ) TO failed-bapifacade.
        APPEND VALUE #( %tky                 = journal_entry-%tky
                        %msg                 = new_message_with_text(
                                                 severity = if_abap_behv_message=>severity-error
                                                 text     = |No authorization to post in company code { journal_entry-CompanyCode }.| )
                        %element-CompanyCode = if_abap_behv=>mk-on )
          TO reported-bapifacade.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_BAPI_FACADE DEFINITION INHERITING FROM cl_abap_behavior_saver_failed.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_BAPI_FACADE IMPLEMENTATION.
  METHOD adjust_numbers.
    READ ENTITIES OF zi_how_demo_bapi_facade IN LOCAL MODE
         ENTITY BapiFacade
         ALL FIELDS WITH VALUE #( FOR demo_facade IN mapped-bapifacade
                                  ( %pky = demo_facade-%pre ) )
         RESULT DATA(demo_facades).

    LOOP AT mapped-bapifacade REFERENCE INTO DATA(demo_item).

      DATA(record_from_buffer) = VALUE #( demo_facades[ KEY pid COMPONENTS %pid = demo_item->%pid
                                                                           %key = demo_item->%tmp ] ).

      DATA bapi_document_header TYPE bapiache09.
      DATA document_key  TYPE awkey.
      DATA bapi_account_gl      TYPE STANDARD TABLE OF bapiacgl09.
      DATA bapi_currency_amt    TYPE STANDARD TABLE OF bapiaccr09.
      DATA bapi_return          TYPE STANDARD TABLE OF bapiret2.

      bapi_document_header = VALUE #( comp_code  = record_from_buffer-CompanyCode
                                      fisc_year  = record_from_buffer-FiscalYear
*                                      doc_date   = record_from_buffer-DocumentDate
*                                      pstng_date = record_from_buffer-PostingDate
                                      doc_date   = sy-datum
                                      pstng_date = sy-datum
                                      ref_doc_no = record_from_buffer-BonusRecipient
                                      doc_type   = record_from_buffer-AccountingDocumentType ).

      bapi_account_gl = VALUE #( comp_code = record_from_buffer-CompanyCode
*                                 ( gl_account = '0043100001'
                                 ( gl_account = '0061002000'
*                                   profit_ctr = 'AP90PC1'
                                   profit_ctr = 'YB600'
                                   itemno_acc = '001' )

*                                 ( gl_account = '0025100001'
                                 ( gl_account = '0021311000'
                                   profit_ctr = ''
                                   itemno_acc = '002' ) ).

      bapi_currency_amt = VALUE #( curr_type = '00'
                                   currency  = 'USD'
                                   ( itemno_acc = '001' amt_doccur = 10000  )
                                   ( itemno_acc = '002' amt_doccur = -10000  ) ).

      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING documentheader = bapi_document_header
*                  customercpd    =
*                  contractheader =
        IMPORTING
*                  obj_type       =
                  obj_key        = document_key
*                  obj_sys        =
        TABLES    accountgl      = bapi_account_gl
*                  accountreceivable =
*                  accountpayable =
*                  accounttax     =
                  currencyamount = bapi_currency_amt
*                  criteria       =
*                  valuefield     =
*                  extension1     =
                  return         = bapi_return.
*         paymentcard    =
*         contractitem   =
*         extension2     =
*         realestate     =
*         accountwt      =

      "If success filled in demo mapped
      TYPES:
      BEGIN OF ty_s_acc_doc_key,
        belnr TYPE belnr_d,
        bukrs TYPE bukrs,
        gjahr TYPE gjahr,
      END OF ty_s_acc_doc_key.

      DATA(doc_posted_key) = CONV ty_s_acc_doc_key( document_key ).

      demo_item->CompanyCode = doc_posted_key-bukrs.
      demo_item->FiscalYear = doc_posted_key-gjahr.
      demo_item->AccountingDocument = doc_posted_key-belnr.

    ENDLOOP.
  ENDMETHOD.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
