CLASS zcl_job_einv DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_apj_dt_exec_object.
    INTERFACES if_apj_rt_exec_object.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.


    DATA: lo_free TYPE REF TO if_bali_free_text_setter,
          lo_log  TYPE REF TO if_bali_log
          .

    METHODS job_main.
    METHODS init_log
      RAISING cx_bali_runtime
              cx_uuid_error.
    METHODS save_log
      RAISING cx_bali_runtime.
    METHODS log_message
      IMPORTING i_severity TYPE cl_bali_free_text_setter=>ty_severity
                i_text     TYPE cl_bali_free_text_setter=>ty_text
      RAISING   cx_bali_runtime.


ENDCLASS.



CLASS ZCL_JOB_EINV IMPLEMENTATION.


  METHOD if_apj_dt_exec_object~get_parameters.
*    DATA:   lt_parameter_def    TYPE if_apj_dt_exec_object=>tt_templ_def.
*
*    ##NO_TEXT
*    et_parameter_def = VALUE #( (
*                                selname        = 'BIRTHDAY'
*                                kind           = if_apj_dt_exec_object=>select_option
*                                datatype       = 'DATS'
*                                length         = 8
*                                param_text     = 'Day Of Birth'
*                                changeable_ind = abap_true
*                                ) ) ##NO_TEXT ##NO_TEXT.
  ENDMETHOD.


  METHOD if_apj_rt_exec_object~execute.
    TRY.
        init_log( ).
        job_main( ).
        save_log( ).

        ##NO_HANDLER
      CATCH cx_bali_runtime INTO DATA(l_runtime_exception).

        ##NO_HANDLER
      CATCH cx_uuid_error INTO DATA(l_uuid_exception).
        " handle exception
    ENDTRY.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.

  ENDMETHOD.


  METHOD init_log.
    lo_log = cl_bali_log=>create( ).
    DATA(lo_header) = cl_bali_header_setter=>create( object      = 'ZJOB_LOG_EINV'
                                                     subobject   = 'LOG'
                                                     external_id = cl_system_uuid=>create_uuid_c32_static( ) ).
    lo_log->set_header( lo_header ).

  ENDMETHOD.


  METHOD job_main.
    DATA: lv_count_deleted  TYPE int4,
          lv_count_approved TYPE int4.
    DATA: lr_condition_status TYPE RANGE OF zeinv_easy_sts.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    TYPES: BEGIN OF ty_ikey,
         ikey        TYPE string,
         company_code TYPE bukrs,
       END OF ty_ikey.
    DATA LV_company_code TYPE bukrs.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code

    lr_condition_status = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-waiting )
    ).

    SELECT
        company_code,
        fiscal_year,
        accounting_document,
        ikey,
        invoice_no,
        sap_status,
        type_data_source
    FROM ztb_einv_hdr AS invoice
    WHERE sap_status IN @lr_condition_status
    INTO TABLE @DATA(lt_invoices).

    "------

"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
DATA lt_ikeys TYPE TABLE OF ty_ikey.
DATA lt_ikeys_company  TYPE TABLE OF string.

lt_ikeys = VALUE #( FOR invoice IN lt_invoices
                    ( ikey        = CONV string( invoice-ikey )
                      company_code = invoice-company_code ) ).
SORT lt_ikeys by company_code.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    "------
    DATA:
      lo_api_invoice      TYPE REF TO zcl_einvoice,
      lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
      ls_invoice_receive  LIKE LINE OF lt_invoices_receive,
      ls_error            TYPE zcl_einvoice=>ty_error,
      ls_je               TYPE zcl_einvoice=>ty_journal_entry,
      ls_invoice          LIKE LINE OF lt_invoices
      .



    TRY.
        LOOP AT lt_ikeys INTO DATA(ikey).

"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
IF LV_company_code <> ikey-Company_Code.
       lo_api_invoice = NEW #( i_company = ikey-Company_Code ).
        lt_ikeys_company = VALUE #(
      FOR invoice_cp IN lt_invoices
      WHERE ( company_code = ikey-Company_Code )
      ( CONV string( invoice_cp-ikey ) )
    ).

     lo_api_invoice->get_invoice_by_ikeys( EXPORTING it_ikeys    = CONV #( lt_ikeys_company )
                                          IMPORTING et_invoices = lt_invoices_receive
                                                    es_error    = ls_error ).
LV_company_code = ikey-Company_Code.
ENDIF.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code

          TRY.
              ls_invoice_receive = lt_invoices_receive[ ikey = ikey-ikey ].
            CATCH cx_sy_itab_line_not_found.
              lv_count_deleted += 1.
              ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-deleted.
              ls_invoice_receive-no = ''.

          ENDTRY.



          ls_invoice = lt_invoices[ ikey = ikey-ikey ].
          IF ls_invoice-sap_status <> ls_invoice_receive-invoice_status.

            IF ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-deleted.
              log_message( i_severity = if_bali_constants=>c_severity_information
                           i_text     = |{ ikey-ikey } deleted| ).
            ENDIF.

            ls_je = VALUE #(
              company_code        = ls_invoice-company_code
              fiscal_year         = ls_invoice-fiscal_year
              accounting_document = ls_invoice-accounting_document
            ).

            CLEAR ls_error.
            lo_api_invoice->update_invoice(
              EXPORTING
                is_journal_entry   = ls_je
                is_invoice_receive = ls_invoice_receive
                iv_commit_flag = abap_true
              IMPORTING
                es_error           = ls_error
            ).
            IF ls_error-message IS NOT INITIAL.
              log_message( i_severity = if_bali_constants=>c_severity_error
                           i_text     = |Error updating invoice - { ikey-ikey }: [{ ls_error-code }]{ ls_error-message }| ).
              CONTINUE.
            ENDIF.

            CHECK ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved
                AND ls_invoice_receive-no             IS NOT INITIAL
                AND ls_invoice_receive-no           <> '0'.

            lv_count_approved += 1.

            IF ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved.
              log_message( i_severity = if_bali_constants=>c_severity_information
                           i_text     = |{ ikey-ikey } approved| ).
            ENDIF.

            check ls_invoice-type_data_source <> 'BILL'.

            "Update Document Reference ID
            CLEAR ls_error.
            lo_api_invoice->job_update_invoice_no(
              EXPORTING
                is_journal_entry   = ls_je
                is_invoice_receive = ls_invoice_receive
                iv_commit_flag = abap_true
              IMPORTING
                es_error           = ls_error
            ).
            IF ls_error-message IS NOT INITIAL.
              log_message( i_severity = if_bali_constants=>c_severity_error
                           i_text     = |Error updating Document Reference ID - { ikey-ikey }: [{ ls_error-code }]{ ls_error-message }| ).

            ENDIF.

          ENDIF.

        ENDLOOP.

        IF lv_count_deleted > 0.
          log_message( i_severity = if_bali_constants=>c_severity_warning
                       i_text     = |{ lv_count_deleted } invoices deleted| ).
        ENDIF.
        IF lv_count_approved > 0.
          log_message( i_severity = if_bali_constants=>c_severity_status
                       i_text     = |{ lv_count_approved } invoices approved| ).
        ENDIF.


        IF lv_count_approved = 0 AND lv_count_deleted = 0.
          log_message( i_severity = if_bali_constants=>c_severity_information
                       i_text     = |No updates| ).
        ENDIF.

        ##NO_HANDLER
      CATCH cx_bali_runtime INTO DATA(l_runtime_exception). " TODO: variable is assigned but never used (ABAP cleaner)
        " handle exception
    ENDTRY.

  ENDMETHOD.


  METHOD log_message.
    lo_free = cl_bali_free_text_setter=>create( severity = i_severity
                                                text     = i_text ).
    lo_log->add_item( lo_free ).
  ENDMETHOD.


  METHOD save_log.
    CHECK lo_log IS BOUND.
    cl_bali_log_db=>get_instance( )->save_log( log                        = lo_log
                                               assign_to_current_appl_job = abap_true ).

  ENDMETHOD.
ENDCLASS.
