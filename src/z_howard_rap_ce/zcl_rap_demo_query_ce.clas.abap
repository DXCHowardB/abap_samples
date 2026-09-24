CLASS zcl_rap_demo_query_ce DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

    TYPES parent_records TYPE STANDARD TABLE OF zi_how_demo_rap_ce WITH EMPTY KEY.
    TYPES child_records  TYPE STANDARD TABLE OF zi_how_demo_rap_child_ce WITH EMPTY KEY.

    "! The records behind both custom entities. They stand in for a source
    "! that is not a database table, such as a REST API or a file: the case a
    "! custom entity exists for. Data in database tables belongs in a CDS view
    "! entity instead, where RAP pages, filters, sorts and applies access
    "! control without any code.
    "! <p>The behavior pool reads the same records, so the list and the object
    "! page always show the same data.</p>
    CLASS-METHODS demo_parents
      RETURNING VALUE(result) TYPE parent_records.

    CLASS-METHODS demo_children
      RETURNING VALUE(result) TYPE child_records.

  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF entity,
        parent TYPE string VALUE `ZI_HOW_DEMO_RAP_CE`,
        child  TYPE string VALUE `ZI_HOW_DEMO_RAP_CHILD_CE`,
      END OF entity.

    METHODS is_display_granted
      RETURNING VALUE(result) TYPE abap_bool.
ENDCLASS.



CLASS zcl_rap_demo_query_ce IMPLEMENTATION.

  METHOD if_rap_query_provider~select.
    " Answer only what the request asks for (the rows, the total count, or
    " both) and apply its filter, sort and paging inside the SELECT, so no row
    " leaves this method that the client did not ask for.
    DATA(sql_filter) = io_request->get_filter( )->get_as_sql_string( ).

    DATA(sort_elements) = io_request->get_sort_elements( ).
    DATA(requested_order) = concat_lines_of(
      table = VALUE string_table(
                FOR sort_element IN sort_elements
                ( |{ sort_element-element_name } { COND string( WHEN sort_element-descending = abap_true THEN `DESCENDING` ELSE `ASCENDING` ) }| ) )
      sep   = `, ` ).

    " A page size of 0 or less means the client asked for no paging, and
    " UP TO 0 ROWS reads every row.
    DATA(page_size) = io_request->get_paging( )->get_page_size( ).
    DATA(top)  = COND i( WHEN page_size > 0 THEN page_size ELSE 0 ).
    DATA(skip) = CONV i( io_request->get_paging( )->get_offset( ) ).

    " Custom entities bypass CDS access control, so the check happens here.
    " Unauthorized users get what a DCL would give them: no rows.
    DATA(display_granted) = is_display_granted( ).

    TRY.
        CASE io_request->get_entity_id( ).
          WHEN entity-parent.
            DATA(parents) = COND parent_records( WHEN display_granted = abap_true THEN demo_parents( ) ).
            " Without a requested sort, order by the key so paging stays stable.
            DATA(parent_order) = COND string( WHEN requested_order IS INITIAL THEN `PARENTKEY, ITEMNUMBER`
                                              ELSE requested_order ).

            IF io_request->is_total_numb_of_rec_requested( ) = abap_true.
              SELECT COUNT(*) FROM @parents AS parent
                WHERE (sql_filter)
                INTO @DATA(parent_count).
              io_response->set_total_number_of_records( parent_count ).
            ENDIF.

            IF io_request->is_data_requested( ) = abap_true.
              SELECT * FROM @parents AS parent
                WHERE (sql_filter)
                ORDER BY (parent_order)
                INTO TABLE @DATA(parent_page)
                UP TO @top ROWS
                OFFSET @skip.
              io_response->set_data( parent_page ).
            ENDIF.

          WHEN entity-child.
            DATA(children) = COND child_records( WHEN display_granted = abap_true THEN demo_children( ) ).
            DATA(child_order) = COND string( WHEN requested_order IS INITIAL THEN `CHILDKEY`
                                             ELSE requested_order ).

            IF io_request->is_total_numb_of_rec_requested( ) = abap_true.
              SELECT COUNT(*) FROM @children AS child
                WHERE (sql_filter)
                INTO @DATA(child_count).
              io_response->set_total_number_of_records( child_count ).
            ENDIF.

            IF io_request->is_data_requested( ) = abap_true.
              SELECT * FROM @children AS child
                WHERE (sql_filter)
                ORDER BY (child_order)
                INTO TABLE @DATA(child_page)
                UP TO @top ROWS
                OFFSET @skip.
              io_response->set_data( child_page ).
            ENDIF.
        ENDCASE.

      CATCH cx_sy_dynamic_osql_error INTO DATA(sql_error).
        " Report a filter or sort that could not be applied, rather than
        " returning rows the client did not ask for.
        RAISE EXCEPTION NEW zcx_rap_demo_query( previous = sql_error ).
    ENDTRY.
  ENDMETHOD.


  METHOD demo_parents.
    result = VALUE #( ( parentKey = 'parentKey1' itemNumber = '0001' itemField1 = 'First demo record' )
                      ( parentKey = 'parentKey2' itemNumber = '0001' itemField1 = 'Second demo record' )
                      ( parentKey = 'parentKey3' itemNumber = '0001' itemField1 = 'Third demo record' ) ).
  ENDMETHOD.


  METHOD demo_children.
    result = VALUE #( ( childKey = 'ChildKey1' parentKey = 'parentKey1' itemNumber = '0001' childField1 = 'First child' )
                      ( childKey = 'ChildKey2' parentKey = 'parentKey1' itemNumber = '0001' childField1 = 'Second child' )
                      ( childKey = 'ChildKey3' parentKey = 'parentKey2' itemNumber = '0001' childField1 = 'Third child' ) ).
  ENDMETHOD.


  METHOD is_display_granted.
    AUTHORITY-CHECK OBJECT 'ZDXC_RAP'
      ID 'ACTVT' FIELD '03'.
    result = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

ENDCLASS.
