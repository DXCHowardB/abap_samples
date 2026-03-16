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
  ENDMETHOD.

  METHOD validateUniqueSerialNumber.
    IF keys IS INITIAL.
      RETURN.
    ENDIF.

    READ ENTITIES OF zr_dt_rap_save_api IN LOCAL MODE
         ENTITY zr_dt_rap_save_api
         FIELDS ( SerialNumber )
         WITH CORRESPONDING #( keys )
         RESULT DATA(serials).

    IF serials IS INITIAL.
      RETURN.
    ENDIF.

    " Running per line/to change to loop if will allow UI to create multiple
    FINAL(serial) = serials[ 1 ].

    " Get data from persistent data
    SELECT FROM zi_how_dmo_man_facade_01
      FIELDS SerialNumber,
             DefectNumber
      WHERE SerialNumber = @serial-SerialNumber
      INTO TABLE @DATA(demo_datas)
      UP TO 1 ROWS.

    IF demo_datas IS NOT INITIAL.
      APPEND VALUE #( %tky = serial-%tky ) TO failed-zr_dt_rap_save_api.

      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                    text     = |Duplicate Serial number { serial-SerialNumber }| )
                      %tky = serial-%tky ) TO reported-zr_dt_rap_save_api.
    ENDIF.
  ENDMETHOD.

  METHOD validateUniqueSerialNumber2.
  ENDMETHOD.

ENDCLASS.
