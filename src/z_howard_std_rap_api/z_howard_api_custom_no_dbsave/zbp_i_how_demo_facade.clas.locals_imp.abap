CLASS lhc_ZI_HOW_DEMO_FACADE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_how_demo_facade RESULT result.

ENDCLASS.

CLASS lhc_ZI_HOW_DEMO_FACADE IMPLEMENTATION.

  METHOD get_instance_authorizations.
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
