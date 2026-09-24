"! Authorization checks shared by both entities of this business object.
CLASS lcl_authorization DEFINITION FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    CONSTANTS:
      BEGIN OF activity,
        change TYPE activ_auth VALUE '02',
      END OF activity.

    "! Checks authorization object ZDXC_RAP. This demo source has no field that
    "! decides access per record. When yours does (a company code, a sales
    "! organization), pass that value and check it for each instance.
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

CLASS lhc_Zi_How_Demo_Rap_Ce DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Zi_How_Demo_Rap_Ce RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ Zi_How_Demo_Rap_Ce RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Zi_How_Demo_Rap_Ce.

    METHODS rba_Child FOR READ
      IMPORTING keys_rba FOR READ Zi_How_Demo_Rap_Ce\_Child FULL result_requested RESULT result LINK association_links.

    METHODS cba_Child FOR MODIFY
      IMPORTING entities_cba FOR CREATE Zi_How_Demo_Rap_Ce\_Child.

ENDCLASS.

CLASS lhc_Zi_How_Demo_Rap_Ce IMPLEMENTATION.

  METHOD get_instance_authorizations.
    " Creating a child changes its parent, so it needs change authorization.
    IF requested_authorizations-%assoc-_Child <> if_abap_behv=>mk-on.
      RETURN.
    ENDIF.

    DATA(change_granted) = lcl_authorization=>is_granted( lcl_authorization=>activity-change ).

    LOOP AT keys INTO DATA(key).
      APPEND VALUE #( %tky          = key-%tky
                      %assoc-_Child = COND #( WHEN change_granted = abap_true
                                              THEN if_abap_behv=>auth-allowed
                                              ELSE if_abap_behv=>auth-unauthorized ) )
        TO result.

      IF change_granted = abap_false.
        APPEND VALUE #( %tky = key-%tky
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                      text     = 'You are not authorized to change this record.' ) )
          TO reported-zi_how_demo_rap_ce.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    " Read from the same records as the query provider, so the list and the
    " object page agree. Keys that do not exist are reported, not skipped.
    DATA(parents) = zcl_rap_demo_query_ce=>demo_parents( ).

    LOOP AT keys INTO DATA(key).
      READ TABLE parents INTO DATA(parent)
        WITH KEY parentkey  = key-parentKey
                 itemnumber = key-itemNumber.
      IF sy-subrc = 0.
        APPEND CORRESPONDING #( parent ) TO result.
      ELSE.
        APPEND VALUE #( %tky        = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-zi_how_demo_rap_ce.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD rba_Child.
  ENDMETHOD.

  METHOD cba_Child.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_ZI_HOW_DEMO_RAP_CHILD_CE DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_how_demo_rap_child_ce RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ zi_how_demo_rap_child_ce RESULT result.

    METHODS rba_Parent FOR READ
      IMPORTING keys_rba FOR READ zi_how_demo_rap_child_ce\_Parent FULL result_requested RESULT result LINK association_links.

    METHODS childAction1 FOR MODIFY
      IMPORTING keys FOR ACTION zi_how_demo_rap_child_ce~childAction1 RESULT result.

    METHODS childAction2 FOR MODIFY
      IMPORTING keys FOR ACTION zi_how_demo_rap_child_ce~childAction2 RESULT result.

ENDCLASS.

CLASS lhc_ZI_HOW_DEMO_RAP_CHILD_CE IMPLEMENTATION.

  METHOD get_instance_authorizations.
    " Both actions change the record, so both need change authorization.
    DATA(change_granted) = lcl_authorization=>is_granted( lcl_authorization=>activity-change ).

    LOOP AT keys INTO DATA(key).
      APPEND VALUE #( %tky                 = key-%tky
                      %action-childAction1 = COND #( WHEN change_granted = abap_true
                                                     THEN if_abap_behv=>auth-allowed
                                                     ELSE if_abap_behv=>auth-unauthorized )
                      %action-childAction2 = COND #( WHEN change_granted = abap_true
                                                     THEN if_abap_behv=>auth-allowed
                                                     ELSE if_abap_behv=>auth-unauthorized ) )
        TO result.

      IF change_granted = abap_false.
        APPEND VALUE #( %tky = key-%tky
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                      text     = 'You are not authorized to change this record.' ) )
          TO reported-zi_how_demo_rap_child_ce.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    DATA(children) = zcl_rap_demo_query_ce=>demo_children( ).

    LOOP AT keys INTO DATA(key).
      READ TABLE children INTO DATA(child)
        WITH KEY childkey = key-childKey.
      IF sy-subrc = 0.
        APPEND CORRESPONDING #( child ) TO result.
      ELSE.
        APPEND VALUE #( %tky        = key-%tky
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-zi_how_demo_rap_child_ce.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD rba_Parent.
  ENDMETHOD.

  METHOD childAction1.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    READ ENTITIES OF Zi_How_Demo_Rap_Ce IN LOCAL MODE
      ENTITY zi_how_demo_rap_child_ce
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(childs).

    IF childs IS INITIAL.
      RETURN.
    ENDIF.
  ENDMETHOD.

  METHOD childAction2.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    READ ENTITIES OF Zi_How_Demo_Rap_Ce IN LOCAL MODE
      ENTITY zi_how_demo_rap_child_ce
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(childs).

    IF childs IS INITIAL.
      RETURN.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_RAP_CE DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_RAP_CE IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD adjust_numbers.
  ENDMETHOD.

  METHOD save.
  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
