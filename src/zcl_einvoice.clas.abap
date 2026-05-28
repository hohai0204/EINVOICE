CLASS zcl_einvoice DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .


* -------------------------------------------------------------------------
* TYPES
* -------------------------------------------------------------------------

    TYPES: BEGIN OF ty_journal_entry,
             company_code        TYPE string,
             fiscal_year         TYPE string,
             accounting_document TYPE string,
           END OF ty_journal_entry.

    TYPES: BEGIN OF ty_error,
             code      TYPE string,
             message   TYPE string,
             exception TYPE abap_boolean,
           END OF ty_error.

    TYPES: BEGIN OF ty_base_response,
             status     TYPE c LENGTH 1,
             message    TYPE string,
             error_code TYPE string,
           END OF ty_base_response.

    "----------------------------------------------------------
    TYPES: BEGIN OF ty_customer_info,
             cus_code      TYPE string,
             cus_name      TYPE string,
             buyer         TYPE string,
             email         TYPE string,
             email_cc      TYPE string,
             cus_address   TYPE string,
             cus_bank_name TYPE string,
             cus_bank_no   TYPE string,
             cus_phone     TYPE string,
             cus_tax_code  TYPE string,
           END OF ty_customer_info.


    TYPES: BEGIN OF ty_product,
             code            TYPE string,
             no              TYPE string,
             feature         TYPE string,
             prod_name       TYPE string,
             prod_unit       TYPE string,
             prod_quantity   TYPE string,
             prod_price      TYPE string,
             discount        TYPE string,
             discount_amount TYPE string,
             total           TYPE string,
             vat_rate        TYPE string,
             vat_rate_other  TYPE string,
             vat_amount      TYPE string,
             amount          TYPE string,
           END OF ty_product.


    TYPES: BEGIN OF ty_product_object,
             product TYPE ty_product,
           END OF ty_product_object.
    TYPES: tt_product TYPE STANDARD TABLE OF ty_product_object WITH EMPTY KEY.

    TYPES BEGIN OF ty_invoice.
    INCLUDE             TYPE ty_customer_info.
*    TYPES: invoice_status         LIKE lcl_einv_def=>easy_einv_status-unsigned,
*           pattern                TYPE string,
*           serial                 TYPE string,
*           lookup_code            TYPE string,
    TYPES: ikey                   TYPE string,
           payment_method         TYPE string,
           arising_date           TYPE string, " Ngày tạo lập: Ngày phát sinh hóa đơn (mặc định là ngày hiện tại, chuỗiđịnh dạng dd/MM/yyyy)
*           issue_date          TYPE string, " Ngày phát hành
*           customer_name       TYPE string,
*           customer_code       TYPE string,
           currency_unit          TYPE string,
           exchange_rate          TYPE string,
*           is_sent_tct_summary TYPE string,
*           tct_check_status    TYPE string,
*           tct_error_message   TYPE string,
*           tax_authority_code  TYPE string,
           total                  TYPE string,
           vat_rate               TYPE string,
           vat_rate_other         TYPE string,
           vat_amount             TYPE string,
           amount                 TYPE string,
           gross_value            TYPE string,
           gross_value_0          TYPE string,
           gross_value_5          TYPE string,
           gross_value_10         TYPE string,
           gross_value_n_declared TYPE string,
           gross_value_contractor TYPE string,
           vat_amount_0           TYPE string,
           vat_amount_5           TYPE string,
           vat_amount_10          TYPE string,
           vat_amount_n_declared  TYPE string,
           vat_amount_contractor  TYPE string,
           amount_0               TYPE string,
           amount_5               TYPE string,
           amount_10              TYPE string,
           amount_n_declared      TYPE string,
           amount_other           TYPE string,
           gross_value_8          TYPE string,
           vat_amount_8           TYPE string,
           amount_8               TYPE string,
           amount_in_words        TYPE string,
           products               TYPE tt_product.
    TYPES END OF ty_invoice.

    TYPES: BEGIN OF ty_invoice_object,
             invoice TYPE ty_invoice,
           END OF ty_invoice_object.
    TYPES: tt_invoice TYPE STANDARD TABLE OF ty_invoice_object WITH EMPTY KEY.

    TYPES: BEGIN OF ty_preview_invoice,
             BEGIN OF invoices, "TYPE tt_invoice,
               inv TYPE tt_invoice,
             END OF invoices,
           END OF ty_preview_invoice.
* ------------------------------------------------------------------------------------------------
* Preview Invoice: Response a File (Binary)
* ------------------------------------------------------------------------------------------------
    TYPES: BEGIN OF ty_preview_invoice_req,
             xml_data TYPE string,
             serial   TYPE string,
             option   TYPE string,
             pattern  TYPE string,
           END OF ty_preview_invoice_req.

    TYPES: BEGIN OF ty_preview_invoice_res,
             pdf_xstring TYPE xstring,
           END OF ty_preview_invoice_res.

* ------------------------------------------------------------------------------------------------
* Create Invoice:
* ------------------------------------------------------------------------------------------------
    TYPES ty_create_invoice TYPE ty_invoice.
    TYPES: BEGIN OF ty_invoice_receive,
             invoice_status      TYPE string,
             buyer               TYPE string,
             published_by        TYPE string,
             pattern             TYPE string,
             serial              TYPE string,
             tax_amount          TYPE string,
             no                  TYPE string,
             ikey                TYPE string,
             arising_date        TYPE string,
             issue_date          TYPE string,
             cust_name           TYPE string,
             cust_address        TYPE string,
             cust_code           TYPE string,
             cust_tax_code       TYPE string,
             total               TYPE string,
             amount              TYPE string,
             lookup_code         TYPE string,
             link_view           TYPE string,
             modified_date       TYPE string,
             is_sent_tct_summary TYPE string,
             tct_check_status    TYPE string,
             tct_error_message   TYPE string,
             tax_authoriy_code   TYPE string,
           END OF ty_invoice_receive.

    TYPES: BEGIN OF ty_create_invoice_req,
             xml_data TYPE string,
             serial   TYPE string,
             pattern  TYPE string,
           END OF ty_create_invoice_req.

    TYPES BEGIN OF ty_create_invoice_res.
    INCLUDE TYPE ty_base_response.
    TYPES: BEGIN OF data,
             serial   TYPE string,
             pattern  TYPE string,
             ikeys    TYPE STANDARD TABLE OF string WITH EMPTY KEY,
             invoices TYPE STANDARD TABLE OF ty_invoice_receive WITH EMPTY KEY,
*             key_invoice_msg TYPE string,
           END OF data,
           END OF ty_create_invoice_res.


* ------------------------------------------------------------------------------------------------
* Get Invoice by Ikey:
* ------------------------------------------------------------------------------------------------

    TYPES: BEGIN OF ty_get_invoice_req,
             ikeys TYPE STANDARD TABLE OF string WITH EMPTY KEY,
           END OF ty_get_invoice_req.

    TYPES ty_get_invoice_res TYPE ty_create_invoice_res.
    TYPES tt_invoice_receive TYPE STANDARD TABLE OF ty_invoice_receive WITH EMPTY KEY.
* ------------------------------------------------------------------------------------------------
* Delete Invoice by Ikey:
* ------------------------------------------------------------------------------------------------

    TYPES: BEGIN OF ty_delete_invoice_req,
             ikey TYPE zeinv_ikey,
           END OF ty_delete_invoice_req.

    TYPES ty_delete_invoice_res TYPE ty_base_response.

* ------------------------------------------------------------------------------------------------
* Adjust Invoice
* ------------------------------------------------------------------------------------------------

    TYPES BEGIN OF ty_adjust_invoice.
    INCLUDE             TYPE ty_customer_info.
*    TYPES: invoice_status         LIKE lcl_einv_def=>easy_einv_status-unsigned,
*           pattern                TYPE string,
*           serial                 TYPE string,
*           lookup_code            TYPE string,
    TYPES: ikey                   TYPE string,
           payment_method         TYPE string,
           arising_date           TYPE string, " Ngày tạo lập: Ngày phát sinh hóa đơn (mặc định là ngày hiện tại, chuỗiđịnh dạng dd/MM/yyyy)
*           issue_date          TYPE string, " Ngày phát hành
*           customer_name       TYPE string,
*           customer_code       TYPE string,
           currency_unit          TYPE string,
           exchange_rate          TYPE string,
           type                   TYPE string, "2 - Điều chỉnh tăng; 3 - Điều chỉnh giảm; 4 - Điều chỉnh thông tin
*           is_sent_tct_summary TYPE string,
*           tct_check_status    TYPE string,
*           tct_error_message   TYPE string,
*           tax_authority_code  TYPE string,
           total                  TYPE string,
           vat_rate               TYPE string,
           vat_rate_other         TYPE string,
           vat_amount             TYPE string,
           amount                 TYPE string,
           gross_value            TYPE string,
           gross_value_0          TYPE string,
           gross_value_5          TYPE string,
           gross_value_10         TYPE string,
           gross_value_n_declared TYPE string,
           gross_value_contractor TYPE string,
           vat_amount_0           TYPE string,
           vat_amount_5           TYPE string,
           vat_amount_10          TYPE string,
           vat_amount_n_declared  TYPE string,
           vat_amount_contractor  TYPE string,
           amount_0               TYPE string,
           amount_5               TYPE string,
           amount_10              TYPE string,
           amount_n_declared      TYPE string,
           amount_other           TYPE string,
           gross_value_8          TYPE string,
           vat_amount_8           TYPE string,
           amount_8               TYPE string,
           amount_in_words        TYPE string,
           products               TYPE tt_product.
    TYPES END OF ty_adjust_invoice.

    TYPES: BEGIN OF ty_adjust_invoice_object,
             adjust_inv TYPE ty_adjust_invoice,
           END OF ty_adjust_invoice_object.

    TYPES: BEGIN OF ty_adjust_invoice_req,
             xml_data TYPE string,
             serial   TYPE string,
             pattern  TYPE string,
             ikey     TYPE zeinv_ikey,
           END OF ty_adjust_invoice_req.

    TYPES  BEGIN OF ty_adjust_invoice_res.
    INCLUDE TYPE ty_base_response.
    TYPES: BEGIN OF data,
             serial   TYPE string,
             pattern  TYPE string,
             ikeys    TYPE STANDARD TABLE OF string WITH EMPTY KEY,
             invoices TYPE STANDARD TABLE OF ty_invoice_receive WITH EMPTY KEY,
*             key_invoice_msg TYPE string,
           END OF data,
           END OF ty_adjust_invoice_res.

* ------------------------------------------------------------------------------------------------
* Replace Invoice
* ------------------------------------------------------------------------------------------------

    TYPES BEGIN OF ty_replace_invoice.
    INCLUDE             TYPE ty_customer_info.
*    TYPES: invoice_status         LIKE lcl_einv_def=>easy_einv_status-unsigned,
*           pattern                TYPE string,
*           serial                 TYPE string,
*           lookup_code            TYPE string,
    TYPES: ikey                   TYPE string,
           payment_method         TYPE string,
           arising_date           TYPE string, " Ngày tạo lập: Ngày phát sinh hóa đơn (mặc định là ngày hiện tại, chuỗiđịnh dạng dd/MM/yyyy)
*           issue_date          TYPE string, " Ngày phát hành
*           customer_name       TYPE string,
*           customer_code       TYPE string,
           currency_unit          TYPE string,
           exchange_rate          TYPE string,
*           is_sent_tct_summary TYPE string,
*           tct_check_status    TYPE string,
*           tct_error_message   TYPE string,
*           tax_authority_code  TYPE string,
           total                  TYPE string,
           vat_rate               TYPE string,
           vat_rate_other         TYPE string,
           vat_amount             TYPE string,
           amount                 TYPE string,
           gross_value            TYPE string,
           gross_value_0          TYPE string,
           gross_value_5          TYPE string,
           gross_value_10         TYPE string,
           gross_value_n_declared TYPE string,
           gross_value_contractor TYPE string,
           vat_amount_0           TYPE string,
           vat_amount_5           TYPE string,
           vat_amount_10          TYPE string,
           vat_amount_n_declared  TYPE string,
           vat_amount_contractor  TYPE string,
           amount_0               TYPE string,
           amount_5               TYPE string,
           amount_10              TYPE string,
           amount_n_declared      TYPE string,
           amount_other           TYPE string,
           gross_value_8          TYPE string,
           vat_amount_8           TYPE string,
           amount_8               TYPE string,
           amount_in_words        TYPE string,
           products               TYPE tt_product.
    TYPES END OF ty_replace_invoice.

    TYPES: BEGIN OF ty_replace_invoice_object,
             replace_inv TYPE ty_replace_invoice,
           END OF ty_replace_invoice_object.

    TYPES: BEGIN OF ty_replace_invoice_req,
             xml_data TYPE string,
             serial   TYPE string,
             pattern  TYPE string,
             ikey     TYPE zeinv_ikey,
           END OF ty_replace_invoice_req.

    TYPES  BEGIN OF ty_replace_invoice_res.
    INCLUDE TYPE ty_base_response.
    TYPES: BEGIN OF data,
             serial   TYPE string,
             pattern  TYPE string,
             ikeys    TYPE STANDARD TABLE OF string WITH EMPTY KEY,
             invoices TYPE STANDARD TABLE OF ty_invoice_receive WITH EMPTY KEY,
*             key_invoice_msg TYPE string,
           END OF data,
           END OF ty_replace_invoice_res.


* TYPES: REQUEST, RESPONSE
* ------------------------------------------------------------------------------------------------
    TYPES:
      BEGIN OF ty_request,
        preview_invoice TYPE ty_preview_invoice_req,
        create_invoice  TYPE ty_create_invoice_req,
        get_invoice     TYPE ty_get_invoice_req,
        delete_invoice  TYPE ty_delete_invoice_req,
        adjust_invoice  TYPE ty_adjust_invoice_req,
        replace_invoice TYPE ty_replace_invoice_req,
      END OF ty_request,

      BEGIN OF ty_response,
        preview_invoice TYPE ty_preview_invoice_res,
        create_invoice  TYPE ty_create_invoice_res,
        get_invoice     TYPE ty_get_invoice_res,
        delete_invoice  TYPE ty_delete_invoice_res,
        adjust_invoice  TYPE ty_adjust_invoice_res,
        replace_invoice TYPE ty_replace_invoice_res,
      END OF ty_response.


* ------------------------------------------------------------------------------------------------
* TYPES: LOGGER
* ------------------------------------------------------------------------------------------------

    TYPES: tt_einv_log_entities TYPE TABLE FOR CREATE zr_einv_log,
           tt_einv_log          TYPE TABLE OF ztb_einv_log_v1.


* ------------------------------------------------------------------------------------------------
* TYPES: NAME MAPPINGS
* ------------------------------------------------------------------------------------------------
    CLASS-DATA: BEGIN OF name_mappings_request,
                  preview_invoice TYPE /ui2/cl_json=>name_mappings,
                  create_invoice  TYPE /ui2/cl_json=>name_mappings,
                  get_invoice     TYPE /ui2/cl_json=>name_mappings,
                  delete_invoice  TYPE /ui2/cl_json=>name_mappings,
                  adjust_invoice  TYPE /ui2/cl_json=>name_mappings,
                  replace_invoice TYPE /ui2/cl_json=>name_mappings,
                END OF name_mappings_request.
    CLASS-DATA: BEGIN OF name_mappings_response,
                  preview_invoice TYPE /ui2/cl_json=>name_mappings,
                  create_invoice  TYPE /ui2/cl_json=>name_mappings,
                  get_invoice     TYPE /ui2/cl_json=>name_mappings,
                  delete_invoice  TYPE /ui2/cl_json=>name_mappings,
                  adjust_invoice  TYPE /ui2/cl_json=>name_mappings,
                  replace_invoice TYPE /ui2/cl_json=>name_mappings,
                END OF name_mappings_response.

* -------------------------------------------------------------------------
* DECLARE
* -------------------------------------------------------------------------

    CLASS-DATA:
      BEGIN OF response_status,
        success      TYPE c VALUE '2',
        client_error TYPE c VALUE '4',
        server_error TYPE c VALUE '5',
      END OF response_status,

      BEGIN OF easy_einv_status,
        unsigned TYPE c VALUE '0', "Hoá đơn chưa có chữ ký số
        signed   TYPE c VALUE '1', "Hoá đơn có chữ ký số
        taxes    TYPE c VALUE '2', "Hoá đơn đã khai báo thuế
        replace  TYPE c VALUE '3', "Hoá đơn bị thay thế
        adjust   TYPE c VALUE '4', "Hoá đơn bị điều chỉnh
        cancel   TYPE c VALUE '5', "Hoá đơn bị huỷ

      END OF easy_einv_status.

* -------------------------------------------------------------------------
* METHODS
* -------------------------------------------------------------------------
    METHODS:
      constructor   IMPORTING i_company     TYPE zcompany_code,"ViHT9/15.04.2026/Update E-Invoice Easy connect company code

      get_preview_pdf
        IMPORTING i_param        TYPE ty_journal_entry
                  i_serial       TYPE zeinv_serial
                  i_data_invoice TYPE ty_invoice OPTIONAL
        EXPORTING es_response    TYPE ty_response-preview_invoice
                  es_error       TYPE ty_error
        RETURNING VALUE(r_pdf)   TYPE xstring,

      create_invoice
        IMPORTING i_data      TYPE ty_create_invoice
                  i_serial    TYPE zeinv_serial
        EXPORTING es_response TYPE ty_response-create_invoice
                  es_error    TYPE ty_error,
      adjust_invoice
        IMPORTING i_data      TYPE ty_adjust_invoice
                  i_serial    TYPE zeinv_serial
                  i_ikey_ref  TYPE zeinv_ikey
        EXPORTING es_response TYPE ty_response-adjust_invoice
                  es_error    TYPE ty_error,
      replace_invoice
        IMPORTING i_data      TYPE ty_replace_invoice
                  i_serial    TYPE zeinv_serial
                  i_ikey_ref  TYPE zeinv_ikey
        EXPORTING es_response TYPE ty_response-replace_invoice
                  es_error    TYPE ty_error,

      delete_invoice_draft
        IMPORTING i_ikey      TYPE zeinv_ikey
        EXPORTING es_response TYPE ty_base_response
                  es_error    TYPE ty_error,

      get_invoice_by_ikeys
        IMPORTING it_ikeys    TYPE ty_get_invoice_req-ikeys
        EXPORTING et_invoices TYPE tt_invoice_receive
                  es_error    TYPE ty_error,

      job_update_invoice_no
        IMPORTING is_journal_entry   TYPE ty_journal_entry
                  is_invoice_receive TYPE ty_invoice_receive
                  iv_commit_flag     TYPE abap_bool DEFAULT abap_false
        EXPORTING es_error           TYPE ty_error,

      update_invoice
        IMPORTING is_journal_entry   TYPE ty_journal_entry
                  is_invoice_receive TYPE ty_invoice_receive
                  iv_commit_flag     TYPE abap_bool DEFAULT abap_false
        EXPORTING es_error           TYPE ty_error,

      get_log
        RETURNING VALUE(rs_log) TYPE LINE OF tt_einv_log,

      get_logs
        CHANGING rt_log TYPE tt_einv_log,


      health_check
        IMPORTING iv_url     TYPE string
                  iv_user    TYPE string
                  iv_pass    TYPE string
        EXPORTING ev_success TYPE abap_boolean
                  ev_message TYPE string.
    ...

  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS:

      BEGIN OF c_connection,
*        comm_scenario       TYPE string VALUE 'Z_SCEN_CX',
*        outbound_service    TYPE string VALUE 'Z_OUTBOUND_CX_REST',
*        comm_system_id      TYPE string VALUE 'ZCX',
*        api_user            TYPE string VALUE 'api',
*        api_pass            TYPE string VALUE 'Api@3603646085',
*        url                 TYPE string VALUE 'http://3603646085.softdreams.vn',
        api_preview_invoice TYPE string VALUE '/api/publish/previewInvoice',
        api_create_invoice  TYPE string VALUE '/api/publish/importInvoice',
        api_get_invoice     TYPE string VALUE '/api/publish/getInvoicesByIkeys',
        api_delete_invoice  TYPE string VALUE '/api/business/removeUnsignedInvoice',
        api_adjust_invoice  TYPE string VALUE '/api/business/importUnsignedAdjustment',
        api_replace_invoice TYPE string VALUE '/api/business/importUnsignedReplacement',

      END OF c_connection.

    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mo_client           TYPE REF TO if_web_http_client
      .
    DATA:
      mv_response_message TYPE string,
      mv_url              TYPE string,
      mt_einv_log         TYPE tt_einv_log,
      ms_einv_log         LIKE LINE OF mt_einv_log
      .

    DATA: BEGIN OF ms_connection,
            api_user TYPE string,
            api_pass TYPE string,
            url      TYPE string,
          END OF ms_connection.

    METHODS __get_request
      RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request.
    METHODS __execute
      IMPORTING
                i_method           TYPE if_web_http_client=>method
      RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.
    METHODS __close_request.

    ..

    METHODS:
      preview_invoice
        IMPORTING i_data      TYPE ty_invoice
                  i_serial    TYPE zeinv_serial
        EXPORTING es_response TYPE ty_response-preview_invoice
                  es_error    TYPE ty_error
        ,
      get_connection_info
      IMPORTING i_company     TYPE zcompany_code "ViHT9/15.04.2026/Update E-Invoice Easy connect company code
        RETURNING
          VALUE(r_result) LIKE ms_connection

        ...

ENDCLASS.



CLASS ZCL_EINVOICE IMPLEMENTATION.


  METHOD adjust_invoice.
    DATA ex_message         TYPE string.

    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-adjust_invoice.
    DATA response_structure  TYPE ty_response-adjust_invoice.
    DATA base_response  TYPE ty_base_response.
    DATA lv_xml_data TYPE string.
    DATA lv_uri_path TYPE string.
    DATA: ls_invoice_req TYPE ty_adjust_invoice_object.

    TRY.
        ls_invoice_req = VALUE #( adjust_inv = i_data ).
        lv_uri_path = c_connection-api_adjust_invoice.
        lv_xml_data = lcl_util_hdl=>abap2xml( ls_invoice_req ).
        request_structure = VALUE #(
            xml_data = lv_xml_data
            pattern = i_serial
            serial = ''
            ikey = i_ikey_ref
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-adjust_invoice ).
        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( lv_uri_path ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-adjust_invoice
            CHANGING
              data             = response_structure
          ).


        CASE response_structure-status.
          WHEN '2'.
            "Success
          WHEN '4' OR '5'.
            "error client
            es_error = VALUE #( message = |[{ response_structure-error_code }] { response_structure-message }|
                                code    = response_structure-error_code ).
          WHEN OTHERS.
            es_error = VALUE #( message = |[HttpDesc] { http_status-reason }|
                                code    = http_status-code ).
        ENDCASE.

        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = ls_invoice_req-adjust_inv-ikey
                               zdomain     = ms_connection-url
                               uri_path    = lv_uri_path
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json "cl_web_http_utility=>escape_url( response_json )
*                               field_ext_1 = lv_xml_data
                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               response_filename = |{ lv_timestamp }_response_body.json|
                               response_mimetype = 'application/json' ).

        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).
        es_response = response_structure.
      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.


  ENDMETHOD.


  METHOD constructor.
    DATA: ls_name_mappings TYPE lcl_api_hdl=>ty_name_mappings.

    ls_name_mappings = lcl_api_hdl=>get_name_mappings( ).
    name_mappings_request = CORRESPONDING #( ls_name_mappings-request ).
    name_mappings_response = CORRESPONDING #( ls_name_mappings-response ).

    ms_connection = get_connection_info( i_company = i_company )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    IF ms_connection IS INITIAL.
      mv_response_message = 'Connection data not found'.
    ENDIF.

  ENDMETHOD.


  METHOD create_invoice.
    DATA ex_message         TYPE string.

    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-create_invoice.
    DATA response_structure  TYPE ty_response-create_invoice.
    DATA base_response  TYPE ty_base_response.
    DATA lv_xml_data TYPE string.
    DATA lv_uri_path TYPE string.


    DATA ls_invoice TYPE ty_invoice.
    DATA ls_data_invoice TYPE zcl_einvoice=>ty_preview_invoice.
    DATA ls_invoice_req            LIKE ls_data_invoice.
    DATA lt_invoice_inv            LIKE ls_invoice_req-invoices-inv.
    DATA ls_invoice_inv            LIKE LINE OF lt_invoice_inv.

    TRY.

        ls_invoice = i_data.
        ls_invoice_inv = VALUE #( invoice = ls_invoice ).
        APPEND ls_invoice_inv TO lt_invoice_inv.
        ls_invoice_req = VALUE #( invoices = VALUE #( inv = lt_invoice_inv ) ).

        lv_uri_path = c_connection-api_create_invoice.
        lv_xml_data = lcl_util_hdl=>abap2xml( ls_invoice_req ).
        request_structure = VALUE #(
            xml_data = lv_xml_data
            pattern = i_serial
            serial = ''
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-create_invoice ).
        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( lv_uri_path ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-create_invoice
            CHANGING
              data             = response_structure
          ).


        CASE response_structure-status.
          WHEN '2'.
            "Success
          WHEN '4' OR '5'.
            "error client
            es_error = VALUE #( message = |[{ response_structure-error_code }] { response_structure-message }|
                                code    = response_structure-error_code ).
          WHEN OTHERS.
            es_error = VALUE #( message = |[HttpDesc] { http_status-reason }|
                                code    = http_status-code ).
        ENDCASE.

        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = ls_invoice-ikey
                               zdomain     = ms_connection-url
                               uri_path    = lv_uri_path
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json "cl_web_http_utility=>escape_url( response_json )
*                               field_ext_1 = lv_xml_data
                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               response_filename = |{ lv_timestamp }_response_body.json|
                               response_mimetype = 'application/json'
                               ).

        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).
        es_response = response_structure.
      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.

  ENDMETHOD.


  METHOD delete_invoice_draft.
    DATA ex_message         TYPE string.

    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-delete_invoice.
    DATA response_structure  TYPE ty_response-delete_invoice.


    DATA lv_uri_path TYPE string.

    TRY.

        lv_uri_path = c_connection-api_delete_invoice.
        request_structure = VALUE #(
            ikey = i_ikey
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-delete_invoice ).
        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( lv_uri_path ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-delete_invoice
            CHANGING
              data             = response_structure
          ).


        CASE response_structure-status.
          WHEN '2'.
            "Success
          WHEN '4' OR '5'.
            "error client
            es_error = VALUE #( message = |[{ response_structure-error_code }] { response_structure-message }|
                                code    = response_structure-error_code ).
          WHEN OTHERS.
            es_error = VALUE #( message = |[HttpDesc] { http_status-reason }|
                                code    = http_status-code ).
        ENDCASE.

        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = i_ikey
                               zdomain     = ms_connection-url
                               uri_path    = lv_uri_path
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json "cl_web_http_utility=>escape_url( response_json )
                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               response_filename = |{ lv_timestamp }_response_body.json|
                               response_mimetype = 'application/json'
                              ).
        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).
        es_response = response_structure.
      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.

  ENDMETHOD.


  METHOD get_connection_info.
    DATA: ls_connection_info LIKE ms_connection.

    SELECT SINGLE uuid,
                  company_code,
                  zdomain,
                  user_int,
                  pass_int,
    is_active

      FROM ztb_einv_connect AS connect
      WHERE user_int IS NOT INITIAL AND pass_int IS NOT INITIAL AND zdomain IS NOT INITIAL AND is_active = @abap_true and company_code = @i_company"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
      INTO @DATA(ls_connect).

    ls_connection_info-url      = ls_connect-zdomain.
    ls_connection_info-api_user = ls_connect-user_int.
    ls_connection_info-api_pass = zbp_r_einv_connect=>decode_credentials( CONV #( ls_connect-pass_int ) ).

    r_result = ls_connection_info.

  ENDMETHOD.


  METHOD get_invoice_by_ikeys.
    DATA ex_message         TYPE string.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-get_invoice.
    DATA response_structure  TYPE ty_response-get_invoice.
    DATA base_response  TYPE ty_base_response.
    DATA lv_uri_path TYPE string.

    TRY.

        "Call get invoice status by ikey

        lv_uri_path = c_connection-api_get_invoice.
        request_structure = VALUE #(
            ikeys = it_ikeys
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-get_invoice ).
        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( lv_uri_path ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-get_invoice
            CHANGING
              data             = response_structure
          ).


        CASE response_structure-status.
          WHEN '2'.
            "Success
          WHEN '4' OR '5'.
            "error client
            es_error = VALUE #( message = |[{ response_structure-error_code }] { response_structure-message }|
                                code    = response_structure-error_code ).
          WHEN OTHERS.
            es_error = VALUE #( message = |[HttpDesc] { http_status-reason }|
                                code    = http_status-code ).
        ENDCASE.

        DATA: lt_string TYPE string_table.
        lt_string = it_ikeys.

        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = xco_cp=>strings( lt_string )->join( ',' )->value
                               zdomain     = ms_connection-url
                               uri_path    = lv_uri_path
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json "cl_web_http_utility=>escape_url( response_json )

                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               response_filename = |{ lv_timestamp }_response_body.json|
                               response_mimetype = 'application/json'
                              ).

        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).
        et_invoices = response_structure-data-invoices.
      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.

  ENDMETHOD.


  METHOD get_log.
    rs_log = ms_einv_log.
  ENDMETHOD.


  METHOD get_logs.
    rt_log = mt_einv_log.
  ENDMETHOD.


  METHOD get_preview_pdf.
    DATA ls_response TYPE ty_response-preview_invoice.
    DATA ls_error    TYPE ty_error.
    preview_invoice( EXPORTING i_data      = i_data_invoice
                               i_serial = i_serial
                     IMPORTING es_response = ls_response
                               es_error    = ls_error ).

    es_error = ls_error.
    es_response = ls_response.
    r_pdf = ls_response-pdf_xstring.
  ENDMETHOD.


  METHOD health_check.
    DATA:
      lo_http_destination TYPE REF TO if_http_destination,
      lo_client           TYPE REF TO if_web_http_client,
      lo_request          TYPE REF TO if_web_http_request,
      lo_response         TYPE REF TO if_web_http_response
      .
    TRY.

        lo_http_destination = cl_http_destination_provider=>create_by_url( i_url = iv_url ).
        lo_client = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ).

        lo_request = lo_client->get_http_request( ).
        lo_request->set_header_fields(
            VALUE #(
*          ( name = if_web_http_header=>accept       value = if_web_http_header=>accept_application_json )
                     ( name = if_web_http_header=>content_type value = if_web_http_header=>accept_application_json )
                     ( name  = 'Authentication'
                       value = lcl_util_hdl=>generate_token( i_user = iv_user
                                                             i_pass = iv_pass ) ) ) ).


        "lo_request->set_uri_path( lv_uri_path ).
        "lo_request->set_text( request_json ).

        " Send and receive Response
        lo_response = lo_client->execute( i_method = if_web_http_client=>get ).

        DATA(res_json) = lo_response->get_text( ).
        DATA(ls_http_status) = lo_response->get_status( ).

        ev_success = abap_true.
        ev_message = |health_check: ok|.
        IF ls_http_status-code <> 200.
          ev_success = abap_false.
          ev_message = |health_check: { ls_http_status-reason }|.
        ENDIF.
        lo_client->close( ).
      CATCH cx_root INTO DATA(exc).
        ev_message = |__health_check: { exc->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
*    lcl_api_hdl=>__init_name_mapping_abap2json( ).
*    DATA: ls_data TYPE lcl_api_hdl=>ty_preview_invoice.
*
*    DATA: invoice LIKE LINE OF ls_data-invoices-inv,
*          product LIKE LINE OF invoice-invoice-products.
*
*    invoice-invoice-products = VALUE #(
*        ( product = VALUE #( ) )
*        ( product = VALUE #( ) )
*    ).
*
*    ls_data-invoices-inv = VALUE #(
*        ( CORRESPONDING #( invoice ) )
*        ( CORRESPONDING #( invoice ) )
*    ).

*    DATA(lv_json) = lcl_util_hdl=>abap2json(
*      EXPORTING
*        ia_abap          = ls_data
*        it_name_mappings = lcl_api_hdl=>name_mappings_request-preview_invoice

*    DATA: lv_xml TYPE string.
*
*    lv_xml = lcl_util_hdl=>json2xml(
*       EXPORTING
*         iv_json     = lv_json
*     ).
*
*    out->write( lv_json ).
*    out->write( |-------------------| ).
*    out->write( lv_xml ).

  ENDMETHOD.


  METHOD job_update_invoice_no.

    DATA: lt_je         TYPE TABLE FOR ACTION IMPORT i_journalentrytp~change,
          lv_invoice_no TYPE string,
          lv_pattern    TYPE string.

    APPEND INITIAL LINE TO lt_je ASSIGNING FIELD-SYMBOL(<je>).

    lv_pattern = is_invoice_receive-pattern.
    lv_invoice_no = is_invoice_receive-no.
    CONDENSE: lv_pattern, lv_invoice_no.

* Header Control
    DATA ls_header_control LIKE <je>-%param-%control.

*ls_header_control-documentheadertext = if_abap_behv=>mk-on.
    ls_header_control-documentreferenceid = if_abap_behv=>mk-on.

*Data
    <je>-accountingdocument = is_journal_entry-accounting_document.
    <je>-fiscalyear         = is_journal_entry-fiscal_year.
    <je>-companycode        = is_journal_entry-company_code.
    <je>-%param             = VALUE #( documentreferenceid = |{ lv_pattern }.{ lv_invoice_no }|
                                       %control            = ls_header_control ).

    MODIFY ENTITIES OF i_journalentrytp
    ENTITY journalentry
    EXECUTE change FROM lt_je
    FAILED DATA(ls_failed_deep)
    REPORTED DATA(ls_reported_deep)
    MAPPED DATA(ls_mapped_deep).

    IF ls_failed_deep IS NOT INITIAL.
      es_error-code = '999'.
      es_error-message = 'Entities i_journalentrytp error ' && ls_reported_deep-journalentry[ 1 ]-%msg->if_message~get_text( ).

    ENDIF.

    IF iv_commit_flag = abap_true.
      IF ls_failed_deep IS NOT INITIAL.
        ROLLBACK ENTITIES.
      ELSE.
        COMMIT ENTITIES BEGIN
        RESPONSE OF i_journalentrytp
        FAILED DATA(lt_commit_failed)
        REPORTED DATA(lt_commit_reported).
        COMMIT ENTITIES END.
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD preview_invoice.
    " TODO: variable is assigned but never used (ABAP cleaner)
    DATA ex_message         TYPE string.
    DATA lv_uuid TYPE sysuuid_x16.

    DATA lv_binary_xstring TYPE xstring.
    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-preview_invoice.
    DATA response_structure  TYPE ty_base_response.
    DATA lv_xml_data TYPE string.

    DATA ls_invoice TYPE ty_invoice.
    DATA ls_data_invoice TYPE zcl_einvoice=>ty_preview_invoice.
    DATA ls_invoice_req            LIKE ls_data_invoice.
    DATA lt_invoice_inv            LIKE ls_invoice_req-invoices-inv.
    DATA ls_invoice_inv            LIKE LINE OF lt_invoice_inv.

*    DATA response_structure TYPE ty_request-preview_invoice.

    TRY.

*        mv_url = c_connection-url && c_connection-api_preview_invoice.

*        lv_xml_data = lcl_util_hdl=>get_xml_data_example( ).

        ls_invoice = i_data.
        ls_invoice_inv = VALUE #( invoice = ls_invoice ).
        APPEND ls_invoice_inv TO lt_invoice_inv.
        ls_invoice_req = VALUE #( invoices = VALUE #( inv = lt_invoice_inv ) ).

        lv_xml_data = lcl_util_hdl=>abap2xml( ls_invoice_req ).
        request_structure = VALUE #(
            xml_data = lv_xml_data
            pattern = i_serial
            serial = ''
            option = '1' " 0 - HTML; 1 - PDF
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-preview_invoice ).

        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( c_connection-api_preview_invoice ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        IF http_status-code = 200.

          " File Response (file pdf)
          " Get binary data: format hex string
          lv_binary_xstring = response_http->get_binary( ).

          "Base64 Encode Hex string
*          DATA(lv_base64_encoding) = xco_cp=>xstring( lv_binary_xstring
*            )->as_string(  xco_cp_binary=>text_encoding->base64
*            )->value.

          es_response-pdf_xstring = lv_binary_xstring.
          CLEAR: response_json.
        ELSE.


          /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-preview_invoice
            CHANGING
              data             = response_structure
          ).
          es_error-code = response_structure-error_code.
          es_error-message = |EasyInv { response_structure-message }|.
*          es_error-code = '000'. "Error temp
*          es_error-message = 'Đã có lỗi xảy ra'.

        ENDIF.


        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = ls_invoice-ikey
                               zdomain     = ms_connection-url
                               uri_path    = c_connection-api_preview_invoice
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json
*                               field_ext_1 = lv_xml_data
                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               ).
        IF http_status-code <> 200 and lv_binary_xstring IS INITIAL.
          ms_einv_log-response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.
          ms_einv_log-response_filename = |{ lv_timestamp }_response_body.json|.
          ms_einv_log-response_mimetype = 'application/json'.

        ENDIF.

        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).

        DATA(lv_entities_message) = lcl_logger_hdl=>get_error_entites( ).
        IF lv_entities_message IS NOT INITIAL.
          es_error-message = lv_entities_message.
          es_error-code = '999'.
        ENDIF.

      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.
  ENDMETHOD.


  METHOD replace_invoice.
    DATA ex_message         TYPE string.

    DATA request_http       TYPE REF TO if_web_http_request.
    DATA response_http      TYPE REF TO if_web_http_response.
    DATA http_status        TYPE if_web_http_response=>http_status.

    DATA request_json       TYPE string.
    DATA response_json      TYPE string.
    DATA request_structure  TYPE ty_request-replace_invoice.
    DATA response_structure  TYPE ty_response-replace_invoice.
    DATA base_response  TYPE ty_base_response.
    DATA lv_xml_data TYPE string.
    DATA lv_uri_path TYPE string.
    DATA: ls_invoice_req TYPE ty_replace_invoice_object.

    TRY.

        ls_invoice_req = VALUE #( replace_inv = i_data ).
        lv_uri_path = c_connection-api_replace_invoice.
        lv_xml_data = lcl_util_hdl=>abap2xml( ls_invoice_req ).
        request_structure = VALUE #(
            xml_data = lv_xml_data
            pattern = i_serial
            serial = ''
            ikey = i_ikey_ref
        ).

        request_json = /ui2/cl_json=>serialize( data          = request_structure
                                                name_mappings = name_mappings_request-replace_invoice ).
        " Create request
        request_http = __get_request( ).
        request_http->set_uri_path( lv_uri_path ).
        request_http->set_text( request_json ).

        " Send and receive Response
        response_http = __execute( i_method = if_web_http_client=>post ).
        response_json = response_http->get_text( ).
        http_status = response_http->get_status( ).

        /ui2/cl_json=>deserialize(
            EXPORTING
              json             = response_json
              name_mappings    = name_mappings_response-replace_invoice
            CHANGING
              data             = response_structure
          ).


        CASE response_structure-status.
          WHEN '2'.
            "Success
          WHEN '4' OR '5'.
            "error client
            es_error = VALUE #( message = |[{ response_structure-error_code }] { response_structure-message }|
                                code    = response_structure-error_code ).
          WHEN OTHERS.
            es_error = VALUE #( message = |[HttpDesc] { http_status-reason }|
                                code    = http_status-code ).
        ENDCASE.

        GET TIME STAMP FIELD DATA(lv_timestamp).
        "Fill log
        ms_einv_log = VALUE #( ikey        = ls_invoice_req-replace_inv-ikey
                               zdomain     = ms_connection-url
                               uri_path    = lv_uri_path
                               http_code   = http_status-code
*                               request     = request_json
*                               response    = response_json "cl_web_http_utility=>escape_url( response_json )
*                               field_ext_1 = lv_xml_data
                               request_attachment = xco_cp=>string( condense( request_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               request_filename = |{ lv_timestamp }_request_body.json|
                               request_mimetype = 'application/json'
                               response_attachment = xco_cp=>string( condense( response_json ) )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
                               response_filename = |{ lv_timestamp }_response_body.json|
                               response_mimetype = 'application/json'
                               ).

        APPEND ms_einv_log TO mt_einv_log.
        CLEAR ms_einv_log.
        " Close request and write log
        __close_request( ).
        es_response = response_structure.
      CATCH cx_root INTO DATA(exc).
        ex_message = exc->get_text( ).
        es_error-exception = abap_true.
        es_error-message = ex_message.
    ENDTRY.

  ENDMETHOD.


  METHOD update_invoice.
    DATA: lt_ec         TYPE TABLE FOR UPDATE zr_einv_copilot,
          lv_invoice_no TYPE string.
    APPEND INITIAL LINE TO lt_ec ASSIGNING FIELD-SYMBOL(<ec>).

    <ec>-accountingdocument = is_journal_entry-accounting_document.
    <ec>-fiscalyear         = is_journal_entry-fiscal_year.
    <ec>-companycode        = is_journal_entry-company_code.
    <ec>-sapstatus = is_invoice_receive-invoice_status.
    <ec>-invoiceno = is_invoice_receive-no.
    <ec>-message = |Status update by refresh button|.

    MODIFY ENTITIES OF zr_einv_copilot
           ENTITY invoicecopilot
           UPDATE FIELDS ( sapstatus invoiceno message )
           WITH lt_ec
           REPORTED DATA(reported_update)
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(mapped_update)
           FAILED DATA(failed_update).


    IF lines( failed_update-invoicecopilot ) > 0.
      LOOP AT reported_update-invoicecopilot INTO DATA(ls_rp).
        es_error-code = '999'.
        es_error-message = ls_rp-%msg->if_message~get_text( ).
      ENDLOOP.
    ENDIF.

    IF iv_commit_flag = abap_true.
      IF lines( failed_update-invoicecopilot ) > 0.
        ROLLBACK ENTITIES.
      ELSE.
        COMMIT ENTITIES BEGIN
        RESPONSE OF zr_einv_copilot
        FAILED DATA(lt_commit_failed)
        REPORTED DATA(lt_commit_reported).
        COMMIT ENTITIES END.
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD __close_request.
    TRY.
        IF mo_client IS BOUND.
          mo_client->close( ).
        ENDIF.

      CATCH cx_root INTO DATA(exc).
        mv_response_message = |__close_request: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD __execute.
    TRY.
        ro_response = mo_client->execute( i_method = i_method ).

      CATCH cx_root INTO DATA(exc).
        mv_response_message = |__execute: { exc->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.


  METHOD __get_request.
    TRY.
        IF mo_client IS NOT INITIAL AND mo_client IS NOT BOUND.
          mo_client->close( ).
        ENDIF.
*        mo_http_destination = cl_http_destination_provider=>create_by_comm_arrangement(
*          comm_scenario  = CONV #( c_connection-comm_scenario )
*          service_id     = CONV #( c_connection-outbound_service )
*          comm_system_id = CONV #( c_connection-comm_system_id )
*        ).

        mo_http_destination = cl_http_destination_provider=>create_by_url( i_url = ms_connection-url ).
        mo_client = cl_web_http_client_manager=>create_by_http_destination( mo_http_destination ).

        ro_request = mo_client->get_http_request( ).
        ro_request->set_header_fields(
            VALUE #(
*          ( name = if_web_http_header=>accept       value = if_web_http_header=>accept_application_json )
                     ( name = if_web_http_header=>content_type value = if_web_http_header=>accept_application_json )
                     ( name  = 'Authentication'
                       value = lcl_util_hdl=>generate_token( i_user = ms_connection-api_user
                                                             i_pass = ms_connection-api_pass ) ) ) ).

      CATCH cx_root INTO DATA(exc).
        mv_response_message = |__get_request: { exc->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
