CLASS lhc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_how_demo_facade RESULT result.

    METHODS validateCompanyCodeAuth FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_how_demo_facade~validateCompanyCodeAuth.
ENDCLASS.

CLASS lhc_ZI_HOW_DEMO_FACADE IMPLEMENTATION.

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
    READ ENTITIES OF zi_how_demo_facade IN LOCAL MODE
      ENTITY zi_how_demo_facade
      FIELDS ( CompanyCode )
      WITH CORRESPONDING #( keys )
      RESULT DATA(journal_entries).

    LOOP AT journal_entries INTO DATA(journal_entry).
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' FIELD journal_entry-CompanyCode
        ID 'ACTVT' FIELD '01'.
      IF sy-subrc <> 0.
        APPEND VALUE #( %tky = journal_entry-%tky ) TO failed-zi_how_demo_facade.
        APPEND VALUE #( %tky                 = journal_entry-%tky
                        %msg                 = new_message_with_text(
                                                 severity = if_abap_behv_message=>severity-error
                                                 text     = |No authorization to post in company code { journal_entry-CompanyCode }.| )
                        %element-CompanyCode = if_abap_behv=>mk-on )
          TO reported-zi_how_demo_facade.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

*CLASS lsc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_saver.
CLASS lsc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_saver_failed.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_FACADE IMPLEMENTATION.

  METHOD adjust_numbers.

    READ ENTITIES OF zi_how_demo_facade
      ENTITY zi_how_demo_facade
      ALL FIELDS WITH VALUE #( FOR demo_facade IN mapped-zi_how_demo_facade ( %pky = demo_facade-%pre ) )
      RESULT DATA(demo_facades).

    LOOP AT mapped-zi_how_demo_facade REFERENCE INTO DATA(demo_item).

      DATA(record_from_buffer) = VALUE #( demo_facades[ KEY pid COMPONENTS %pid = demo_item->%pid
                                                                           %key = demo_item->%tmp ] ).
      "For this sample we are calling BAPI_ACC_DOCUMENT_POST
      "But in real sample you may call any other BAPI/Class/RFC to trigger eg. posting documents
      "Triggering workflow or any other Standard SAP functionality.
*      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
*        EXPORTING
*          documentheader    =
**          customercpd       =
**          contractheader    =
**        IMPORTING
**          obj_type          =
**          obj_key           =
**          obj_sys           =
*        TABLES
*          accountgl         =
**          accountreceivable =
**          accountpayable    =
**          accounttax        =
*          currencyamount    =
**          criteria          =
**          valuefield        =
**          extension1        =
*          return            =
**          paymentcard       =
**          contractitem      =
**          extension2        =
**          realestate        =
**          accountwt         =
*        .
    ENDLOOP.
  ENDMETHOD.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
