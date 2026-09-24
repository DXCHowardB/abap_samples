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

CLASS lhc_zr_dt_std_basic DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zr_dt_std_basic RESULT result.
ENDCLASS.

CLASS lhc_zr_dt_std_basic IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Global authorization answers "may this user do this at all?" before any
    " record is touched. Read access is governed by the access control (DCL).
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      result-%create = COND #( WHEN lcl_authorization=>is_granted( lcl_authorization=>activity-create ) = abap_true
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
    ENDIF.

    " Edit opens a draft of an existing record, so it needs the same
    " authorization as update.
    IF requested_authorizations-%update = if_abap_behv=>mk-on
       OR requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
      result-%update = COND #( WHEN lcl_authorization=>is_granted( lcl_authorization=>activity-change ) = abap_true
                               THEN if_abap_behv=>auth-allowed
                               ELSE if_abap_behv=>auth-unauthorized ).
      result-%action-Edit = result-%update.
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
        TO reported-zr_dt_std_basic.
    ENDIF.
  ENDMETHOD.

ENDCLASS.
