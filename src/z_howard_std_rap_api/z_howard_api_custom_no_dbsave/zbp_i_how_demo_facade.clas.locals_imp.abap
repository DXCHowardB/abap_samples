CLASS lhc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_how_demo_facade RESULT result.

    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE zi_how_demo_facade.
ENDCLASS.

CLASS lhc_ZI_HOW_DEMO_FACADE IMPLEMENTATION.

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
    " RAP allows authorization checks here, but not in a validation on save or
    " in the saver methods. Add the BAPI's check or test mode to this loop and
    " map its RETURN to failed and reported, as ZBP_I_HOW_DEMO_BAPI_FACADE does.
    LOOP AT entities INTO DATA(entity).
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'BUKRS' FIELD entity-CompanyCode
        ID 'ACTVT' FIELD '01'.
      IF sy-subrc <> 0.
        APPEND VALUE #( %cid        = entity-%cid
                        %create     = if_abap_behv=>mk-on
                        %fail-cause = if_abap_behv=>cause-unauthorized )
          TO failed-zi_how_demo_facade.
        APPEND VALUE #( %cid                 = entity-%cid
                        %msg                 = new_message_with_text(
                                                 severity = if_abap_behv_message=>severity-error
                                                 text     = |No authorization to post in company code { entity-CompanyCode }.| )
                        %element-CompanyCode = if_abap_behv=>mk-on )
          TO reported-zi_how_demo_facade.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

" The saver inherits from cl_abap_behavior_saver_failed so adjust_numbers can
" report a failed BAPI call through failed and reported.
CLASS lsc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_saver_failed.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_FACADE IMPLEMENTATION.

  METHOD adjust_numbers.

    READ ENTITIES OF zi_how_demo_facade IN LOCAL MODE
      ENTITY zi_how_demo_facade
      ALL FIELDS WITH VALUE #( FOR demo_facade IN mapped-zi_how_demo_facade ( %pky = demo_facade-%pre ) )
      RESULT DATA(demo_facades).

    LOOP AT mapped-zi_how_demo_facade REFERENCE INTO DATA(demo_item).

      DATA(record_from_buffer) = VALUE #( demo_facades[ KEY pid COMPONENTS %pid = demo_item->%pid
                                                                           %key = demo_item->%tmp ] ).
      "This template does not post anything yet, so a create fails in the save
      "until you add the call and set the final keys. Call the BAPI or standard
      "function module here, directly: no wrapper class, no RFC destination (the
      "save phase allows no RFC) and no COMMIT WORK or BAPI_TRANSACTION_COMMIT.
      "Map its RETURN to failed and reported, then set demo_item's key fields.
      "ZBP_I_HOW_DEMO_BAPI_FACADE shows the complete pattern with BAPI_ACC_DOCUMENT_POST.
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
