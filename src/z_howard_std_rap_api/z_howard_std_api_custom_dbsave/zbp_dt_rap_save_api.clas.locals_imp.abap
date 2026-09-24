"! Authorization checks for this business object, on authorization object ZDXC_RAP.
CLASS lcl_authorization DEFINITION FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF activity,
        create TYPE activ_auth VALUE '01',
        change TYPE activ_auth VALUE '02',
        delete TYPE activ_auth VALUE '06',
      END OF activity.

    CLASS-METHODS is_granted
      IMPORTING activity      TYPE activ_auth
      RETURNING VALUE(result) TYPE abap_bool.
ENDCLASS.

CLASS lcl_authorization IMPLEMENTATION.

  METHOD is_granted.
    AUTHORITY-CHECK OBJECT 'ZDXC_RAP'
      ID 'ACTVT' FIELD activity.
    result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

ENDCLASS.

CLASS LHC_ZR_DT_RAP_SAVE_API DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ZR_DT_RAP_SAVE_API
        RESULT result,
      validateUniqueSerialNumber FOR VALIDATE ON SAVE
            IMPORTING keys FOR ZR_DT_RAP_SAVE_API~validateUniqueSerialNumber.

          METHODS validateUniqueSerialNumber2 FOR VALIDATE ON SAVE
            IMPORTING keys FOR ZR_DT_RAP_SAVE_API~validateUniqueSerialNumber2.
ENDCLASS.

CLASS LHC_ZR_DT_RAP_SAVE_API IMPLEMENTATION.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
    " Global authorization answers "may this user do this at all?" before any
    " record is touched. Read access is governed by the access control (DCL).
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      result-%create = COND #( WHEN lcl_authorization=>is_granted( lcl_authorization=>activity-create ) = abap_true
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.

    IF requested_authorizations-%update = if_abap_behv=>mk-on.
      result-%update = COND #( WHEN lcl_authorization=>is_granted( lcl_authorization=>activity-change ) = abap_true
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.

    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      result-%delete = COND #( WHEN lcl_authorization=>is_granted( lcl_authorization=>activity-delete ) = abap_true
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.

    IF result-%create = if_abap_behv=>auth-unauthorized
       OR result-%update = if_abap_behv=>auth-unauthorized
       OR result-%delete = if_abap_behv=>auth-unauthorized.
      APPEND VALUE #( %msg    = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                       text     = 'You are not authorized for this operation.' )
                      %global = if_abap_behv=>mk-on )
        TO reported-zr_dt_rap_save_api.
    ENDIF.
  ENDMETHOD.

  METHOD validateUniqueSerialNumber.
    " Validations are mass-enabled: check every record being created, with one
    " SELECT for all of them, and catch a serial used twice in the same request.
    READ ENTITIES OF zr_dt_rap_save_api IN LOCAL MODE
         ENTITY zr_dt_rap_save_api
         FIELDS ( SerialNumber )
         WITH CORRESPONDING #( keys )
         RESULT DATA(new_records).

    IF new_records IS INITIAL.
      RETURN.
    ENDIF.

    SELECT FROM zdt_rap_save_api
      FIELDS serial_number
      FOR ALL ENTRIES IN @new_records
      WHERE serial_number = @new_records-SerialNumber
      INTO TABLE @DATA(existing_serials).

    LOOP AT new_records INTO DATA(new_record).
      DATA(uses_in_request) = REDUCE i( INIT n = 0
                                        FOR other IN new_records WHERE ( SerialNumber = new_record-SerialNumber )
                                        NEXT n = n + 1 ).

      IF line_exists( existing_serials[ serial_number = new_record-SerialNumber ] )
         OR uses_in_request > 1.
        APPEND VALUE #( %tky = new_record-%tky ) TO failed-zr_dt_rap_save_api.

        APPEND VALUE #( %tky                  = new_record-%tky
                        %msg                  = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                                       text     = |Serial number { new_record-SerialNumber } already exists.| )
                        %element-SerialNumber = if_abap_behv=>mk-on )
          TO reported-zr_dt_rap_save_api.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateUniqueSerialNumber2.
  ENDMETHOD.

ENDCLASS.
