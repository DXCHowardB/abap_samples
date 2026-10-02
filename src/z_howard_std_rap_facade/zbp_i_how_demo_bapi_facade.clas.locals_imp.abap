CLASS lhc_BapiFacade DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR BapiFacade RESULT result.

    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE BapiFacade.
ENDCLASS.

CLASS lhc_BapiFacade IMPLEMENTATION.

  METHOD get_global_authorizations.
    " May this user post journal entries at all? A new entry has no company
    " code yet at this point; precheck_create checks the actual one.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' DUMMY
        ID 'ACTVT' FIELD '01'.
      result-%create = COND #( WHEN sy-subrc = 0
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.
  ENDMETHOD.

  METHOD precheck_create.
    " The precheck is where the posting is checked. RAP allows authorization
    " checks here, but not in a validation on save or in the saver methods, and
    " the accounting BAPIs check authorizations themselves. An entry rejected
    " here never reaches the transactional buffer.
    DATA document_header TYPE bapiache09.
    DATA gl_items        TYPE STANDARD TABLE OF bapiacgl09.
    DATA amounts         TYPE STANDARD TABLE OF bapiaccr09.
    DATA bapi_return     TYPE STANDARD TABLE OF bapiret2.
    DATA errors          TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.

    LOOP AT entities INTO DATA(entity).
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' FIELD entity-CompanyCode
        ID 'ACTVT' FIELD '01'.
      IF sy-subrc <> 0.
        APPEND VALUE #( %cid        = entity-%cid
                        %create     = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unauthorized )
          TO failed-bapifacade.
        APPEND VALUE #( %cid                 = entity-%cid
                        %msg                 = new_message_with_text(
                                                 severity = if_abap_behv_message=>severity-error
                                                 text     = |No authorization to post in company code { entity-CompanyCode }.| )
                        %element-CompanyCode = if_abap_behv=>mk-on )
          TO reported-bapifacade.
        CONTINUE.
      ENDIF.

      " The same document adjust_numbers posts: keep the two mappings in step.
      document_header = VALUE #( bus_act    = 'RFBU'
                                 username   = sy-uname
                                 comp_code  = entity-CompanyCode
                                 doc_date   = COND #( WHEN entity-DocumentDate IS INITIAL
                                                      THEN sy-datum ELSE entity-DocumentDate )
                                 pstng_date = COND #( WHEN entity-PostingDate IS INITIAL
                                                      THEN sy-datum ELSE entity-PostingDate )
                                 doc_type   = COND #( WHEN entity-AccountingDocumentType IS INITIAL
                                                      THEN 'SA' ELSE entity-AccountingDocumentType )
                                 ref_doc_no = entity-BonusRecipient ).

      " Demo lines for S4N: a fixed two-line G/L posting. A real facade maps
      " the lines from its own entities.
      gl_items = VALUE #( comp_code = entity-CompanyCode
                          ( itemno_acc = '001' gl_account = '0061002000' profit_ctr = 'YB600' )
                          ( itemno_acc = '002' gl_account = '0021311000' ) ).
      amounts = VALUE #( curr_type = '00'
                         currency  = 'USD'
                         ( itemno_acc = '001' amt_doccur = 10000 )
                         ( itemno_acc = '002' amt_doccur = -10000 ) ).

      CLEAR bapi_return.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING documentheader = document_header
        TABLES    accountgl      = gl_items
                  currencyamount = amounts
                  return         = bapi_return.

      errors = VALUE #( FOR bapi_message IN bapi_return WHERE ( type CA 'EAX' ) ( bapi_message ) ).
      IF errors IS NOT INITIAL.
        APPEND VALUE #( %cid        = entity-%cid
                        %create     = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-bapifacade.
        LOOP AT errors INTO DATA(error).
          APPEND VALUE #( %cid = entity-%cid
                          %msg = new_message( id       = error-id
                                              number   = error-number
                                              severity = if_abap_behv_message=>severity-error
                                              v1       = error-message_v1
                                              v2       = error-message_v2
                                              v3       = error-message_v3
                                              v4       = error-message_v4 ) )
            TO reported-bapifacade.
        ENDLOOP.
      ENDIF.

      " Warnings are shown, but don't stop the posting.
      LOOP AT bapi_return INTO DATA(warning) WHERE type = 'W'.
        APPEND VALUE #( %cid = entity-%cid
                        %msg = new_message( id       = warning-id
                                            number   = warning-number
                                            severity = if_abap_behv_message=>severity-warning
                                            v1       = warning-message_v1
                                            v2       = warning-message_v2
                                            v3       = warning-message_v3
                                            v4       = warning-message_v4 ) )
          TO reported-bapifacade.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

" The saver inherits from cl_abap_behavior_saver_failed so adjust_numbers can
" report a failed posting to the consumer through failed and reported, instead
" of ending in a short dump.
CLASS lsc_ZI_HOW_DEMO_BAPI_FACADE DEFINITION INHERITING FROM cl_abap_behavior_saver_failed.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_BAPI_FACADE IMPLEMENTATION.

  METHOD adjust_numbers.
    " The BAPI is called here, not in save_modified: with late numbering RAP
    " takes the final key from this method, and the key is the number of the
    " document the BAPI posts. No COMMIT WORK or BAPI_TRANSACTION_COMMIT: RAP
    " commits the whole LUW.
    TYPES:
      BEGIN OF ty_document_key,
        belnr TYPE belnr_d,
        bukrs TYPE bukrs,
        gjahr TYPE gjahr,
      END OF ty_document_key.

    DATA document_header TYPE bapiache09.
    DATA gl_items        TYPE STANDARD TABLE OF bapiacgl09.
    DATA amounts         TYPE STANDARD TABLE OF bapiaccr09.
    DATA bapi_return     TYPE STANDARD TABLE OF bapiret2.
    DATA errors          TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.
    DATA document_key    TYPE awkey.

    READ ENTITIES OF zi_how_demo_bapi_facade IN LOCAL MODE
         ENTITY BapiFacade
         ALL FIELDS WITH VALUE #( FOR mapped_entry IN mapped-bapifacade
                                  ( %pky = mapped_entry-%pre ) )
         RESULT DATA(journal_entries).

    LOOP AT mapped-bapifacade REFERENCE INTO DATA(new_entry).
      DATA(journal_entry) = journal_entries[ KEY pid COMPONENTS %pid = new_entry->%pid
                                                        %key = new_entry->%tmp ].

      " The same document precheck_create checked: keep the two mappings in step.
      document_header = VALUE #( bus_act    = 'RFBU'
                                 username   = sy-uname
                                 comp_code  = journal_entry-CompanyCode
                                 doc_date   = COND #( WHEN journal_entry-DocumentDate IS INITIAL
                                                      THEN sy-datum ELSE journal_entry-DocumentDate )
                                 pstng_date = COND #( WHEN journal_entry-PostingDate IS INITIAL
                                                      THEN sy-datum ELSE journal_entry-PostingDate )
                                 doc_type   = COND #( WHEN journal_entry-AccountingDocumentType IS INITIAL
                                                      THEN 'SA' ELSE journal_entry-AccountingDocumentType )
                                 ref_doc_no = journal_entry-BonusRecipient ).

      gl_items = VALUE #( comp_code = journal_entry-CompanyCode
                          ( itemno_acc = '001' gl_account = '0061002000' profit_ctr = 'YB600' )
                          ( itemno_acc = '002' gl_account = '0021311000' ) ).
      amounts = VALUE #( curr_type = '00'
                         currency  = 'USD'
                         ( itemno_acc = '001' amt_doccur = 10000 )
                         ( itemno_acc = '002' amt_doccur = -10000 ) ).

      CLEAR: bapi_return, document_key.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING documentheader = document_header
        IMPORTING obj_key        = document_key
        TABLES    accountgl      = gl_items
                  currencyamount = amounts
                  return         = bapi_return.

      errors = VALUE #( FOR bapi_message IN bapi_return WHERE ( type CA 'EAX' ) ( bapi_message ) ).
      IF errors IS NOT INITIAL.
        " Rare, because the precheck ran the same document through
        " BAPI_ACC_DOCUMENT_CHECK: a lock, or data that changed in between.
        " The instance is identified by its preliminary ID, as adjust_numbers
        " has not given it a final key.
        APPEND VALUE #( %pid        = new_entry->%pid
                        %key        = new_entry->%tmp
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-bapifacade.
        LOOP AT errors INTO DATA(error).
          APPEND VALUE #( %pid = new_entry->%pid
                          %key = new_entry->%tmp
                          %msg = new_message( id       = error-id
                                              number   = error-number
                                              severity = if_abap_behv_message=>severity-error
                                              v1       = error-message_v1
                                              v2       = error-message_v2
                                              v3       = error-message_v3
                                              v4       = error-message_v4 ) )
            TO reported-bapifacade.
        ENDLOOP.
        CONTINUE.
      ENDIF.

      " With no OBJ_TYPE in the header the BAPI posts as BKPFF, whose OBJ_KEY
      " is the document number, the company code and the fiscal year.
      DATA(posted) = CONV ty_document_key( document_key ).
      new_entry->AccountingDocument = posted-belnr.
      new_entry->CompanyCode        = posted-bukrs.
      new_entry->FiscalYear         = posted-gjahr.
    ENDLOOP.
  ENDMETHOD.

  METHOD save_modified.
    " Nothing to save: the posting happened in adjust_numbers, and the facade
    " keeps no data of its own.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
