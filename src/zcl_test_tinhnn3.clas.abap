CLASS zcl_test_tinhnn3 DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.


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
    INCLUDE TYPE ty_customer_info.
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

    DATA lo_out TYPE REF TO if_oo_adt_classrun_out.

    DATA: BEGIN OF name_mappings_request,
            preview_invoice TYPE /ui2/cl_json=>name_mappings,
          END OF name_mappings_request.

    CONSTANTS:
      BEGIN OF mc_connection,

        comm_scenario    TYPE string VALUE 'ZSCEN_EINVOICE',
        outbound_service TYPE string VALUE 'ZOB_EINV_REST',
        comm_system_id   TYPE string VALUE 'ZEINVOICE',
        BEGIN OF api,
          view_invoice TYPE string VALUE '/api/publish/viewInvoice',
        END OF api,
      END OF mc_connection.

    METHODS abap2json.
    METHODS gen_token_invoice.
    METHODS __init_name_mapping_abap2json.
    METHODS dynamic_data

      IMPORTING i_data       TYPE any
                i_kind_type  TYPE c OPTIONAL
      EXPORTING
                io_writer    TYPE REF TO if_sxml_writer
      CHANGING  c_components TYPE cl_abap_structdescr=>component_table OPTIONAL
                co_writer    TYPE REF TO if_sxml_writer OPTIONAL.
    CLASS-METHODS get_service
      IMPORTING i_service_key TYPE string
                i_locale      TYPE string OPTIONAL
                i_company     TYPE string OPTIONAL
      RETURNING VALUE(ro_obj) TYPE REF TO object.
ENDCLASS.



CLASS ZCL_TEST_TINHNN3 IMPLEMENTATION.


  METHOD abap2json.
    lo_out->write( 'Hello World!' ).

  ENDMETHOD.


  METHOD dynamic_data.

    DATA: lo_table_descr      TYPE REF TO cl_abap_tabledescr,
          lo_struct_descr     TYPE REF TO cl_abap_structdescr,
          lo_struct_descr1    TYPE REF TO cl_abap_structdescr,
          lo_line_type        TYPE REF TO cl_abap_typedescr,
          lt_components       TYPE cl_abap_structdescr=>component_table,
          lt_components_child TYPE cl_abap_structdescr=>component_table,
          ls_component        TYPE cl_abap_structdescr=>component,
          lo_data_descr       TYPE REF TO cl_abap_datadescr,
          lv_abap_type_kind   TYPE abap_typekind.

    DATA: lv_field_name_mapping TYPE string,
          lv_row_index          TYPE i.
    FIELD-SYMBOLS: <lv_field> TYPE any.

    TRY.

        IF i_kind_type = cl_abap_typedescr=>typekind_table OR i_kind_type = cl_abap_typedescr=>kind_table.
          lo_table_descr ?= cl_abap_typedescr=>describe_by_data( i_data ).
          lo_line_type = lo_table_descr->get_table_line_type( ).
          lo_struct_descr ?= lo_line_type.
        ELSE.

          lo_struct_descr ?= cl_abap_typedescr=>describe_by_data( i_data ).
        ENDIF.


        lt_components = lo_struct_descr->get_components( ).
        LOOP AT lt_components INTO ls_component.
          lv_row_index = sy-tabix.

          CASE i_kind_type.
            WHEN cl_abap_typedescr=>typekind_table OR cl_abap_typedescr=>kind_table.
              LOOP AT i_data ASSIGNING FIELD-SYMBOL(<lfs_struct>).
                dynamic_data(
                  EXPORTING
                    i_data       = <lfs_struct>
                    i_kind_type  = cl_abap_typedescr=>typekind_struct2
                    CHANGING co_writer = co_writer
                ).
              ENDLOOP.

          ENDCASE.

          CHECK i_kind_type <> cl_abap_typedescr=>typekind_table AND
                i_kind_type <> cl_abap_typedescr=>kind_table.


          IF ls_component-as_include = abap_true.
            lo_struct_descr1 ?= ls_component-type.
*            APPEND LINES OF lo_struct_descr1->get_components( ) TO lt_components.
            lv_row_index += 1.
            INSERT LINES OF  lo_struct_descr1->get_components( ) INTO lt_components INDEX lv_row_index.
            CONTINUE.
          ENDIF.

          CHECK ls_component-name IS NOT INITIAL.
          lv_field_name_mapping = name_mappings_request-preview_invoice[ abap = to_lower( ls_component-name ) ]-json.
          co_writer->open_element( name = lv_field_name_mapping ).

          ASSIGN COMPONENT ls_component-name OF STRUCTURE i_data TO <lv_field>.
          CHECK <lv_field> IS ASSIGNED.

          CASE ls_component-type->type_kind.

            WHEN cl_abap_typedescr=>typekind_struct1 OR cl_abap_typedescr=>typekind_struct2.

              dynamic_data(
                EXPORTING
                  i_data       = <lv_field>
                  i_kind_type  = ls_component-type->type_kind
                    CHANGING co_writer = co_writer
              ).

            WHEN cl_abap_typedescr=>typekind_table OR cl_abap_typedescr=>kind_table.
              dynamic_data(
                    EXPORTING
                      i_data       = <lv_field>
                      i_kind_type  = ls_component-type->type_kind
                    CHANGING co_writer = co_writer
                  ).


            WHEN cl_abap_typedescr=>typekind_string
                OR cl_abap_typedescr=>typekind_num
                OR cl_abap_typedescr=>typekind_int
                OR cl_abap_typedescr=>typekind_int1
                OR cl_abap_typedescr=>typekind_int2
                OR cl_abap_typedescr=>typekind_int8.

              co_writer->write_value( <lv_field> ).

          ENDCASE.


          co_writer->close_element( ).
          "ls_component-name
          "<lv_field>
          "ls_component-type->type_kind
        ENDLOOP.


      CATCH cx_sxml_state_error INTO DATA(lx_sxml_error).
        DATA(lv_error_message) = lx_sxml_error->get_text( ).

      CATCH cx_sxml_name_error INTO DATA(lx_sxml_name_error).
        DATA(lv_error_message_1) = lx_sxml_name_error->get_text( ).
    ENDTRY.

  ENDMETHOD.


  METHOD gen_token_invoice.
    DATA: lv_user TYPE string VALUE 'api',
          lv_pass TYPE string VALUE 'Api@3603646085'.
    DATA: lv_method             TYPE string VALUE 'POST',
          lv_timestamp          TYPE char13,
          lv_nonce              TYPE string,
          lv_signature_raw_data TYPE string,
          lv_signature          TYPE string,
          lv_token              TYPE string.

    lv_timestamp = lcl_epoch=>get_time( ).

    DATA(uuid_c32) = xco_cp=>uuid( )->as( xco_cp_uuid=>format->c32 )->value.
    lv_nonce = uuid_c32.

    lv_signature_raw_data = |{ lv_method }{ lv_timestamp }{ lv_nonce }|.


    DATA(algorithm) = xco_cp_hash=>algorithm->for( 'MD5' ).
    "Base64 encoding from WordArray of Hash MD5
    "Encode dữ liệu binary sau khi hash md5, không phải giá trị hash md5 là dạng HEX
    lv_signature = xco_cp=>string( lv_signature_raw_data
                        )->as_xstring( algorithm
                        )->as_string( xco_cp_binary=>text_encoding->base64
                        )->value.

    lv_token = xco_cp=>strings(
        VALUE #(
                    ( lv_signature )
                    ( lv_nonce )
                    ( CONV #( lv_timestamp ) )
                    ( lv_user )
                    ( lv_pass )
               )
    )->join( ':' )->value.
  ENDMETHOD.


  METHOD get_service.
    DATA: classname TYPE string VALUE '123'.
    CREATE OBJECT ro_obj TYPE (classname).
    DATA: lo_temp TYPE REF TO object.

    CREATE OBJECT lo_temp TYPE (classname).
    ro_obj = lo_temp.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    lo_out = out.

*CATCH cx_abap_context_info_error.
*    __init_name_mapping_abap2json( ).
*    DATA: ls_structure TYPE ty_preview_invoice.
*    DATA: lt_components TYPE cl_abap_structdescr=>component_table.
*
*
*    DATA: lv_error_message TYPE string.
*
*    DATA: invoice LIKE LINE OF ls_structure-invoices-inv,
*          product LIKE LINE OF invoice-invoice-products,
*          lt_inv  LIKE ls_structure-invoices-inv.
*
*    invoice-invoice-products = VALUE #(
*        ( product = VALUE #( ) )
*        ( product = VALUE #( ) )
*    ).
*
*
*    lt_inv = VALUE #( ( CORRESPONDING #( invoice ) ) ).
*    ls_structure-invoices-inv = VALUE #(
**        ( CORRESPONDING #( invoice ) )
**        ( CORRESPONDING #( invoice ) )
*          ( LINES OF lt_inv )
*    ).

*    DATA: lt_je  TYPE TABLE FOR ACTION IMPORT i_journalentrytp~change,
*          lv_cid TYPE abp_behv_cid.
*    TRY.
*        lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
*      CATCH cx_uuid_error.
*        ASSERT 1 = 0.
*    ENDTRY.
*    APPEND INITIAL LINE TO lt_je ASSIGNING FIELD-SYMBOL(<je>).
*
*
** Header Control
*    DATA ls_header_control LIKE <je>-%param-%control.
**ls_header_control-documentheadertext = if_abap_behv=>mk-on.
*    ls_header_control-documentreferenceid = if_abap_behv=>mk-on.
** Test Data
*    <je>-accountingdocument = '2560000008'.
*    <je>-fiscalyear         = '2025'.
*    <je>-companycode        = '1100'.
*    <je>-%param             = VALUE #( documentreferenceid = 'TEST'
*                                       %control            = ls_header_control ).
*
*    MODIFY ENTITIES OF i_journalentrytp
*    ENTITY journalentry
*    EXECUTE change FROM lt_je
*    FAILED DATA(ls_failed_deep)
*    REPORTED DATA(ls_reported_deep)
*    MAPPED DATA(ls_mapped_deep).
*
*    IF ls_failed_deep IS NOT INITIAL.
*      ROLLBACK ENTITIES.
*    ELSE.
*      COMMIT ENTITIES BEGIN
*      RESPONSE OF i_journalentrytp
*      FAILED DATA(lt_commit_failed)
*      REPORTED DATA(lt_commit_reported).
*      COMMIT ENTITIES END.
*    ENDIF.

*    DATA:
*        r_condition_status TYPE RANGE OF zeinv_easy_sts.
*
*    r_condition_status = VALUE #(
*        sign = 'I'
*        option = 'EQ'
*        ( low = zbp_r_einv_hdr=>mc_sap_status-waiting )
*    ).
*    "Get record has sap status  = waiting
*    SELECT
*        company_code,
*        fiscal_year,
*        accounting_document,
*        ikey,
*        invoice_no,
*        sap_status
*    FROM ztb_einv_hdr AS invoice
*    WHERE sap_status IN @r_condition_status
*    INTO TABLE @DATA(lt_invoices).
*
*    DATA: lt_ikeys TYPE TABLE OF string.
*    lt_ikeys = VALUE #( FOR invoice IN lt_invoices ( CONV #( invoice-ikey ) ) ).
*
*    DATA:
*      lo_api_invoice      TYPE REF TO zcl_einvoice,
*      lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
*      ls_invoice_receive  LIKE LINE OF lt_invoices_receive,
*      ls_error            TYPE zcl_einvoice=>ty_error,
*      ls_je               TYPE zcl_einvoice=>ty_journal_entry,
*      ls_invoice         LIKE LINE OF lt_invoices
*      .
*    lo_api_invoice = NEW #( ).
*
*    lo_api_invoice->get_invoice_by_ikeys(
*      EXPORTING
*        it_ikeys    = CONV #( lt_ikeys )
*      IMPORTING
*        et_invoices = lt_invoices_receive
*        es_error    = ls_error
*    ).
*
*
*    LOOP AT lt_ikeys into data(ikey).
**      TRY.
**          ls_invoice_receive = lt_invoices_receive[ ikey = ls_invoice-ikey ].
**        CATCH cx_sy_itab_line_not_found.
**          ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-deleted.
**          ls_invoice_receive-no = ''.
**      ENDTRY.
*      TRY.
*          ls_invoice_receive = lt_invoices_receive[ ikey = ikey ].
*        CATCH cx_sy_itab_line_not_found.
*          ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-deleted.
*          ls_invoice_receive-no = ''.
*      ENDTRY.
*
*     ls_invoice = lt_invoices[ ikey = ikey ].
*
*      IF ls_invoice-sap_status <> ls_invoice_receive-invoice_status.
*
*        ls_je = VALUE #(
*          company_code        = ls_invoice-company_code
*          fiscal_year         = ls_invoice-fiscal_year
*          accounting_document = ls_invoice-accounting_document
*        ).
*
*        clear ls_error.
*        lo_api_invoice->update_invoice(
*          EXPORTING
*            is_journal_entry   = ls_je
*            is_invoice_receive = ls_invoice_receive
*            iv_commit_flag = abap_true
*          IMPORTING
*            es_error           = ls_error
*        ).
*
*        check ls_error-code is initial.
*        check ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved.
*        "Update Document Reference ID
*
*        clear ls_error.
*        lo_api_invoice->job_update_invoice_no(
*          EXPORTING
*            is_journal_entry   = ls_je
*            is_invoice_receive = ls_invoice_receive
*          IMPORTING
*            es_error           = ls_error
*        ).
*
*
*      ENDIF.
*
*    ENDLOOP.

*    SELECT SINGLE field_ext_1
*    FROM ztb_einv_log
*    WHERE ikey = 'TZK100202511002530000018'
*    INTO @DATA(l_req_body).
*
*    DATA: content TYPE string.
*    DATA: content_xstring TYPE zattachment.
*
*    content_xstring = xco_cp=>string( l_req_body )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.
*    UPDATE ztb_einv_log SET request_attachment = @content_xstring,
*     request_filename = 'xml_invoice.xml',
*     request_mimetype = 'application/octet-stream'
*    WHERE ikey = 'TZK100202511002530000018'.
*select single file_content
*from ztb_service_atm
*where service_name = 'ZUI_EINV_CONNECT_O4' and ext = 'xml'
*into  @DATA(lv_file_content).
*
*    DATA: content_xstring TYPE zattachment.
*    replace all occurrences of cl_abap_char_utilities=>cr_lf in lv_file_content with space.
*    replace all occurrences of '<?xml version="1.0"?>' in lv_file_content with space.
*
*    content_xstring = xco_cp=>string( lv_file_content )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.
*
*    UPDATE ztb_service_atm
*    SET file_data = @content_xstring,
*     file_name = 'template_data.xml',
*     mime_type = 'application/xml'
*where service_name = 'ZUI_EINV_CONNECT_O4' and ext = 'xml'.

    "data(raw) = zbp_r_einv_connect=>decode_credentials( iv_encoded = 'cUtmM0JOSTZTdjVBX0FPQzEwMA==' ).
* ---------------------------------------------
*delete from ztb_log_barcode where mfg_order = '000000300030'.
*delete from ztb_logbarcode_d." where uuid is not INITIAL.
*
*delete from ztb_barcode_gen where mfg_order = '000000300030'.
*delete from ztb_barcodegen_d where manufacturingorder = '000000300022'." where uuid is not INITIAL.


*    SELECT
*        manufacturingorder,
*        mfgorderconfirmationgroup,
*        mfgorderconfirmation,
*        postingdate,
*        shiftdefinition,
*        confirmationyieldquantity,
*        confirmationunit,
*        CAST( 0 AS INT4 ) AS from_stt,
*        CAST( 0 AS INT4 ) AS to_stt,
*        CAST( 0 AS INT4 ) AS stt_lsx,
*        CAST( 0 AS INT4 ) AS stt_casx
*    FROM zi_mfg_order_confirmation
*    ORDER BY manufacturingorder, postingdate, shiftdefinition
*    INTO TABLE @DATA(lt_order_confirmation).
*
*    DATA: lt_temp LIKE lt_order_confirmation.
*    DATA: lt_result LIKE lt_order_confirmation.
*    DATA: lv_pre_total_qty TYPE int4.
*    DATA: lv_index LIKE sy-index,
*          lv_tabix LIKE sy-tabix.
*
*    LOOP AT lt_order_confirmation INTO DATA(ls_order_conf).
*      lt_temp = VALUE #( FOR ls_order IN lt_order_confirmation
*                         WHERE ( manufacturingorder = ls_order_conf-manufacturingorder )
*                         ( CORRESPONDING #( ls_order ) ) ).
*
*
*      LOOP AT lt_temp ASSIGNING FIELD-SYMBOL(<lfs_temp>).
*        lv_index = sy-index.
*        lv_tabix = sy-tabix.
*        IF lv_tabix = 1.
*          lv_pre_total_qty = 0.
*        ENDIF.
*        <lfs_temp>-stt_lsx = lv_pre_total_qty + 1.
*        <lfs_temp>-from_stt = lv_pre_total_qty + 1.
*        <lfs_temp>-to_stt = lv_pre_total_qty + <lfs_temp>-confirmationyieldquantity.
*
*        lv_pre_total_qty = <lfs_temp>-confirmationyieldquantity.
*      ENDLOOP.
*
*      APPEND LINES OF lt_temp TO lt_result.
*      delete lt_order_confirmation where manufacturingorder = ls_order_conf-manufacturingorder.
*
*    ENDLOOP.

*    DATA: lv_start_tstmp TYPE timestampl,
*          lv_end_tstmp   TYPE timestampl,
*          lv_duration    TYPE tzntstmpl.
*
*    GET TIME STAMP FIELD lv_start_tstmp.
*
*
*    GET TIME STAMP FIELD lv_end_tstmp.
*
*    " Tính thời gian (giây)
*    lv_duration = cl_abap_tstmp=>subtract(
*      tstmp1 = lv_end_tstmp
*      tstmp2 = lv_start_tstmp ).
*data:
*    lv_string type string.
*    lv_string = |API execution time: { lv_duration }s ({ lv_duration * 1000 }ms)|.
*out->write( lv_string ).
*data:
*    lv_object_id type string,
*    lv_object_id_xml type string.
*
*    lv_object_id = |ZGL05_{ sy-uname }|.
*    lv_object_id_xml = |ZGL05_XML_{ sy-uname }|.

*    delete from ztb_fi_pdf_draf where report_id = 'ZFA_ZGL05'."or object_id = @lv_object_id.
*    delete from ztb_fi_pdf_draf where report_id = 'ZFA_ZGL05' or object_id = @lv_object_id_xml.
*    delete from ztb_barcodegen_d." where report_id = 'ZFA_ZGL05'."or object_id = @lv_object_id.


*    READ ENTITIES OF i_producttp_2
*         ENTITY Product "productbasictext

*         ALL FIELDS WITH VALUE #( ( product = '000000000501000019'
*            TextObjectType = 'GRUN'
*            Language = 'E'
*         ) )
*    READ ENTITIES OF i_producttp_2
*ENTITY product BY \_productbasictext
*ALL FIELDS
*WITH VALUE #( ( product = '000000000501000019' ) )
*" TODO: variable is assigned but never used (ABAP cleaner)
*    RESULT DATA(lt_rs).

*           key Product,
*  key TextObjectType, PRODUCTBASICTEXT
*  key Language, E

*    DATA: lv_amount TYPE zde_amount.
*    lv_amount = '20060.40'.
*    DATA(lv_amount_to_words) = zcl_convert_amount_to_word=>excute( iv_amount   = lv_amount
*                                                             iv_currency = 'USD'
*                                                             iv_rate     = 1 "COND #( when ls_document-transactioncurrency = 'USD' then 1 ELSE 1 )
*                                                             iv_langu    = 'VI' ).
*    out->write( lv_amount ).
*    out->write( lv_amount_to_words ).
*    lv_amount = '20060.04'.
*    lv_amount_to_words = zcl_convert_amount_to_word=>excute( iv_amount   = lv_amount
*                                                             iv_currency = 'USD'
*                                                             iv_rate     = 1 "COND #( when ls_document-transactioncurrency = 'USD' then 1 ELSE 1 )
*                                                             iv_langu    = 'VI' ).
*    out->write( lv_amount ).
*    out->write( lv_amount_to_words ).
  ENDMETHOD.


  METHOD __init_name_mapping_abap2json.
*----------------------------------------------------------------------*
* Name Mapping Data
*----------------------------------------------------------------------*
    name_mappings_request-preview_invoice = VALUE #( ( abap = 'ikey' json = 'Ikey' )
                                                     ( abap = 'cus_code' json = 'CusCode' )
                                                     ( abap = 'buyer' json = 'Buyer' )
                                                     ( abap = 'cus_name' json = 'CusName' )
                                                     ( abap = 'email' json = 'Email' )
                                                     ( abap = 'email_cc' json = 'EmailCC' )
                                                     ( abap = 'cus_address' json = 'CusAddress' )
                                                     ( abap = 'cus_bank_name' json = 'CusBankName' )
                                                     ( abap = 'cus_bank_no' json = 'CusBankNo' )
                                                     ( abap = 'cus_phone' json = 'CusPhone' )
                                                     ( abap = 'cus_tax_code' json = 'CusTaxCode' )
                                                     ( abap = 'payment_method' json = 'PaymentMethod' )
                                                     ( abap = 'arising_date' json = 'ArisingDate' )
                                                     ( abap = 'exchange_rate' json = 'ExchangeRate' )
                                                     ( abap = 'currency_unit' json = 'CurrencyUnit' )
                                                     ( abap = 'products' json = 'Products' )
                                                     ( abap = 'total' json = 'Total' )
                                                     ( abap = 'vat_rate' json = 'VATRate' )
                                                     ( abap = 'vat_rate_other' json = 'VATRateOther' )
                                                     ( abap = 'vat_amount' json = 'VATAmount' )
                                                     ( abap = 'amount' json = 'Amount' )
                                                     ( abap = 'gross_value' json = 'GrossValue' )
                                                     ( abap = 'gross_value_0' json = 'GrossValue0' )
                                                     ( abap = 'gross_value_5' json = 'GrossValue5' )
                                                     ( abap = 'gross_value_10' json = 'GrossValue10' )
                                                     ( abap = 'gross_value_n_declared' json = 'GrossValueNDeclared' )
                                                     ( abap = 'gross_value_contractor' json = 'GrossValueContractor' )
                                                     ( abap = 'vat_amount_0' json = 'VatAmount0' )
                                                     ( abap = 'vat_amount_5' json = 'VatAmount5' )
                                                     ( abap = 'vat_amount_10' json = 'VatAmount10' )
                                                     ( abap = 'vat_amount_n_declared' json = 'VatAmountNDeclared' )
                                                     ( abap = 'vat_amount_contractor' json = 'VatAmountContractor' )
                                                     ( abap = 'amount_0' json = 'Amount0' )
                                                     ( abap = 'amount_5' json = 'Amount5' )
                                                     ( abap = 'amount_10' json = 'Amount10' )
                                                     ( abap = 'amount_n_declared' json = 'AmountNDeclared' )
                                                     ( abap = 'amount_other' json = 'AmountOther' )
                                                     ( abap = 'gross_value_8' json = 'GrossValue8' )
                                                     ( abap = 'vat_amount_8' json = 'VatAmount8' )
                                                     ( abap = 'amount_8' json = 'Amount8' )
                                                     ( abap = 'amount_in_words' json = 'AmountInWords' )
                                                     " Product fields
                                                     ( abap = 'code' json = 'Code' )
                                                     ( abap = 'no' json = 'No' )
                                                     ( abap = 'prod_name' json = 'ProdName' )
                                                     ( abap = 'prod_unit' json = 'ProdUnit' )
                                                     ( abap = 'prod_quantity' json = 'ProdQuantity' )
                                                     ( abap = 'prod_price' json = 'ProdPrice' )
                                                     ( abap = 'discount' json = 'Discount' )
                                                     ( abap = 'discount_amount' json = 'DiscountAmount' )

                                                     ( abap = 'invoices' json = 'Invoices' )
                                                     ( abap = 'inv' json = 'Inv' )
                                                     ( abap = 'invoice' json = 'Invoice' )
                                                     ( abap = 'product' json = 'Product' ) ).


  ENDMETHOD.
ENDCLASS.
