CLASS /eacm/cl_fiscm_year_qry DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PRIVATE SECTION.
    CLASS-METHODS apply_paging
      IMPORTING io_request TYPE REF TO if_rap_query_request
      CHANGING  ct_years   TYPE /eacm/cl_fiscm_calculator=>tt_year.
ENDCLASS.

CLASS /eacm/cl_fiscm_year_qry IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA lt_name_ranges TYPE if_rap_query_filter=>tt_name_range_pairs.
    DATA lt_years       TYPE /eacm/cl_fiscm_calculator=>tt_year.

    TRY.
        lt_name_ranges = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_name_ranges.
    ENDTRY.

    DATA(ls_request) = /eacm/cl_fiscm_calculator=>request_from_ranges( lt_name_ranges ).
    DATA(lt_result) = /eacm/cl_fiscm_calculator=>calculate(
      EXPORTING
        is_request = ls_request
      IMPORTING
        et_years   = lt_years ).

    IF io_request->is_total_numb_of_rec_requested( ) = abap_true.
      io_response->set_total_number_of_records( lines( lt_years ) ).
    ENDIF.

    IF io_request->is_data_requested( ) = abap_true.
      apply_paging(
        EXPORTING
          io_request = io_request
        CHANGING
          ct_years   = lt_years ).

      io_response->set_data( lt_years ).
    ENDIF.
  ENDMETHOD.

  METHOD apply_paging.
    DATA(lo_paging) = io_request->get_paging( ).
    DATA(lv_offset) = CONV i( lo_paging->get_offset( ) ).
    DATA(lv_page_size) = CONV i( lo_paging->get_page_size( ) ).

    IF lv_offset > 0.
      DELETE ct_years FROM 1 TO lv_offset.
    ENDIF.

    IF lv_page_size <> if_rap_query_paging=>page_size_unlimited
       AND lv_page_size >= 0
       AND lines( ct_years ) > lv_page_size.
      DATA(lv_from) = lv_page_size + 1.
      DATA(lv_to) = lines( ct_years ).
      DELETE ct_years FROM lv_from TO lv_to.
    ENDIF.
  ENDMETHOD.
ENDCLASS.


