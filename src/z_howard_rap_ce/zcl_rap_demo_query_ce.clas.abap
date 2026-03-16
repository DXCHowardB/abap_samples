CLASS zcl_rap_demo_query_ce DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_rap_demo_query_ce IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    IF NOT io_request->is_data_requested( ).
      RETURN.
    ENDIF.

    TRY.
        " get and add filters
        DATA(filters) = io_request->get_filter( )->get_as_ranges( ). " get_filter_conditions( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option). " TODO: variable is assigned but never used (ABAP cleaner)
    ENDTRY.

    DATA(top) = io_request->get_paging( )->get_page_size( ).
    DATA(skip) = io_request->get_paging( )->get_offset( ).
    DATA(fields) = io_request->get_requested_elements( ).
    DATA(sort) = io_request->get_sort_elements( ).

    DATA(entity) = io_request->get_entity_id( ).
    CASE io_request->get_entity_id( ).
      WHEN 'ZI_HOW_DEMO_RAP_CE'.
        DATA parent_dummy_data TYPE STANDARD TABLE OF Zi_How_Demo_Rap_Ce.
        parent_dummy_data = VALUE #( parentKey  = 'parentKey1'
                                     itemField1 = 'test'
                                     ( itemNumber = '001' )
                                     ).

        io_response->set_total_number_of_records( lines( parent_dummy_data ) ).
        io_response->set_data( parent_dummy_data ). " Set the retrieved data

      WHEN 'ZI_HOW_DEMO_RAP_CHILD_CE'.
        DATA child_dummy_data TYPE STANDARD TABLE OF zi_how_demo_rap_child_ce.
        child_dummy_data = VALUE #( parentKey  = 'parentKey1'
                                    itemNumber = '001'
                                    ( childKey = 'ChildKey1' )
                                    ( childKey = 'ChildKey2' ) ).

        io_response->set_total_number_of_records( lines( child_dummy_data ) ).
        io_response->set_data( child_dummy_data ). " Set the retrieved data
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
