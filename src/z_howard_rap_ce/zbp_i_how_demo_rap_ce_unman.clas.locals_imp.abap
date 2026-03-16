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
  ENDMETHOD.

  METHOD read.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    "Dummy data for real implementation select from query provider or method/class
    "Goal is to make sure that READ ENTITY will work and have same key values as the ones in query provider class
    result = VALUE #( FOR key IN keys WHERE ( parentKey = 'parentKey1' ) "Make sure to have same value as query provider
                      parentKey  = 'parentKey1'
                      itemField1 = 'test'
                      ( itemNumber = '001' ) ).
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
  ENDMETHOD.

  METHOD read.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    "Dummy data for real implementation select from query provider or method/class
    "Goal is to make sure that READ ENTITY will work and have same key values as the ones in query provider class
    result = VALUE #( FOR key IN keys WHERE ( childKey = 'ChildKey1' ) "Make sure to have same value as query provider
                      parentKey  = 'parentKey1'
                                    itemNumber = '001'
                                    ( childKey = 'ChildKey1' ) ).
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
