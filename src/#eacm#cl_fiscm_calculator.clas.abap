CLASS /eacm/cl_fiscm_calculator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES tr_agent_code TYPE RANGE OF /eacm/zcdaz.
    TYPES tr_supplier   TYPE RANGE OF lifnr.
    TYPES tr_year       TYPE RANGE OF gjahr.

    TYPES:
      BEGIN OF ty_request,
        company_code      TYPE bukrs,
        calculation_date  TYPE d,
        group_by_supplier TYPE abap_bool,
        agent_code_range  TYPE tr_agent_code,
        supplier_range    TYPE tr_supplier,
        fiscal_year_range TYPE tr_year,
      END OF ty_request.

    TYPES:
      BEGIN OF ty_result,
        companycode             TYPE bukrs,
        calculationdate         TYPE d,
        groupbysupplier         TYPE abap_bool,
        supplier                TYPE lifnr,
        agentcode               TYPE /eacm/zcdaz,
        suppliername            TYPE /eacm/bp_cache-first_name,
        startdate               TYPE d,
        enddate                 TYPE d,
        durationyears           TYPE i,
        intervalindex           TYPE i,
        initialtaxableamount    TYPE /eacm/zimlr,
        finaltaxableamount      TYPE /eacm/zimlr,
        increaserate            TYPE p LENGTH 8 DECIMALS 2,
        appliedrate             TYPE p LENGTH 8 DECIMALS 2,
        averageamountlast5years TYPE /eacm/zimlr,
        firramount              TYPE /eacm/zimlr,
        fiscamount              TYPE /eacm/zimlr,
        grossindemnityamount    TYPE /eacm/zimlr,
        dueindemnityamount      TYPE /eacm/ziprv,
        currency                TYPE waers,
      END OF ty_result,
      tt_result TYPE STANDARD TABLE OF ty_result WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_year,
        companycode         TYPE bukrs,
        calculationdate     TYPE d,
        groupbysupplier     TYPE abap_bool,
        supplier            TYPE lifnr,
        agentcode           TYPE /eacm/zcdaz,
        fiscalyear          TYPE gjahr,
        taxableamount       TYPE /eacm/zimlr,
        monthscount         TYPE i,
        currency            TYPE waers,
      END OF ty_year,
      tt_year TYPE STANDARD TABLE OF ty_year WITH DEFAULT KEY.

    CLASS-METHODS request_from_ranges
      IMPORTING it_name_ranges    TYPE if_rap_query_filter=>tt_name_range_pairs
      RETURNING VALUE(rs_request) TYPE ty_request.

    CLASS-METHODS calculate
      IMPORTING is_request       TYPE ty_request
      EXPORTING et_years         TYPE tt_year
      RETURNING VALUE(rt_result) TYPE tt_result.

  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_agent,
        lifnr  TYPE lifnr,
        zcdaz  TYPE /eacm/zcdaz,
        erdat  TYPE d,
        zdtfi  TYPE d,
        zdtin  TYPE d,
        ztman  TYPE /eacm/prcn-ztman,
        vkorg  TYPE /eacm/prcn-vkorg,
      END OF ty_agent,
      tt_agent TYPE STANDARD TABLE OF ty_agent WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_totprovv,
        bukrs TYPE bukrs,
        zcdaz TYPE /eacm/zcdaz,
        lifnr TYPE lifnr,
        zamcf TYPE /eacm/zamcf,
        zimlr TYPE /eacm/zimlr,
        ziprv TYPE /eacm/ziprv,
        waerk TYPE waerk,
      END OF ty_totprovv,
      tt_totprovv TYPE STANDARD TABLE OF ty_totprovv WITH DEFAULT KEY.

    TYPES tt_lapse TYPE STANDARD TABLE OF /eacm/tblapse WITH DEFAULT KEY.
    TYPES tt_share TYPE STANDARD TABLE OF /eacm/share_com WITH DEFAULT KEY.
    TYPES tt_istat TYPE STANDARD TABLE OF /eacm/tbistat WITH DEFAULT KEY.
    TYPES tt_zpr48 TYPE STANDARD TABLE OF /eacm/zpr48 WITH DEFAULT KEY.

    CLASS-METHODS add_range_from_filter
      IMPORTING iv_name        TYPE string
                it_name_ranges TYPE if_rap_query_filter=>tt_name_range_pairs
      CHANGING  ct_range       TYPE ANY TABLE.

    CLASS-METHODS get_filter_low
      IMPORTING iv_name              TYPE string
                it_name_ranges       TYPE if_rap_query_filter=>tt_name_range_pairs
      RETURNING VALUE(rv_filter_low) TYPE string.

    CLASS-METHODS extract_agents
      IMPORTING is_request       TYPE ty_request
      RETURNING VALUE(rt_agents) TYPE tt_agent.

    CLASS-METHODS calculate_duration
      IMPORTING iv_start_date       TYPE d
                iv_end_date         TYPE d
      RETURNING VALUE(rv_duration)  TYPE i.

    CLASS-METHODS read_lapse
      IMPORTING iv_duration       TYPE i
                it_lapse          TYPE tt_lapse
      EXPORTING es_lapse          TYPE /eacm/tblapse
                ev_interval_index TYPE i.

    CLASS-METHODS read_amounts
      IMPORTING is_request       TYPE ty_request
                is_agent         TYPE ty_agent
                is_lapse         TYPE /eacm/tblapse
                iv_currency      TYPE waers
                it_istat         TYPE tt_istat
                it_zpr48         TYPE tt_zpr48
      EXPORTING ev_initial       TYPE /eacm/zimlr
                ev_final         TYPE /eacm/zimlr.

    CLASS-METHODS read_provisions
      IMPORTING is_request       TYPE ty_request
                is_agent         TYPE ty_agent
                iv_comp_from     TYPE /eacm/zamcf
                iv_comp_to       TYPE /eacm/zamcf
                it_zpr48         TYPE tt_zpr48
      RETURNING VALUE(rt_totals) TYPE tt_totprovv.

    CLASS-METHODS component_initial
      IMPORTING iv_base_date TYPE d
                iv_months    TYPE /eacm/tblapse-stmonth
      EXPORTING ev_comp_from TYPE /eacm/zamcf
                ev_comp_to   TYPE /eacm/zamcf.

    CLASS-METHODS component_final
      IMPORTING iv_base_date TYPE d
                iv_months    TYPE /eacm/tblapse-lsmonth
      EXPORTING ev_comp_from TYPE /eacm/zamcf
                ev_comp_to   TYPE /eacm/zamcf.

    CLASS-METHODS convert_amount
      IMPORTING iv_from_currency TYPE waers
                iv_to_currency   TYPE waers
                iv_comp          TYPE /eacm/zamcf
      CHANGING  cv_amount        TYPE any.

    CLASS-METHODS actualize_amount
      IMPORTING iv_comp     TYPE /eacm/zamcf
                iv_currency TYPE waers
                it_istat    TYPE tt_istat
      CHANGING  cv_amount   TYPE /eacm/zimlr.

    CLASS-METHODS read_applied_rate
      IMPORTING iv_increase_rate TYPE p
                iv_duration      TYPE i
                it_share         TYPE tt_share
      RETURNING VALUE(rv_rate)   TYPE /eacm/zimlr.

    CLASS-METHODS calculate_firr
      IMPORTING is_request     TYPE ty_request
                is_agent       TYPE ty_agent
                iv_currency    TYPE waers
      RETURNING VALUE(rv_firr) TYPE /eacm/zimlr.

    CLASS-METHODS calculate_fisc_and_years
      IMPORTING is_request     TYPE ty_request
                is_agent       TYPE ty_agent
                iv_currency    TYPE waers
      EXPORTING ev_fisc        TYPE /eacm/zimlr
                ev_average     TYPE /eacm/zimlr
      CHANGING  ct_years       TYPE tt_year.

    CLASS-METHODS adjust_firr_after_end
      IMPORTING is_agent TYPE ty_agent
      CHANGING  cs_firr  TYPE /eacm/zprfirr.

    CLASS-METHODS adjust_fisc_after_end
      IMPORTING is_agent TYPE ty_agent
      CHANGING  cs_fisc  TYPE /eacm/zprfisc.

    CLASS-METHODS adjust_fisc_before_5y
      IMPORTING iv_start_5y TYPE d
      CHANGING  cs_fisc     TYPE /eacm/zprfisc.

    CLASS-METHODS month_count_for_year
      IMPORTING iv_year        TYPE gjahr
                iv_start_5y    TYPE d
                iv_end_date    TYPE d
      RETURNING VALUE(rv_mths) TYPE i.

    CLASS-METHODS get_current_date
      RETURNING VALUE(rv_date) TYPE d.
ENDCLASS.

CLASS /eacm/cl_fiscm_calculator IMPLEMENTATION.
  METHOD request_from_ranges.
    DATA lv_value TYPE string.

    lv_value = get_filter_low(
      iv_name        = 'COMPANYCODE'
      it_name_ranges = it_name_ranges ).
    rs_request-company_code = lv_value.

    lv_value = get_filter_low(
      iv_name        = 'CALCULATIONDATE'
      it_name_ranges = it_name_ranges ).
    IF lv_value IS INITIAL.
      rs_request-calculation_date = get_current_date( ).
    ELSE.
      rs_request-calculation_date = lv_value.
    ENDIF.

    lv_value = get_filter_low(
      iv_name        = 'GROUPBYSUPPLIER'
      it_name_ranges = it_name_ranges ).
    rs_request-group_by_supplier = xsdbool( lv_value = abap_true OR lv_value = 'X' ).

    add_range_from_filter(
      EXPORTING
        iv_name        = 'AGENTCODE'
        it_name_ranges = it_name_ranges
      CHANGING
        ct_range       = rs_request-agent_code_range ).

    add_range_from_filter(
      EXPORTING
        iv_name        = 'SUPPLIER'
        it_name_ranges = it_name_ranges
      CHANGING
        ct_range       = rs_request-supplier_range ).

    add_range_from_filter(
      EXPORTING
        iv_name        = 'FISCALYEAR'
        it_name_ranges = it_name_ranges
      CHANGING
        ct_range       = rs_request-fiscal_year_range ).
  ENDMETHOD.

  METHOD add_range_from_filter.
    FIELD-SYMBOLS <pair>  LIKE LINE OF it_name_ranges.
    FIELD-SYMBOLS <range> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <low>   TYPE any.
    FIELD-SYMBOLS <target_line>   TYPE any.
    FIELD-SYMBOLS <source_sign>   TYPE any.
    FIELD-SYMBOLS <source_option> TYPE any.
    FIELD-SYMBOLS <source_low>    TYPE any.
    FIELD-SYMBOLS <source_high>   TYPE any.
    FIELD-SYMBOLS <target_sign>   TYPE any.
    FIELD-SYMBOLS <target_option> TYPE any.
    FIELD-SYMBOLS <target_low>    TYPE any.
    FIELD-SYMBOLS <target_high>   TYPE any.

    LOOP AT it_name_ranges ASSIGNING <pair>.
      IF to_upper( <pair>-name ) <> to_upper( iv_name ).
        CONTINUE.
      ENDIF.

      ASSIGN <pair>-range TO <range>.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.

      LOOP AT <range> ASSIGNING <line>.
        ASSIGN COMPONENT 'LOW' OF STRUCTURE <line> TO <low>.
        IF sy-subrc = 0 AND <low> IS INITIAL.
          CONTINUE.
        ENDIF.

        INSERT INITIAL LINE INTO TABLE ct_range ASSIGNING <target_line>.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.

        UNASSIGN: <source_sign>, <source_option>, <source_low>, <source_high>,
                  <target_sign>, <target_option>, <target_low>, <target_high>.

        ASSIGN COMPONENT 'SIGN' OF STRUCTURE <line> TO <source_sign>.
        ASSIGN COMPONENT 'SIGN' OF STRUCTURE <target_line> TO <target_sign>.
        IF <source_sign> IS ASSIGNED AND <target_sign> IS ASSIGNED.
          <target_sign> = <source_sign>.
        ENDIF.

        ASSIGN COMPONENT 'OPTION' OF STRUCTURE <line> TO <source_option>.
        ASSIGN COMPONENT 'OPTION' OF STRUCTURE <target_line> TO <target_option>.
        IF <source_option> IS ASSIGNED AND <target_option> IS ASSIGNED.
          <target_option> = <source_option>.
        ENDIF.

        ASSIGN COMPONENT 'LOW' OF STRUCTURE <line> TO <source_low>.
        ASSIGN COMPONENT 'LOW' OF STRUCTURE <target_line> TO <target_low>.
        IF <source_low> IS ASSIGNED AND <target_low> IS ASSIGNED.
          <target_low> = <source_low>.
        ENDIF.

        ASSIGN COMPONENT 'HIGH' OF STRUCTURE <line> TO <source_high>.
        ASSIGN COMPONENT 'HIGH' OF STRUCTURE <target_line> TO <target_high>.
        IF <source_high> IS ASSIGNED AND <target_high> IS ASSIGNED.
          <target_high> = <source_high>.
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_filter_low.
    FIELD-SYMBOLS <pair>  LIKE LINE OF it_name_ranges.
    FIELD-SYMBOLS <range> TYPE STANDARD TABLE.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <low>   TYPE any.

    LOOP AT it_name_ranges ASSIGNING <pair>.
      IF to_upper( <pair>-name ) <> to_upper( iv_name ).
        CONTINUE.
      ENDIF.

      ASSIGN <pair>-range TO <range>.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.

      READ TABLE <range> ASSIGNING <line> INDEX 1.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.

      ASSIGN COMPONENT 'LOW' OF STRUCTURE <line> TO <low>.
      IF sy-subrc = 0.
        rv_filter_low = <low>.
      ENDIF.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate.
    DATA lt_agents TYPE tt_agent.
    DATA lt_lapse  TYPE tt_lapse.
    DATA lt_share  TYPE tt_share.
    DATA lt_istat  TYPE tt_istat.
    DATA lt_zpr48  TYPE tt_zpr48.
    DATA lv_waers  TYPE waers.

    CLEAR et_years.

    IF is_request-company_code IS INITIAL.
      RETURN.
    ENDIF.

    SELECT SINGLE waers
      FROM /eacm/t001
      WHERE bukrs = @is_request-company_code
      INTO @lv_waers.

    SELECT *
      FROM /eacm/tblapse
      WHERE bukrs = @is_request-company_code
      ORDER BY lenght
      INTO TABLE @lt_lapse.

    SELECT *
      FROM /eacm/share_com
      WHERE bukrs = @is_request-company_code
      ORDER BY rate, lenght
      INTO TABLE @lt_share.

    SELECT *
      FROM /eacm/tbistat
      INTO TABLE @lt_istat.

    SELECT *
      FROM /eacm/zpr48
      INTO TABLE @lt_zpr48.

    lt_agents = extract_agents( is_request ).

    LOOP AT lt_agents INTO DATA(ls_agent).
      DATA ls_lapse TYPE /eacm/tblapse.
      DATA lv_interval TYPE i.
      DATA lv_duration TYPE i.
      DATA lv_initial TYPE /eacm/zimlr.
      DATA lv_final TYPE /eacm/zimlr.
      DATA lv_increase TYPE p LENGTH 8 DECIMALS 2.
      DATA lv_rate TYPE p LENGTH 8 DECIMALS 2.
      DATA lv_firr TYPE /eacm/zimlr.
      DATA lv_fisc TYPE /eacm/zimlr.
      DATA lv_average TYPE /eacm/zimlr.
      DATA ls_result TYPE ty_result.

      lv_duration = calculate_duration(
        iv_start_date = ls_agent-erdat
        iv_end_date   = ls_agent-zdtfi ).

      read_lapse(
        EXPORTING
          iv_duration       = lv_duration
          it_lapse          = lt_lapse
        IMPORTING
          es_lapse          = ls_lapse
          ev_interval_index = lv_interval ).

      read_amounts(
        EXPORTING
          is_request  = is_request
          is_agent    = ls_agent
          is_lapse    = ls_lapse
          iv_currency = lv_waers
          it_istat    = lt_istat
          it_zpr48    = lt_zpr48
        IMPORTING
          ev_initial  = lv_initial
          ev_final    = lv_final ).

      IF lv_initial <> 0.
        lv_increase = ( lv_final / lv_initial - 1 ) * 100.
      ENDIF.

      IF lv_increase >= 0.
        lv_rate = read_applied_rate(
          iv_increase_rate = lv_increase
          iv_duration      = lv_duration
          it_share         = lt_share ).
      ENDIF.

      lv_firr = calculate_firr(
        is_request  = is_request
        is_agent    = ls_agent
        iv_currency = lv_waers ).

      calculate_fisc_and_years(
        EXPORTING
          is_request  = is_request
          is_agent    = ls_agent
          iv_currency = lv_waers
        IMPORTING
          ev_fisc     = lv_fisc
          ev_average  = lv_average
        CHANGING
          ct_years    = et_years ).

      ls_result-companycode             = is_request-company_code.
      ls_result-calculationdate         = is_request-calculation_date.
      ls_result-groupbysupplier         = is_request-group_by_supplier.
      ls_result-supplier                = ls_agent-lifnr.
      ls_result-agentcode               = ls_agent-zcdaz.
      ls_result-startdate               = ls_agent-erdat.
      ls_result-enddate                 = ls_agent-zdtfi.
      ls_result-durationyears           = lv_duration.
      ls_result-intervalindex           = lv_interval.
      ls_result-initialtaxableamount    = lv_initial.
      ls_result-finaltaxableamount      = lv_final.
      ls_result-increaserate            = lv_increase.
      ls_result-appliedrate             = lv_rate.
      ls_result-averageamountlast5years = lv_average.
      ls_result-firramount              = lv_firr.
      ls_result-fiscamount              = lv_fisc.
      ls_result-grossindemnityamount    = lv_average - lv_firr - lv_fisc.
      ls_result-dueindemnityamount      = ls_result-grossindemnityamount * lv_rate / 100.
      ls_result-currency                = lv_waers.

      SELECT SINGLE first_name
        FROM /eacm/bp_cache
        WHERE business_partner = @ls_agent-lifnr
        INTO @ls_result-suppliername.

      APPEND ls_result TO rt_result.
    ENDLOOP.

    IF is_request-supplier_range IS NOT INITIAL.
      DELETE rt_result WHERE supplier NOT IN is_request-supplier_range.
      DELETE et_years   WHERE supplier NOT IN is_request-supplier_range.
    ENDIF.

    IF is_request-fiscal_year_range IS NOT INITIAL.
      DELETE et_years WHERE fiscalyear NOT IN is_request-fiscal_year_range.
    ENDIF.
  ENDMETHOD.

  METHOD extract_agents.
    DATA lt_contracts TYPE STANDARD TABLE OF /eacm/prcn.
    DATA lt_grouped   TYPE tt_agent.
    DATA lv_last_code TYPE /eacm/zcdaz.
    DATA lv_calc_date TYPE d.

    lv_calc_date = is_request-calculation_date.
    IF lv_calc_date IS INITIAL.
      lv_calc_date = get_current_date( ).
    ENDIF.

    IF is_request-agent_code_range IS INITIAL.
      SELECT *
        FROM /eacm/prcn
        WHERE bukrs = @is_request-company_code
        ORDER BY zcdaz, zdtin DESCENDING
        INTO TABLE @lt_contracts.
    ELSE.
      SELECT *
        FROM /eacm/prcn
        WHERE bukrs = @is_request-company_code
          AND zcdaz IN @is_request-agent_code_range
        ORDER BY zcdaz, zdtin DESCENDING
        INTO TABLE @lt_contracts.
    ENDIF.

    LOOP AT lt_contracts INTO DATA(ls_contract).
      IF lv_last_code = ls_contract-zcdaz.
        CONTINUE.
      ENDIF.
      lv_last_code = ls_contract-zcdaz.

      DATA lt_praa TYPE STANDARD TABLE OF /eacm/zpraa.
      DATA ls_praa TYPE /eacm/zpraa.
      CLEAR lt_praa.

      SELECT lifnr, zcdaz, erdat
        FROM /eacm/zpraa
        WHERE zcdaz = @ls_contract-zcdaz
        ORDER BY erdat DESCENDING
        INTO CORRESPONDING FIELDS OF TABLE @lt_praa.

      READ TABLE lt_praa INTO ls_praa INDEX 1.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      DATA ls_agent TYPE ty_agent.
      CLEAR ls_agent.
      ls_agent-lifnr  = ls_praa-lifnr.
      ls_agent-zcdaz  = ls_praa-zcdaz.
      ls_agent-erdat  = ls_contract-zfiscmdt.
      IF ls_agent-erdat IS INITIAL.
        ls_agent-erdat = ls_contract-zdtin.
      ENDIF.
      ls_agent-zdtfi  = ls_contract-zdtfi.
      ls_agent-zdtin = ls_contract-zdtin.
      ls_agent-ztman = ls_contract-ztman.
      ls_agent-vkorg  = ls_contract-vkorg.

      IF ls_agent-zdtfi IS INITIAL OR ls_agent-zdtfi = '00000000' OR ls_agent-zdtfi > lv_calc_date.
        ls_agent-zdtfi = lv_calc_date.
      ENDIF.

      IF is_request-group_by_supplier = abap_true.
        CLEAR: ls_agent-zcdaz, ls_agent-vkorg.
      ENDIF.

      APPEND ls_agent TO rt_agents.
    ENDLOOP.

    IF is_request-group_by_supplier <> abap_true.
      RETURN.
    ENDIF.

    LOOP AT rt_agents INTO DATA(ls_source).
      READ TABLE lt_grouped INTO DATA(ls_grouped) WITH KEY lifnr = ls_source-lifnr.
      IF sy-subrc <> 0.
        APPEND ls_source TO lt_grouped.
        CONTINUE.
      ENDIF.

      IF ls_grouped-erdat > ls_source-erdat.
        ls_grouped-erdat = ls_source-erdat.
      ENDIF.
      IF ls_grouped-zdtfi < ls_source-zdtfi.
        ls_grouped-zdtfi = ls_source-zdtfi.
      ENDIF.
      IF ls_grouped-zdtin > ls_source-zdtin.
        ls_grouped-zdtin = ls_source-zdtin.
      ENDIF.
      MODIFY lt_grouped FROM ls_grouped TRANSPORTING erdat zdtfi zdtin WHERE lifnr = ls_grouped-lifnr.
    ENDLOOP.

    rt_agents = lt_grouped.
  ENDMETHOD.

  METHOD calculate_duration.
    DATA lv_years             TYPE p LENGTH 8 DECIMALS 4.
    DATA lv_date3             TYPE d.
    DATA lv_calc_date         TYPE d.
    DATA lv_temp_date         TYPE d.
    DATA lv_total_number_days TYPE p LENGTH 8 DECIMALS 2.
    DATA lv_days_in_year      TYPE p LENGTH 3 VALUE '365'.

    IF iv_start_date IS INITIAL OR iv_end_date IS INITIAL.
      RETURN.
    ENDIF.

    lv_calc_date = iv_start_date.
    lv_date3 = ( iv_end_date + 1 ) - iv_start_date.

    IF lv_date3+6(2) <> 0.
      lv_date3+6(2) = lv_date3+6(2) - 1.
    ENDIF.
    IF lv_date3+4(2) <> 0.
      lv_date3+4(2) = lv_date3+4(2) - 1.
    ENDIF.
    IF lv_date3+0(4) <> 0.
      lv_date3+0(4) = lv_date3+0(4) - 1.
    ENDIF.

    lv_temp_date = iv_end_date.
    lv_temp_date+4(4) = '0301'.
    lv_temp_date = lv_temp_date - 1.
    IF lv_calc_date+4(4) = '0229'.
      lv_calc_date = lv_calc_date + 1.
      IF lv_temp_date+4(4) = '0229'.
        lv_calc_date = lv_calc_date - 1.
      ENDIF.
    ENDIF.

    lv_calc_date+0(4) = iv_start_date+0(4) + lv_date3+0(4).
    lv_total_number_days = ( iv_end_date + 1 ) - lv_calc_date.
    lv_years = lv_date3+0(4) + ( lv_total_number_days / lv_days_in_year ).
    rv_duration = ceil( lv_years ).
  ENDMETHOD.

  METHOD read_lapse.
    CLEAR: es_lapse, ev_interval_index.

    LOOP AT it_lapse INTO es_lapse WHERE lenght >= iv_duration.
      EXIT.
    ENDLOOP.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CASE es_lapse-lenght.
      WHEN '06'. ev_interval_index = 2.
      WHEN '09'. ev_interval_index = 3.
      WHEN '12'. ev_interval_index = 4.
      WHEN '99'. ev_interval_index = 5.
      WHEN '01'. ev_interval_index = 6.
      WHEN '02'. ev_interval_index = 7.
      WHEN '03'. ev_interval_index = 8.
      WHEN '04'. ev_interval_index = 9.
      WHEN OTHERS. ev_interval_index = 1.
    ENDCASE.
  ENDMETHOD.

  METHOD read_amounts.
    DATA lv_in_from TYPE /eacm/zamcf.
    DATA lv_in_to   TYPE /eacm/zamcf.
    DATA lv_fi_from TYPE /eacm/zamcf.
    DATA lv_fi_to   TYPE /eacm/zamcf.
    DATA lv_initial TYPE /eacm/zimlr.
    DATA lv_final   TYPE /eacm/zimlr.

    CLEAR: ev_initial, ev_final.

    IF is_lapse-lenght IS INITIAL.
      RETURN.
    ENDIF.

    component_initial(
      EXPORTING
        iv_base_date = is_agent-erdat
        iv_months    = is_lapse-stmonth
      IMPORTING
        ev_comp_from = lv_in_from
        ev_comp_to   = lv_in_to ).

    component_final(
      EXPORTING
        iv_base_date = is_agent-zdtfi
        iv_months    = is_lapse-lsmonth
      IMPORTING
        ev_comp_from = lv_fi_from
        ev_comp_to   = lv_fi_to ).

    IF lv_in_from > lv_fi_from.
      lv_fi_from = lv_in_from.
    ENDIF.

    IF lv_in_to > lv_fi_to.
      lv_in_to = lv_fi_to.
    ENDIF.

    DATA(lt_totals) = read_provisions(
      is_request   = is_request
      is_agent     = is_agent
      iv_comp_from = lv_in_from
      iv_comp_to   = lv_fi_to
      it_zpr48     = it_zpr48 ).

    LOOP AT lt_totals INTO DATA(ls_total)
      WHERE bukrs = is_request-company_code
        AND lifnr = is_agent-lifnr
        AND ( zamcf BETWEEN lv_in_from AND lv_in_to
              OR zamcf BETWEEN lv_fi_from AND lv_fi_to ).

      IF is_request-group_by_supplier <> abap_true AND ls_total-zcdaz <> is_agent-zcdaz.
        CONTINUE.
      ENDIF.

      DATA(lv_amount) = ls_total-zimlr.

      IF ls_total-waerk <> iv_currency.
        convert_amount(
          EXPORTING
            iv_from_currency = ls_total-waerk
            iv_to_currency   = iv_currency
            iv_comp          = ls_total-zamcf
          CHANGING
            cv_amount        = lv_amount ).
      ENDIF.

      IF ls_total-zamcf BETWEEN lv_in_from AND lv_in_to.
        actualize_amount(
          EXPORTING
            iv_comp     = ls_total-zamcf
            iv_currency = iv_currency
            it_istat    = it_istat
          CHANGING
            cv_amount   = lv_amount ).
        lv_initial = lv_initial + lv_amount.
      ENDIF.

      IF ls_total-zamcf BETWEEN lv_fi_from AND lv_fi_to.
        lv_final = lv_final + lv_amount.
      ENDIF.
    ENDLOOP.

    IF is_lapse-stdiv <> 0.
      ev_initial = lv_initial * is_lapse-stcoeff / is_lapse-stdiv.
    ENDIF.
    IF is_lapse-lsdiv <> 0.
      ev_final = lv_final * is_lapse-lscoeff / is_lapse-lsdiv.
    ENDIF.
  ENDMETHOD.

  METHOD read_provisions.
    DATA lv_date_from TYPE d.
    DATA lv_date_to   TYPE d.
    DATA lt_do        TYPE STANDARD TABLE OF /eacm/prdo.
    DATA lr_zcdaz     TYPE RANGE OF /eacm/zcdaz.
    DATA lr_vkorg     TYPE RANGE OF /eacm/zpraa-vkorg.

    CONCATENATE iv_comp_from '01' INTO lv_date_from.
    CONCATENATE iv_comp_to   '01' INTO lv_date_to.

    lv_date_to = /eacm/cl_last_day_of_month=>get_last_day_of_month(
      iv_gjahr = iv_comp_to(4)
      iv_monat = iv_comp_to+4(2) ).

    IF is_request-group_by_supplier IS INITIAL.
      SELECT bukrs, zcdaz, vbtyp, fkdat, zimpp, waerk
        FROM /eacm/prdo
        WHERE vkorg = @is_agent-vkorg
          AND zcdaz = @is_agent-zcdaz
          AND bukrs = @is_request-company_code
          AND fkdat BETWEEN @lv_date_from AND @lv_date_to
          AND zclpr = 'SB'
          AND zstre <> 'D'
        INTO CORRESPONDING FIELDS OF TABLE @lt_do.
    ELSE.
      SELECT zcdaz, vkorg
        FROM /eacm/zpraa
        WHERE lifnr = @is_agent-lifnr
          AND zstre <> 'A'
          AND zstre <> 'S'
        INTO TABLE @DATA(lt_praa).

      LOOP AT lt_praa INTO DATA(ls_praa).
        APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_praa-zcdaz ) TO lr_zcdaz.
        APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_praa-vkorg ) TO lr_vkorg.
      ENDLOOP.

      IF lr_zcdaz IS INITIAL OR lr_vkorg IS INITIAL.
        RETURN.
      ENDIF.

      SELECT bukrs, zcdaz, vbtyp, fkdat, zimpp, waerk
        FROM /eacm/prdo
        WHERE vkorg IN @lr_vkorg
          AND zcdaz IN @lr_zcdaz
          AND bukrs = @is_request-company_code
          AND fkdat BETWEEN @lv_date_from AND @lv_date_to
          AND zclpr = 'SB'
          AND zstre <> 'D'
        INTO CORRESPONDING FIELDS OF TABLE @lt_do.
    ENDIF.

    LOOP AT lt_do INTO DATA(ls_do).
      DATA ls_total TYPE ty_totprovv.
      DATA ls_zpr48 TYPE /eacm/zpr48.

      CLEAR: ls_total, ls_zpr48.
      MOVE-CORRESPONDING ls_do TO ls_total.
      ls_total-lifnr = is_agent-lifnr.
      IF is_request-group_by_supplier = abap_true.
        CLEAR ls_total-zcdaz.
      ENDIF.
      ls_total-zamcf = ls_do-fkdat(6).

      READ TABLE it_zpr48 INTO ls_zpr48 WITH KEY vbtyp = ls_do-vbtyp.
      IF sy-subrc <> 0.
        ls_zpr48-zsegn = 1.
      ENDIF.

      ls_total-zimlr = ls_do-zimpp * ls_zpr48-zsegn.
      COLLECT ls_total INTO rt_totals.
    ENDLOOP.
  ENDMETHOD.

  METHOD component_initial.
    DATA lv_months TYPE i.
    DATA lv_date   TYPE d.
    DATA lv_no_months TYPE i.
    DATA lv_no_years  TYPE i.

    ev_comp_from = iv_base_date(6).
    CONCATENATE ev_comp_from '01' INTO lv_date.

    lv_months = CONV i( iv_months ) - 1.
    lv_no_months = lv_date+4(2) + lv_months.
    lv_no_years  = lv_no_months DIV 12.
    lv_no_months = lv_no_months MOD 12.
    lv_no_years  = lv_date+0(4) + lv_no_years.

    IF lv_no_months = 0.
      lv_no_years = lv_no_years - 1.
      lv_no_months = 12.
    ENDIF.

    lv_date+0(4) = lv_no_years.
    lv_date+4(2) = |{ lv_no_months WIDTH = 2 PAD = '0' }|.
    ev_comp_to = lv_date(6).
  ENDMETHOD.

  METHOD component_final.
    DATA lv_months TYPE i.
    DATA lv_month1 TYPE i.
    DATA lv_year1  TYPE i.
    DATA lv_month2 TYPE i.
    DATA lv_year2  TYPE i.
    DATA lv_year_delta  TYPE i.
    DATA lv_month_delta TYPE i.

    lv_months = CONV i( iv_months ) - 1.
    lv_month1 = iv_base_date+4(2).
    lv_year1  = iv_base_date(4).
    ev_comp_to = iv_base_date(6).

    lv_year_delta  = lv_months DIV 12.
    lv_month_delta = lv_months MOD 12.
    lv_year2 = lv_year1 - lv_year_delta.
    lv_month2 = lv_month1 - lv_month_delta.

    IF lv_month2 <= 0.
      lv_month2 = 12 + lv_month2.
      lv_year2 = lv_year2 - 1.
    ENDIF.

    ev_comp_from = |{ lv_year2 WIDTH = 4 PAD = '0' }{ lv_month2 WIDTH = 2 PAD = '0' }|.
  ENDMETHOD.

  METHOD convert_amount.
    DATA lv_date TYPE d.
    DATA lv_foreign_amount TYPE /eacm/zimlr.
    DATA lv_local_amount TYPE /eacm/zimlr.

    IF iv_from_currency = iv_to_currency OR cv_amount IS INITIAL.
      RETURN.
    ENDIF.

    CONCATENATE iv_comp '01' INTO lv_date.
    lv_foreign_amount = cv_amount.

    SELECT SINGLE
           FROM i_currency
           FIELDS currency_conversion(
                    amount             = @lv_foreign_amount,
                    source_currency    = @iv_from_currency,
                    target_currency    = @iv_to_currency,
                    exchange_rate_date = @lv_date,
                    exchange_rate_type = 'M' ) AS converted_amount
           WHERE currency = @iv_to_currency
           INTO @lv_local_amount.

    IF sy-subrc = 0.
      cv_amount = lv_local_amount.
    ENDIF.
  ENDMETHOD.

  METHOD actualize_amount.
    DATA ls_istat TYPE /eacm/tbistat.
    DATA lv_component TYPE string.
    DATA lv_amount TYPE /eacm/zimlr.
    DATA lv_current_date TYPE d.
    FIELD-SYMBOLS <coefficient> TYPE any.

    lv_amount = cv_amount.

    READ TABLE it_istat INTO ls_istat WITH KEY gjahr = iv_comp(4).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    lv_component = |MONTH{ iv_comp+4(2) }|.
    ASSIGN COMPONENT lv_component OF STRUCTURE ls_istat TO <coefficient>.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    IF iv_currency <> ls_istat-waerk.
      convert_amount(
        EXPORTING
          iv_from_currency = iv_currency
          iv_to_currency   = ls_istat-waerk
          iv_comp          = iv_comp
        CHANGING
          cv_amount        = lv_amount ).
    ENDIF.

    lv_amount = lv_amount * <coefficient>.

    IF ls_istat-waerk <> iv_currency.
      lv_current_date = get_current_date( ).
      convert_amount(
        EXPORTING
          iv_from_currency = ls_istat-waerk
          iv_to_currency   = iv_currency
          iv_comp          = lv_current_date(6)
        CHANGING
          cv_amount        = lv_amount ).
    ENDIF.

    cv_amount = lv_amount.
  ENDMETHOD.

  METHOD read_applied_rate.
    LOOP AT it_share INTO DATA(ls_share)
      WHERE rate >= iv_increase_rate
        AND lenght >= iv_duration.
      rv_rate = ls_share-zshare.
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_firr.
    DATA lt_firr TYPE STANDARD TABLE OF /eacm/zprfirr.
    DATA lv_year_from TYPE gjahr.
    DATA lv_year_to TYPE gjahr.
    DATA lv_current_date TYPE d.

    lv_year_from = is_agent-erdat(4).
    lv_year_to   = is_agent-zdtfi(4).
    lv_current_date = get_current_date( ).

    IF is_request-group_by_supplier IS INITIAL.
      SELECT *
        FROM /eacm/zprfirr
        WHERE bukrs = @is_request-company_code
          AND lifnr = @is_agent-lifnr
          AND zcdaz = @is_agent-zcdaz
        INTO TABLE @lt_firr.
    ELSE.
      SELECT *
        FROM /eacm/zprfirr
        WHERE bukrs = @is_request-company_code
          AND lifnr = @is_agent-lifnr
        INTO TABLE @lt_firr.
    ENDIF.

    LOOP AT lt_firr INTO DATA(ls_firr).
      adjust_firr_after_end(
        EXPORTING
          is_agent = is_agent
        CHANGING
          cs_firr  = ls_firr ).

      IF ls_firr-gjahr < lv_year_from OR ls_firr-gjahr > lv_year_to.
        CONTINUE.
      ENDIF.

      DATA(lv_firr_amount) = ls_firr-zfbuto.

      IF is_agent-erdat > is_agent-zdtin AND ls_firr-gjahr = lv_year_from.
        SELECT SINGLE *
          FROM /eacm/zpr24
          WHERE ztman = @is_agent-ztman
          INTO @DATA(ls_zpr24).

        IF sy-subrc = 0.
          DATA(lv_month_count) = COND i(
            WHEN lv_year_from = lv_year_to
            THEN is_agent-zdtfi+4(2) - is_agent-erdat+4(2) + 1
            ELSE 12 - is_agent-erdat+4(2) + 1 ).
          DATA lv_scale_from TYPE /eacm/zpr24-zsca1.
          DATA lv_scale_to TYPE /eacm/zpr24-zsca1.
          CLEAR lv_scale_from.
          lv_scale_to = ls_zpr24-zsca1 * lv_month_count / 12.
          CLEAR lv_firr_amount.

          IF ls_firr-zfpmat <= lv_scale_to.
            lv_firr_amount = ( ls_firr-zfpmat - lv_scale_from ) * ls_zpr24-zper1 / 100.
          ELSE.
            lv_firr_amount = ( lv_scale_to - lv_scale_from ) * ls_zpr24-zper1 / 100.
            lv_scale_from = lv_scale_to.
            lv_scale_to = ls_zpr24-zsca2 * lv_month_count / 12.
            IF ls_firr-zfpmat <= lv_scale_to.
              lv_firr_amount = lv_firr_amount + ( ls_firr-zfpmat - lv_scale_from ) * ls_zpr24-zper2 / 100.
            ELSE.
              lv_firr_amount = lv_firr_amount + ( lv_scale_to - lv_scale_from ) * ls_zpr24-zper2 / 100.
              lv_scale_from = lv_scale_to.
              lv_firr_amount = lv_firr_amount + ( ls_firr-zfpmat - lv_scale_from ) * ls_zpr24-zper3 / 100.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.

      IF ls_firr-waerk <> iv_currency.
        convert_amount(
          EXPORTING
            iv_from_currency = ls_firr-waerk
            iv_to_currency   = iv_currency
            iv_comp          = lv_current_date(6)
          CHANGING
            cv_amount        = lv_firr_amount ).
      ENDIF.

      rv_firr = rv_firr + lv_firr_amount.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculate_fisc_and_years.
    DATA lt_fisc TYPE STANDARD TABLE OF /eacm/zprfisc.
    DATA lv_year_from TYPE gjahr.
    DATA lv_year_to TYPE gjahr.
    DATA lv_start_5y TYPE d.
    DATA lv_total_5y TYPE /eacm/zimlr.
    DATA lv_months_5y TYPE i.
    DATA lv_current_date TYPE d.

    CLEAR: ev_fisc, ev_average.

    lv_year_from = is_agent-erdat(4).
    lv_year_to   = is_agent-zdtfi(4).
    lv_start_5y  = is_agent-zdtfi - ( 5 * 365 ).
    lv_current_date = get_current_date( ).
    IF lv_start_5y < is_agent-erdat.
      lv_start_5y = is_agent-erdat.
    ENDIF.

    IF is_request-group_by_supplier IS INITIAL.
      SELECT *
        FROM /eacm/zprfisc
        WHERE bukrs = @is_request-company_code
          AND lifnr = @is_agent-lifnr
          AND zcdaz = @is_agent-zcdaz
        INTO TABLE @lt_fisc.
    ELSE.
      SELECT *
        FROM /eacm/zprfisc
        WHERE bukrs = @is_request-company_code
          AND lifnr = @is_agent-lifnr
        INTO TABLE @lt_fisc.
    ENDIF.

    LOOP AT lt_fisc INTO DATA(ls_fisc).
      adjust_fisc_after_end(
        EXPORTING
          is_agent = is_agent
        CHANGING
          cs_fisc  = ls_fisc ).

      IF ls_fisc-gjahr BETWEEN lv_year_from AND lv_year_to.
        IF is_agent-erdat > is_agent-zdtin.
          DATA(lv_duration) = ls_fisc-gjahr - lv_year_from + 1.
          CLEAR ls_fisc-zfisc.

          SELECT zper1
            FROM /eacm/zpr26
            WHERE bukrs = @is_request-company_code
              AND ztman = @is_agent-ztman
              AND zanin <= @lv_duration
              AND zanfi >= @lv_duration
            INTO @DATA(lv_percent).
            ls_fisc-zfisc = ls_fisc-zfisc + ls_fisc-zimprv * lv_percent / 100.
          ENDSELECT.
        ENDIF.

        DATA(lv_fisc_amount) = ls_fisc-zfisc.
        IF ls_fisc-waerk <> iv_currency.
          convert_amount(
            EXPORTING
              iv_from_currency = ls_fisc-waerk
              iv_to_currency   = iv_currency
              iv_comp          = lv_current_date(6)
            CHANGING
              cv_amount        = lv_fisc_amount ).
        ENDIF.
        ev_fisc = ev_fisc + lv_fisc_amount.
      ENDIF.

      IF ls_fisc-gjahr BETWEEN lv_start_5y(4) AND is_agent-zdtfi(4).
        adjust_fisc_before_5y(
          EXPORTING
            iv_start_5y = lv_start_5y
          CHANGING
            cs_fisc     = ls_fisc ).

        DATA(lv_year_amount) = ls_fisc-zimprv.
        IF ls_fisc-waerk <> iv_currency.
          convert_amount(
            EXPORTING
              iv_from_currency = ls_fisc-waerk
              iv_to_currency   = iv_currency
              iv_comp          = lv_current_date(6)
            CHANGING
              cv_amount        = lv_year_amount ).
        ENDIF.

        DATA(lv_count) = month_count_for_year(
          iv_year     = ls_fisc-gjahr
          iv_start_5y = lv_start_5y
          iv_end_date = is_agent-zdtfi ).

        lv_total_5y = lv_total_5y + lv_year_amount.
        lv_months_5y = lv_months_5y + lv_count.

        DATA ls_year TYPE ty_year.
        CLEAR ls_year.
        ls_year-companycode     = is_request-company_code.
        ls_year-calculationdate = is_request-calculation_date.
        ls_year-groupbysupplier = is_request-group_by_supplier.
        ls_year-supplier        = is_agent-lifnr.
        ls_year-agentcode       = is_agent-zcdaz.
        ls_year-fiscalyear      = ls_fisc-gjahr.
        ls_year-taxableamount   = lv_year_amount.
        ls_year-monthscount     = lv_count.
        ls_year-currency        = iv_currency.
        COLLECT ls_year INTO ct_years.
      ENDIF.
    ENDLOOP.

    IF lv_total_5y > 0.
      IF lv_months_5y = 0.
        lv_months_5y = 1.
      ELSEIF lv_months_5y < 12.
        lv_months_5y = 12.
      ENDIF.
      ev_average = lv_total_5y / lv_months_5y * 12.
    ENDIF.
  ENDMETHOD.

  METHOD adjust_firr_after_end.
    CHECK cs_firr-gjahr = is_agent-zdtfi(4).

    FIELD-SYMBOLS <status> TYPE any.
    FIELD-SYMBOLS <amount> TYPE any.

    CLEAR: cs_firr-zfpmat, cs_firr-zfbuto.

    DO is_agent-zdtfi+4(2) TIMES.
      DATA(lv_index) = sy-index.

      ASSIGN COMPONENT |ZTPRC_{ lv_index }| OF STRUCTURE cs_firr TO <status>.
      IF sy-subrc <> 0 OR <status> <> 'S'.
        CONTINUE.
      ENDIF.

      ASSIGN COMPONENT |ZFBUTO_{ lv_index }| OF STRUCTURE cs_firr TO <amount>.
      IF sy-subrc = 0.
        cs_firr-zfbuto = cs_firr-zfbuto + <amount>.
      ENDIF.

      ASSIGN COMPONENT |ZFPMAT_{ lv_index }| OF STRUCTURE cs_firr TO <amount>.
      IF sy-subrc = 0.
        cs_firr-zfpmat = cs_firr-zfpmat + <amount>.
      ENDIF.
    ENDDO.
  ENDMETHOD.

  METHOD adjust_fisc_after_end.
    CHECK cs_fisc-gjahr = is_agent-zdtfi(4).

    FIELD-SYMBOLS <status> TYPE any.
    FIELD-SYMBOLS <amount> TYPE any.

    CLEAR: cs_fisc-zimprv, cs_fisc-zfisc, cs_fisc-mesi.

    DO is_agent-zdtfi+4(2) TIMES.
      DATA(lv_index) = sy-index.

      ASSIGN COMPONENT |ZTPRC_{ lv_index }| OF STRUCTURE cs_fisc TO <status>.
      IF sy-subrc <> 0 OR <status> <> 'S'.
        CONTINUE.
      ENDIF.

      ASSIGN COMPONENT |ZIMPRV_{ lv_index }| OF STRUCTURE cs_fisc TO <amount>.
      IF sy-subrc = 0.
        cs_fisc-zimprv = cs_fisc-zimprv + <amount>.
      ENDIF.

      ASSIGN COMPONENT |ZFISC_{ lv_index }| OF STRUCTURE cs_fisc TO <amount>.
      IF sy-subrc = 0.
        cs_fisc-zfisc = cs_fisc-zfisc + <amount>.
      ENDIF.

      cs_fisc-mesi = cs_fisc-mesi + 1.
    ENDDO.
  ENDMETHOD.

  METHOD adjust_fisc_before_5y.
    CHECK cs_fisc-gjahr = iv_start_5y(4).

    FIELD-SYMBOLS <status> TYPE any.
    FIELD-SYMBOLS <amount> TYPE any.

    CLEAR: cs_fisc-zimprv, cs_fisc-zfisc, cs_fisc-mesi.

    DATA(lv_index) = CONV i( iv_start_5y+4(2) ).
    WHILE lv_index <= 12.
      ASSIGN COMPONENT |ZTPRC_{ lv_index }| OF STRUCTURE cs_fisc TO <status>.
      IF sy-subrc <> 0 OR <status> <> 'S'.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.

      ASSIGN COMPONENT |ZIMPRV_{ lv_index }| OF STRUCTURE cs_fisc TO <amount>.
      IF sy-subrc = 0.
        cs_fisc-zimprv = cs_fisc-zimprv + <amount>.
      ENDIF.

      ASSIGN COMPONENT |ZFISC_{ lv_index }| OF STRUCTURE cs_fisc TO <amount>.
      IF sy-subrc = 0.
        cs_fisc-zfisc = cs_fisc-zfisc + <amount>.
      ENDIF.

      cs_fisc-mesi = cs_fisc-mesi + 1.
      lv_index = lv_index + 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD month_count_for_year.
    IF iv_year = iv_start_5y(4) AND iv_year = iv_end_date(4).
      rv_mths = iv_end_date+4(2) - iv_start_5y+4(2) + 1.
    ELSEIF iv_year = iv_start_5y(4).
      rv_mths = 13 - iv_start_5y+4(2).
    ELSEIF iv_year = iv_end_date(4).
      rv_mths = iv_end_date+4(2).
    ELSE.
      rv_mths = 12.
    ENDIF.
  ENDMETHOD.

  METHOD get_current_date.
    rv_date = cl_abap_context_info=>get_system_date( ).
  ENDMETHOD.
ENDCLASS.
