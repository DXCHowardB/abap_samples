CLASS lhc_zi_how_demo_rap_child_ce DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR ZI_HOW_DEMO_RAP_CHILD_CE RESULT result.

    METHODS childAction1 FOR MODIFY
      IMPORTING keys FOR ACTION ZI_HOW_DEMO_RAP_CHILD_CE~childAction1 RESULT result.

    METHODS childAction2 FOR MODIFY
      IMPORTING keys FOR ACTION ZI_HOW_DEMO_RAP_CHILD_CE~childAction2 RESULT result.

ENDCLASS.

CLASS lhc_zi_how_demo_rap_child_ce IMPLEMENTATION.

  METHOD get_instance_authorizations.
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

CLASS lhc_Zi_How_Demo_Rap_Ce DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Zi_How_Demo_Rap_Ce RESULT result.

ENDCLASS.

CLASS lhc_Zi_How_Demo_Rap_Ce IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_RAP_CE DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS adjust_numbers REDEFINITION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZI_HOW_DEMO_RAP_CE IMPLEMENTATION.

  METHOD adjust_numbers.
  ENDMETHOD.

  METHOD save_modified.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
