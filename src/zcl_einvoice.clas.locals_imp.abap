*CLASS lcl_api_hdl DEFINITION DEFERRED.
*CLASS lcl_util_hdl DEFINITION DEFERRED.
CLASS lcl_logger_hdl DEFINITION DEFERRED.


* -------------------------------------------------------------------------
* DEFINITION OF THE CLASS
* -------------------------------------------------------------------------
CLASS lcl_api_hdl DEFINITION.
  PUBLIC SECTION.

    """"""""""""""""""""""""" NAME MAPPINGS """""""""""""""""""""""""""""""""""""""""
    CLASS-DATA: BEGIN OF name_mappings_request,
                  preview_invoice TYPE /ui2/cl_json=>name_mappings,
                  create_invoice  TYPE /ui2/cl_json=>name_mappings,
                  get_invoice     TYPE /ui2/cl_json=>name_mappings,
                  delete_invoice  TYPE /ui2/cl_json=>name_mappings,
                  adjust_invoice  TYPE /ui2/cl_json=>name_mappings,
                  replace_invoice  TYPE /ui2/cl_json=>name_mappings,
                END OF name_mappings_request.
    CLASS-DATA: BEGIN OF name_mappings_response,
                  preview_invoice TYPE /ui2/cl_json=>name_mappings,
                  create_invoice  TYPE /ui2/cl_json=>name_mappings,
                  get_invoice     TYPE /ui2/cl_json=>name_mappings,
                  delete_invoice  TYPE /ui2/cl_json=>name_mappings,
                  adjust_invoice  TYPE /ui2/cl_json=>name_mappings,
                  replace_invoice  TYPE /ui2/cl_json=>name_mappings,
                END OF name_mappings_response.

    TYPES: BEGIN OF ty_name_mappings,
             request  LIKE name_mappings_request,
             response LIKE name_mappings_response,
           END OF ty_name_mappings.

    CLASS-METHODS:
      class_constructor,
      __init_name_mapping_abap2json,
      get_name_mappings
        RETURNING VALUE(rs_name_mappings) TYPE ty_name_mappings
        .

    METHODS:
      constructor
      ...
ENDCLASS.


CLASS lcl_logger_hdl DEFINITION.
  PUBLIC SECTION.

    CLASS-DATA: mv_error_message TYPE string.
    CLASS-METHODS:
      add_log_entites
        IMPORTING it_log TYPE zcl_einvoice=>tt_einv_log_entities,

      get_error_entites
        RETURNING VALUE(rv_message) TYPE string,

      add_log
        IMPORTING it_log TYPE zcl_einvoice=>tt_einv_log.

ENDCLASS.

CLASS lcl_util_hdl DEFINITION.
  PUBLIC SECTION.

    CLASS-METHODS:
      class_constructor,

      xco_abap2json
        IMPORTING ia_abap             TYPE any
        RETURNING VALUE(rv_json_data) TYPE /ui2/cl_json=>json,

      string2xstring
        IMPORTING i_string          TYPE string
        RETURNING VALUE(rv_xstring) TYPE xstring,

      binary2hex
        IMPORTING i_binary          TYPE xstring
        RETURNING VALUE(rv_xstring) TYPE xstring,

      abap2json
        IMPORTING ia_abap             TYPE any
                  it_name_mappings    TYPE /ui2/cl_json=>name_mappings
        RETURNING VALUE(rv_json_data) TYPE /ui2/cl_json=>json,

      json2abap
        IMPORTING iv_json          TYPE /ui2/cl_json=>json
                  it_name_mappings TYPE /ui2/cl_json=>name_mappings
        CHANGING  data             TYPE data,

      abap2xml
        IMPORTING ia_abap            TYPE any
        RETURNING VALUE(rv_xml_data) TYPE string,

      json2xml
        IMPORTING iv_json            TYPE /ui2/cl_json=>json
        RETURNING VALUE(rv_xml_data) TYPE string,

      xml2json
        IMPORTING iv_xml              TYPE string
        RETURNING VALUE(rv_json_data) TYPE /ui2/cl_json=>json,

      dynamic_data
        IMPORTING i_data         TYPE any
                  i_name_mapping TYPE /ui2/cl_json=>name_mappings
                  i_kind_type    TYPE c DEFAULT cl_abap_typedescr=>typekind_struct2
        CHANGING  co_writer      TYPE REF TO if_sxml_writer OPTIONAL,

      get_xml_data_example
        RETURNING VALUE(rv_xml_data) TYPE string,

      generate_token
        IMPORTING i_user          TYPE string
                  i_pass          TYPE string
        RETURNING VALUE(rv_token) TYPE string
        .
ENDCLASS.


CLASS lcl_epoch DEFINITION.

  PUBLIC SECTION.

    CLASS-METHODS get_time
      RETURNING
        VALUE(value) TYPE char13 .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS lcl_cloud_jsonx_converter DEFINITION.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_conversion_result,
             success    TYPE abap_bool,
             message    TYPE string,
             xml_output TYPE string,
           END OF ty_conversion_result.

    METHODS: convert_jsonx_to_xml
      IMPORTING iv_jsonx_input   TYPE string
      RETURNING VALUE(rs_result) TYPE ty_conversion_result,

      convert_with_regex
        IMPORTING iv_jsonx_input   TYPE string
        RETURNING VALUE(rs_result) TYPE ty_conversion_result,
      json2xml
        IMPORTING iv_json            TYPE /ui2/cl_json=>json
                  is_struc           TYPE any
        RETURNING VALUE(rv_xml_data) TYPE string
        .

  PRIVATE SECTION.
    METHODS: process_json_x_elements
      IMPORTING iv_input         TYPE string
      RETURNING VALUE(rv_output) TYPE string,

      clean_xml_structure
        IMPORTING iv_input         TYPE string
        RETURNING VALUE(rv_output) TYPE string,


      process_object_tags
        IMPORTING
          iv_input         TYPE string
        RETURNING
          VALUE(rv_output) TYPE string,

      process_array_tags
        IMPORTING
          iv_input         TYPE string
        RETURNING
          VALUE(rv_output) TYPE string,

      process_string_tags
        IMPORTING
          iv_input         TYPE string
        RETURNING
          VALUE(rv_output) TYPE string,

      find_matching_closing_tag
        IMPORTING
          iv_content        TYPE string
          iv_start_pos      TYPE i
          iv_tag_name       TYPE string
        RETURNING
          VALUE(rv_end_pos) TYPE i.

ENDCLASS.

* -------------------------------------------------------------------------
* IMPLEMENTATION OF THE CLASS
* -------------------------------------------------------------------------

CLASS lcl_api_hdl IMPLEMENTATION.
  METHOD class_constructor.
    __init_name_mapping_abap2json( ).

  ENDMETHOD.
  METHOD constructor.
    __init_name_mapping_abap2json( ).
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
                                                     ( abap = 'feature' json = 'Feature' )
                                                     ( abap = 'prod_name' json = 'ProdName' )
                                                     ( abap = 'prod_unit' json = 'ProdUnit' )
                                                     ( abap = 'prod_quantity' json = 'ProdQuantity' )
                                                     ( abap = 'prod_price' json = 'ProdPrice' )
                                                     ( abap = 'discount' json = 'Discount' )
                                                     ( abap = 'discount_amount' json = 'DiscountAmount' )

                                                     ( abap = 'invoices' json = 'Invoices' )
                                                     ( abap = 'inv' json = 'Inv' )
                                                     ( abap = 'invoice' json = 'Invoice' )
                                                     ( abap = 'product' json = 'Product' )
                                                     ( abap = 'xml_data' json = 'XmlData' )
                                                     ( abap = 'serial' json = 'Serial' )
                                                     ( abap = 'option' json = 'Option' )
                                                     ( abap = 'pattern' json = 'Pattern' )
                                                     ( abap = 'adjust_inv' json = 'AdjustInv' )
                                                     ( abap = 'replace_inv' json = 'ReplaceInv' )
                                                     ( abap = 'type' json = 'Type' ) ).


    name_mappings_response-preview_invoice = VALUE #( ( abap = 'status' json = 'Status' )
                                                      ( abap = 'message' json = 'Message' )
                                                      ( abap = 'error_code' json = 'ErrorCode' )
                                                      ).


*----------------------------------------------------------------------*
* Name Mapping Data: create_invoice
*----------------------------------------------------------------------*
    name_mappings_request-create_invoice = name_mappings_request-preview_invoice.

    name_mappings_response-create_invoice = VALUE #( ( abap = 'status' json = 'Status' )
                                                     ( abap = 'message' json = 'Message' )
                                                     ( abap = 'error_code' json = 'ErrorCode' )
                                                     ( abap = 'data' json = 'Data' )
                                                     ( abap = 'published_by' json = 'PublishedBy' )
                                                     ( abap = 'pattern' json = 'Pattern' )
                                                     ( abap = 'serial' json = 'Serial' )
                                                     ( abap = 'ikeys' json = 'Ikeys' )
                                                     ( abap = 'key_invoice_msg' json = 'KeyInvoiceMsg' )
                                                     ( abap = 'invoices' json = 'Invoices' )
                                                     ( abap = 'invoice_status' json = 'InvoiceStatus' )
                                                     ( abap = 'buyer' json = 'Buyer' )
                                                     ( abap = 'tax_amount' json = 'TaxAmount' )
                                                     ( abap = 'no' json = 'No' )
                                                     ( abap = 'ikey' json = 'Ikey' )
                                                     ( abap = 'arising_date' json = 'ArisingDate' )
                                                     ( abap = 'issue_date' json = 'IssueDate' )
                                                     ( abap = 'cust_name' json = 'CustomerName' )
                                                     ( abap = 'cust_address' json = 'CustomerAddress' )
                                                     ( abap = 'cust_code' json = 'CustomerCode' )
                                                     ( abap = 'cust_tax_code' json = 'CustomerTaxCode' )
                                                     ( abap = 'total' json = 'Total' )
                                                     ( abap = 'amount' json = 'Amount' )
                                                     ( abap = 'lookup_code' json = 'LookupCode' )
                                                     ( abap = 'link_view' json = 'LinkView' )
                                                     ( abap = 'modified_date' json = 'ModifiedDate' )
                                                     ( abap = 'is_sent_tct_summary' json = 'IsSentTCTSummary' )
                                                     ( abap = 'tct_check_status' json = 'TCTCheckStatus' )
                                                     ( abap = 'tct_error_message' json = 'TCTErrorMessage' )
                                                     ( abap = 'tax_authoriy_code' json = 'TaxAuthorityCode' ) ).


*----------------------------------------------------------------------*
* Name Mapping Data: get_invoice
*----------------------------------------------------------------------*
    name_mappings_request-get_invoice = VALUE #( ( abap = 'ikeys' json = 'Ikeys' ) ).

    name_mappings_response-get_invoice = name_mappings_response-create_invoice.


*----------------------------------------------------------------------*
* Name Mapping Data: delete_invoice
*----------------------------------------------------------------------*
    name_mappings_request-delete_invoice = VALUE #( ( abap = 'ikey' json = 'Ikey' ) ).

    name_mappings_response-delete_invoice = VALUE #( ( abap = 'status' json = 'Status' )
                                                     ( abap = 'message' json = 'Message' )
                                                     ( abap = 'error_code' json = 'ErrorCode' ) ).


*----------------------------------------------------------------------*
* Name Mapping Data: adjust_invoice
*----------------------------------------------------------------------*
    name_mappings_request-adjust_invoice = VALUE #( ( abap = 'ikey' json = 'Ikey' )
                                                    ( abap = 'xml_data' json = 'XmlData' )
                                                    ( abap = 'serial' json = 'Serial' )
                                                    ( abap = 'pattern' json = 'Pattern' ) ).
    name_mappings_response-adjust_invoice =  name_mappings_response-create_invoice.

*----------------------------------------------------------------------*
* Name Mapping Data: replace_invoice
*----------------------------------------------------------------------*
    name_mappings_request-replace_invoice = VALUE #( ( abap = 'ikey' json = 'Ikey' )
                                                    ( abap = 'xml_data' json = 'XmlData' )
                                                    ( abap = 'serial' json = 'Serial' )
                                                    ( abap = 'pattern' json = 'Pattern' ) ).
    name_mappings_response-replace_invoice =  name_mappings_response-create_invoice.

  ENDMETHOD.

  METHOD  get_name_mappings.
    DATA: ls_name_mappings TYPE ty_name_mappings.

    ls_name_mappings = VALUE #(
        request = CORRESPONDING #(
            name_mappings_request
        )
        response = CORRESPONDING #(
            name_mappings_response
        )
    ).

    RETURN ls_name_mappings.
  ENDMETHOD.

ENDCLASS.


* -------------------------------------------------------------------------
* THE CLASS
* -------------------------------------------------------------------------

CLASS lcl_logger_hdl IMPLEMENTATION.
  METHOD add_log_entites.
    DATA:
        lt_create_log LIKE it_log.

    lt_create_log = CORRESPONDING #( it_log ).

    MODIFY ENTITIES OF zr_einv_log
           ENTITY invoicelog
           CREATE AUTO FILL CID
           FIELDS ( ikey zdomain uripath request response httpcode fieldext1 )
           WITH lt_create_log
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(ls_mapped)
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(ls_failed)
           " TODO: variable is assigned but never used (ABAP cleaner)
           REPORTED DATA(ls_reported).

    " Check for errors
    IF lines( ls_failed-invoicelog ) > 0.
      LOOP AT ls_reported-invoicelog INTO DATA(ls_error).
        " Process error messages
        DATA(lv_message) = ls_error-%msg->if_message~get_text( ).
        mv_error_message = lv_message.
        "WRITE: / 'Error:', lv_message.
      ENDLOOP.
    ELSE.
      COMMIT ENTITIES.
      "MESSAGE 'Customer created successfully' TYPE 'S'.
    ENDIF.
  ENDMETHOD.

  METHOD get_error_entites.
    RETURN mv_error_message.
  ENDMETHOD.


  METHOD add_log.

    INSERT ztb_einv_log_v1 FROM TABLE @it_log.
    IF sy-subrc <> 0.
      mv_error_message = 'Error while write log.'.
    ENDIF.

  ENDMETHOD.
ENDCLASS.

* -------------------------------------------------------------------------
* THE CLASS
* -------------------------------------------------------------------------

CLASS lcl_util_hdl IMPLEMENTATION.

  METHOD class_constructor.
  ENDMETHOD.

  METHOD xco_abap2json.
    rv_json_data = xco_cp_json=>data->from_abap( ia_abap )->apply(
          VALUE #( ( xco_cp_json=>transformation->underscore_to_pascal_case ) )
      )->to_string( ).
  ENDMETHOD.

  METHOD abap2json.
    "ia_abap

    DATA(lv_json) = /ui2/cl_json=>serialize(
        data          = ia_abap
        name_mappings = VALUE #( FOR ls_name_mapping IN it_name_mappings
                                 ( abap = to_upper( ls_name_mapping-abap ) json = ls_name_mapping-json  ) ) ).
    RETURN lv_json.
  ENDMETHOD.

  METHOD json2abap.
    /ui2/cl_json=>deserialize(
      EXPORTING
        json             = iv_json
*         jsonx            =
*         pretty_name      =
*         assoc_arrays     =
*         assoc_arrays_opt =
        name_mappings    = it_name_mappings
*         conversion_exits =
*         hex_as_base64    =
*         gen_optimize     =
      CHANGING
        data             = data
    ).


*
*    RETURN lv_json.
*    DATA(ld_json) = i_json.
*    xco_cp_json=>data->from_string( ld_json )->apply( VALUE #( ( xco_cp_json=>transformation->pascal_case_to_underscore ) ) )->write_to(
*        REF #( data ) ).
  ENDMETHOD.

  METHOD abap2xml.
    DATA(writer) = CAST if_sxml_writer( cl_sxml_string_writer=>create( type     = if_sxml=>co_xt_xml10
                                                                               encoding = 'UTF-8' ) ).

    dynamic_data( EXPORTING i_data         = ia_abap
                            i_kind_type    = cl_abap_typedescr=>typekind_struct2 "default
                            i_name_mapping = zcl_einvoice=>name_mappings_request-preview_invoice
                  CHANGING  co_writer      = writer ).

    DATA(xml) = CAST cl_sxml_string_writer( writer )->get_output(  ).
    DATA(lv_xml) = xco_cp=>xstring( xml )->as_string( xco_cp_character=>code_page->utf_8 )->value.

    REPLACE '<?xml version="1.0" encoding="utf-8"?>' IN lv_xml WITH ''.

    RETURN lv_xml.
  ENDMETHOD.

  METHOD json2xml.
    DATA: lv_xml      TYPE string,
          lv_temp_xml TYPE string,
          lv_json_x   TYPE string.
    DATA: lv_error_message TYPE string.
    TRY.

        " Create JSON reader
        DATA(lr_reader) = cl_sxml_string_reader=>create(
*          cl_abap_codepage=>convert_to( iv_json )
          xco_cp=>string( iv_json )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
        ).

        " Create XML writer
        DATA(lr_writer) = cl_sxml_string_writer=>create(
          type = if_sxml=>co_xt_xml10
        ).
        " Copy JSON to XML through sXML pipeline
        lr_reader->next_node( ).
        lr_reader->skip_node( lr_writer ).

        " Get the XML result
        DATA(lv_xml_xstring) = lr_writer->get_output( ).
        lv_json_x = xco_cp=>xstring( lv_xml_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.

*        DATA: lo_converter TYPE REF TO lcl_cloud_jsonx_converter.
*        lo_converter = NEW #( ).
*        DATA(ls_result) = lo_converter->convert_jsonx_to_xml(
*          EXPORTING
*            iv_jsonx_input = lv_json_x
*        ).
*        ls_result = lo_converter->convert_with_regex( iv_jsonx_input = lv_json_x ).


*        CALL TRANSFORMATION id SOURCE XML iv_json
*                       RESULT XML DATA(xml).
*
*        lv_xml = lv_xml = xco_cp=>xstring( xml )->as_string( xco_cp_character=>code_page->utf_8 )->value.

*        " Add XML declaration if not present
*        IF lv_xml CS '<?xml' EQ abap_false.
*          lv_xml = |<?xml version="1.0" encoding="UTF-8"?>{ lv_xml }|.
*        ENDIF.
*        lv_xml = ls_result-xml_output.


        RETURN lv_xml.

      CATCH cx_sxml_parse_error INTO DATA(lx_parse_error).
        lv_error_message = |JSON Parse Error: { lx_parse_error->get_text( ) }|.
      CATCH   cx_sxml_illegal_argument_error INTO DATA(lx_sxml_error).
        lv_error_message = |cl_sxml_string_writer error: { lx_sxml_error->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.

  METHOD xml2json.
    DATA: lv_json TYPE string.
    DATA: lv_error_message TYPE string.

    TRY.
        " Create XML reader
        DATA(lr_reader) = cl_sxml_string_reader=>create(
          xco_cp=>string( iv_xml )->as_xstring( xco_cp_character=>code_page->utf_8 )->value
        ).

        " Create JSON writer
        DATA(lr_writer) = cl_sxml_string_writer=>create(
          type = if_sxml=>co_xt_json
        ).

        " Copy XML to JSON through sXML pipeline
        lr_reader->next_node( ).
        lr_reader->skip_node( lr_writer ).

        " Get the JSON result
        DATA(lv_json_xstring) = lr_writer->get_output( ).
        lv_json = xco_cp=>xstring( lv_json_xstring )->as_string( xco_cp_character=>code_page->utf_8 )->value.

        RETURN lv_json.

      CATCH cx_sxml_parse_error INTO DATA(lx_parse_error).
        lv_error_message = |XML Parse Error: { lx_parse_error->get_text( ) }|.
      CATCH   cx_sxml_illegal_argument_error INTO DATA(lx_sxml_error).
        lv_error_message = |cl_sxml_string_writer error: { lx_sxml_error->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.

  METHOD generate_token.


    DATA: lv_user TYPE string,
          lv_pass TYPE string.
    DATA: lv_method             TYPE string VALUE 'POST',
          lv_timestamp          TYPE char13,
          lv_nonce              TYPE string,
          lv_signature_raw_data TYPE string,
          lv_signature          TYPE string,
          lv_token              TYPE string.

    lv_user = i_user.
    lv_pass = i_pass.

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

    rv_token = lv_token. "|Dj25AsxpakuXkPZUFLwVhw==:585001E20B504954B508AD2D40BD054D:1748258642:api:Api@3603646085|.
  ENDMETHOD.

  METHOD get_xml_data_example.
    rv_xml_data = |<Invoices><Inv><Invoice><Ikey>INV-0003</Ikey><CusCode>KH001</CusCode><Buyer>Nguyễn Văn A</Buyer><CusName>Công ty TNHH ABC</CusName><Email>abc@example.com</Email><EmailCC>ketoan@example.com,sale@example.com</EmailCC>|
    && |<CusAddress>12 Nguyễn Huệ, Quận 1, TP.HCM</CusAddress><CusBankName>ACB</CusBankName><CusBankNo>123456789</CusBankNo><CusPhone>0909123456</CusPhone><CusTaxCode>0312345678</CusTaxCode><PaymentMethod>Chuyển khoản</PaymentMethod>|
    && |<ArisingDate>22/05/2025</ArisingDate><ExchangeRate>1</ExchangeRate><CurrencyUnit>VND</CurrencyUnit><Products><Product><Code>SP001</Code><No>1</No><ProdName>Thép hình H100</ProdName><ProdUnit>kg</ProdUnit><ProdQuantity>500</ProdQuantity>|
    && |<ProdPrice>25000</ProdPrice><Discount>0</Discount><DiscountAmount>0</DiscountAmount><Total>12500000</Total><VATRate>10</VATRate><VATRateOther></VATRateOther><VATAmount>1250000</VATAmount><Amount>13750000</Amount></Product></Products>|
    && |<Total>12500000</Total><VATRate>10</VATRate><VATRateOther></VATRateOther><VATAmount>1250000</VATAmount><Amount>13750000</Amount><GrossValue>12500000</GrossValue><GrossValue0>0</GrossValue0><GrossValue5>0</GrossValue5>|
    && |<GrossValue10>12500000</GrossValue10><GrossValueNDeclared>0</GrossValueNDeclared><GrossValueContractor>0</GrossValueContractor><VatAmount0>0</VatAmount0><VatAmount5>0</VatAmount5><VatAmount10>1250000</VatAmount10>|
    && |<VatAmountNDeclared>0</VatAmountNDeclared><VatAmountContractor>0</VatAmountContractor><Amount0>0</Amount0><Amount5>0</Amount5><Amount10>13750000</Amount10><AmountNDeclared>0</AmountNDeclared><AmountOther>0</AmountOther>|
    && |<GrossValue8>0</GrossValue8><VatAmount8>0</VatAmount8><Amount8>0</Amount8><AmountInWords>Mười ba triệu bảy trăm năm mươi nghìn đồng</AmountInWords></Invoice></Inv></Invoices>|.
  ENDMETHOD.
  METHOD string2xstring.
    rv_xstring = xco_cp=>string( i_string )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.
    " LV_XSTRING can store arbitrary binary data.

  ENDMETHOD.
  METHOD binary2hex.
*    rv_xstring = xco_cp=>string( i_binary )->as_xstring( xco_cp_character=>code_page->utf_8 )->value.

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
                  i_name_mapping = i_name_mapping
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
          lv_field_name_mapping = i_name_mapping[ abap = to_lower( ls_component-name ) ]-json.
          co_writer->open_element( name = lv_field_name_mapping ).

          ASSIGN COMPONENT ls_component-name OF STRUCTURE i_data TO <lv_field>.
          CHECK <lv_field> IS ASSIGNED.

          CASE ls_component-type->type_kind.

            WHEN cl_abap_typedescr=>typekind_struct1 OR cl_abap_typedescr=>typekind_struct2 OR
            cl_abap_typedescr=>typekind_table OR cl_abap_typedescr=>kind_table.

              dynamic_data( EXPORTING i_data         = <lv_field>
                                      i_name_mapping = i_name_mapping
                                      i_kind_type    = ls_component-type->type_kind
                            CHANGING  co_writer      = co_writer ).

            WHEN cl_abap_typedescr=>typekind_string
                OR cl_abap_typedescr=>typekind_num
                OR cl_abap_typedescr=>typekind_int
                OR cl_abap_typedescr=>typekind_int1
                OR cl_abap_typedescr=>typekind_int2
                OR cl_abap_typedescr=>typekind_int8.
              co_writer->write_value( condense( <lv_field> ) ).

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

ENDCLASS.

* -------------------------------------------------------------------------
* THE CLASS
* -------------------------------------------------------------------------

CLASS lcl_epoch IMPLEMENTATION.
  METHOD get_time.

    DATA time TYPE tzntstmpl.
    DATA str1 TYPE string.
    DATA str2 TYPE string.
    DATA tstmp1 TYPE p.
    DATA tstmp2 TYPE p.
    DATA secs TYPE tzntstmpl.

    GET TIME STAMP FIELD time.

    tstmp1 = time.
    tstmp2 = '19700101000000'.

    TRY.
        secs = cl_abap_tstmp=>subtract(
          tstmp1 = tstmp1
          tstmp2 = tstmp2
        ).

        ##NO_HANDLER
      CATCH cx_parameter_invalid_range .
        ##NO_HANDLER
      CATCH cx_parameter_invalid_type .
    ENDTRY.

    str1 = secs.
    str2 = time.

*    value = str1(10) && str2+15(3). "Milisecond

    value = str1(10). "Second

  ENDMETHOD.
ENDCLASS.

* -------------------------------------------------------------------------
* THE CLASS
* -------------------------------------------------------------------------


CLASS lcl_cloud_jsonx_converter IMPLEMENTATION.

  METHOD convert_jsonx_to_xml.
    TRY.
        DATA(lv_processed) = process_json_x_elements( iv_jsonx_input ).
        DATA(lv_cleaned) = clean_xml_structure( lv_processed ).

        " Add XML declaration
        DATA(lv_final_xml) = |<?xml version="1.0" encoding="UTF-8"?>| &&
                             |{ cl_abap_char_utilities=>newline }| &&
                             |<Invoices>| &&
                             |{ lv_cleaned }| &&
                             |</Invoices>|.

        rs_result = VALUE #(
          success = abap_true
          message = 'JSON-X successfully converted to XML'
          xml_output = lv_final_xml
        ).

      CATCH cx_sy_regex INTO DATA(lx_regex).
        rs_result = VALUE #(
          success = abap_false
          message = |Regex Error: { lx_regex->get_text( ) }|
          xml_output = ''
        ).
      CATCH cx_root INTO DATA(lx_root).
        rs_result = VALUE #(
          success = abap_false
          message = |General Error: { lx_root->get_text( ) }|
          xml_output = ''
        ).
    ENDTRY.
  ENDMETHOD.

  METHOD convert_with_regex.

    DATA: lv_result     TYPE string,
          regex_pattern TYPE string,
          find_count    TYPE int4 VALUE 1.

    lv_result = iv_jsonx_input.
    TRY.
        " Convert object elements with names
*        REPLACE ALL OCCURRENCES OF REGEX '<object name="([^"]+)">'
*          IN lv_result WITH '<$1>'.
*        REPLACE ALL OCCURRENCES OF REGEX '<object name="([^"]+)">([^<]*)</object>'
*          IN lv_result WITH '<$1>$2</$1>'.
*<object name="([^"]+)">(.+)<\/object>
        " Convert array elements with names
*        REPLACE ALL OCCURRENCES OF REGEX '<array name="([^"]+)">'
*          IN lv_result WITH '<$1>'.
*        REPLACE ALL OCCURRENCES OF REGEX '<array name="([^"]+)">([^<]*)</array>'
*          IN lv_result WITH '<$1>$2</$1>'.

        find_count = 1.
        WHILE find_count > 0.
          regex_pattern = '<object name="([^"]+)">(.+)</object>'.
          REPLACE ALL OCCURRENCES OF REGEX regex_pattern IN lv_result WITH '<$1>$2</$1>'.
          FIND ALL OCCURRENCES OF REGEX regex_pattern IN lv_result MATCH COUNT find_count ."MATCH LENGTH match_len.
        ENDWHILE.

        find_count = 1.
        WHILE find_count > 0.
          regex_pattern = '<object name="([^"]+)">'.
          REPLACE ALL OCCURRENCES OF REGEX regex_pattern IN lv_result WITH '<$1>'.
          FIND ALL OCCURRENCES OF REGEX regex_pattern IN lv_result MATCH COUNT find_count ."MATCH LENGTH match_len.

        ENDWHILE.


        WHILE find_count > 0.
          regex_pattern = '<array name="([^"]+)">(.+)</array>'.
          REPLACE ALL OCCURRENCES OF REGEX regex_pattern IN lv_result WITH '<$1>$2</$1>'.
          FIND ALL OCCURRENCES OF REGEX regex_pattern IN lv_result  MATCH COUNT find_count . "MATCH LENGTH match_len . "RESULTS  data(regex_lt).
        ENDWHILE.

        find_count = 1.
        WHILE find_count > 0.
          regex_pattern = '<array name="([^"]+)">'.
          REPLACE ALL OCCURRENCES OF REGEX regex_pattern IN lv_result WITH '<$1>'.
          FIND ALL OCCURRENCES OF REGEX regex_pattern IN lv_result MATCH COUNT find_count ."MATCH LENGTH match_len.
        ENDWHILE.

        " Convert string elements
        REPLACE ALL OCCURRENCES OF REGEX '<str name="([^"]+)">([^<]*)</str>'
          IN lv_result WITH '<$1>$2</$1>'.

        " Convert number elements
        REPLACE ALL OCCURRENCES OF REGEX '<num name="([^"]+)">([^<]*)</num>'
          IN lv_result WITH '<$1>$2</$1>'.

        " Convert boolean elements
        REPLACE ALL OCCURRENCES OF REGEX '<bool name="([^"]+)">([^<]*)</bool>'
          IN lv_result WITH '<$1>$2</$1>'.

        " Convert empty string elements
        REPLACE ALL OCCURRENCES OF REGEX '<str name="([^"]+)"></str>'
          IN lv_result WITH '<$1></$1>'.

        " Clean up remaining JSON-X artifacts
        REPLACE ALL OCCURRENCES OF '</object>' IN lv_result WITH ''.
        REPLACE ALL OCCURRENCES OF '</array>' IN lv_result WITH ''.
        REPLACE ALL OCCURRENCES OF '<object>' IN lv_result WITH ''.
        REPLACE ALL OCCURRENCES OF '<array>' IN lv_result WITH ''.

        " Add proper closing tags (simplified approach)
        " This would need more sophisticated logic for complex nesting

        rs_result = VALUE #(
          success = abap_true
          message = 'JSON-X converted using regex approach'
          xml_output = lv_result
        ).

      CATCH cx_sy_regex INTO DATA(lx_regex).
        rs_result = VALUE #(
          success = abap_false
          message = |Regex Error: { lx_regex->get_text( ) }|
          xml_output = ''
        ).
    ENDTRY.
  ENDMETHOD.

  METHOD json2xml.
*
*    TRY.
*
**Creating XML data using sXML:
*        DATA(writer) = CAST if_sxml_writer( cl_sxml_string_writer=>create( type     = if_sxml=>co_xt_xml10
*                                                                           encoding = 'UTF-8' ) ).
*        "Creating nodes (the order of the nodes is crucial)
*        writer->open_element( name = 'flights' ).
*        writer->open_element( name = 'flight' ).
*        writer->open_element( name = 'carrier' ).
*        writer->write_value( 'LH' ).
*        writer->close_element( ).
*        writer->open_element( name = 'flightnumber' ).
*        writer->write_value( '400' ).
*        writer->close_element( ).
*        writer->close_element( ).
*        writer->open_element( name = 'flight' ).
*        writer->open_element( name = 'carrier' ).
*        writer->write_value( 'DL' ).
*        writer->close_element( ).
*        writer->open_element( name = 'flightnumber' ).
*        writer->write_value( '1984' ).
*        writer->close_element( ).
*        writer->close_element( ).
*        writer->close_element( ).
*
*      CATCH cx_sxml_state_error.
*        ...
*    ENDTRY.

  ENDMETHOD.

  METHOD process_json_x_elements.
    DATA: lv_temp TYPE string.

    lv_temp = iv_input.

    " Convert named object elements
    REPLACE ALL OCCURRENCES OF '<object name="' IN lv_temp WITH '<'.
    REPLACE ALL OCCURRENCES OF '"><object>' IN lv_temp WITH '>'.
    REPLACE ALL OCCURRENCES OF '</object></object>' IN lv_temp WITH '</'.

    " Convert named array elements
    REPLACE ALL OCCURRENCES OF '<array name="' IN lv_temp WITH '<'.
    REPLACE ALL OCCURRENCES OF '"><array>' IN lv_temp WITH '>'.
    REPLACE ALL OCCURRENCES OF '</array></array>' IN lv_temp WITH '</'.

    " Convert string elements
    REPLACE ALL OCCURRENCES OF '<str name="' IN lv_temp WITH '<'.
    REPLACE ALL OCCURRENCES OF '"></str>' IN lv_temp WITH '></'.

    " Handle string elements with content
    DATA: lv_pattern     TYPE string,
          lv_replacement TYPE string.

    " This is a simplified approach - in production you'd want more robust parsing

    rv_output = lv_temp.
  ENDMETHOD.

  METHOD clean_xml_structure.
    DATA: lv_clean TYPE string.

    lv_clean = iv_input.

    " Remove remaining JSON-X artifacts
    REPLACE ALL OCCURRENCES OF '<object>' IN lv_clean WITH ''.
    REPLACE ALL OCCURRENCES OF '</object>' IN lv_clean WITH ''.
    REPLACE ALL OCCURRENCES OF '<array>' IN lv_clean WITH ''.
    REPLACE ALL OCCURRENCES OF '</array>' IN lv_clean WITH ''.

    rv_output = lv_clean.
  ENDMETHOD.

  METHOD process_object_tags.
    DATA: lv_result      TYPE string,
          lv_temp        TYPE string,
          lv_tag_name    TYPE string,
          lv_start_pos   TYPE i,
          lv_end_pos     TYPE i,
          lv_closing_pos TYPE i.

    lv_result = iv_input.

    " Xử lý <object name="fieldname"> thành <fieldname>
    " Và tìm thẻ đóng tương ứng để thay thế

    DO.
      " Tìm pattern: <object name="..."
      FIND REGEX '<object\s+name="([^"]+)">' IN lv_result
           MATCH OFFSET lv_start_pos
           SUBMATCHES lv_tag_name.

      IF sy-subrc <> 0.
        EXIT. " Không tìm thấy pattern nào nữa
      ENDIF.

      " Tìm vị trí thẻ đóng </object> tương ứng
      lv_closing_pos = find_matching_closing_tag(
        iv_content = lv_result
        iv_start_pos = lv_start_pos
        iv_tag_name = 'object'
      ).

      IF lv_closing_pos > 0.
        " Thay thế thẻ mở
        REPLACE REGEX '<object\s+name="' && lv_tag_name && '">'
                IN lv_result WITH '<' && lv_tag_name && '>'.

        " Cập nhật vị trí closing tag sau khi thay thế
        lv_closing_pos = find_matching_closing_tag(
          iv_content = lv_result
          iv_start_pos = lv_start_pos
          iv_tag_name = 'object'
        ).

        " Thay thế thẻ đóng tương ứng
*        lv_temp = lv_result.
*        lv_result = lv_temp(lv_closing_pos) &&
*                   '</' && lv_tag_name && '>' &&
*                   lv_temp+lv_closing_pos+9. " +9 để skip </object>
      ENDIF.
    ENDDO.

    " Xử lý <object> không có name attribute (chuyển thành <item>)
    REPLACE ALL OCCURRENCES OF '<object>' IN lv_result WITH '<item>'.
    REPLACE ALL OCCURRENCES OF '</object>' IN lv_result WITH '</item>'.

    rv_output = lv_result.
  ENDMETHOD.

  METHOD process_array_tags.
    DATA: lv_result TYPE string.

    lv_result = iv_input.

    " Xử lý array tags - thường không cần thiết trong XML
    " Hoặc có thể convert thành một wrapper element
    REPLACE ALL OCCURRENCES OF '<array name="' IN lv_result WITH '<'.
    REPLACE ALL OCCURRENCES OF '">' IN lv_result WITH '>'.
    REPLACE ALL OCCURRENCES OF '</array>' IN lv_result WITH '</'.

    rv_output = lv_result.
  ENDMETHOD.

  METHOD process_string_tags.
    DATA: lv_result TYPE string.

    lv_result = iv_input.

    " Xử lý <str name="fieldname">value</str> thành <fieldname>value</fieldname>
    REPLACE ALL OCCURRENCES OF REGEX '<str\s+name="([^"]+)">([^<]*)</str>'
            IN lv_result WITH '<$1>$2</$1>'.

    " Xử lý <str name="fieldname"/> thành <fieldname></fieldname>
    REPLACE ALL OCCURRENCES OF REGEX '<str\s+name="([^"]+)"\s*/>'
            IN lv_result WITH '<$1></$1>'.

    rv_output = lv_result.
  ENDMETHOD.

  METHOD find_matching_closing_tag.
    DATA: lv_content       TYPE string,
          lv_pattern       TYPE string,
          lv_open_pattern  TYPE string,
          lv_close_pattern TYPE string,
          lv_pos           TYPE i,
          lv_open_count    TYPE i,
          lv_close_count   TYPE i,
          lv_current_pos   TYPE i.

    lv_content = iv_content.
    lv_current_pos = iv_start_pos.
    lv_open_count = 1. " Đã có 1 thẻ mở

    " Tạo pattern cho thẻ mở và đóng
    lv_open_pattern = '<' && iv_tag_name.
    lv_close_pattern = '</' && iv_tag_name && '>'.

    " Tìm từ vị trí sau thẻ mở đầu tiên
    lv_current_pos = lv_current_pos + strlen( lv_open_pattern ).

    WHILE lv_current_pos < strlen( lv_content ) AND lv_open_count > 0.
      " Tìm thẻ mở tiếp theo
*      search lv_open_pattern for lv_content STARTING AT lv_current_pos MATCH OFFSET lv_pos.
      FIND lv_open_pattern IN lv_content+lv_current_pos  MATCH OFFSET lv_pos.
      IF sy-subrc = 0.
        DATA(lv_next_open) = lv_pos.
      ELSE.
        lv_next_open = strlen( lv_content ). " Không tìm thấy thẻ mở nào nữa
      ENDIF.

      " Tìm thẻ đóng tiếp theo
      FIND lv_close_pattern IN lv_content+lv_current_pos MATCH OFFSET lv_pos.
      IF sy-subrc = 0.
        DATA(lv_next_close) = lv_pos.
      ELSE.
        lv_next_close = strlen( lv_content ). " Không tìm thấy thẻ đóng nào nữa
      ENDIF.

      " Kiểm tra xem thẻ nào đến trước
      IF lv_next_open < lv_next_close.
        " Thẻ mở đến trước
        lv_open_count = lv_open_count + 1.
        lv_current_pos = lv_next_open + strlen( lv_open_pattern ).
      ELSE.
        " Thẻ đóng đến trước
        lv_open_count = lv_open_count - 1.
        IF lv_open_count = 0.
          " Tìm thấy thẻ đóng tương ứng
          rv_end_pos = lv_next_close.
          RETURN.
        ENDIF.
        lv_current_pos = lv_next_close + strlen( lv_close_pattern ).
      ENDIF.
    ENDWHILE.

    " Không tìm thấy thẻ đóng tương ứng
    rv_end_pos = -1.
  ENDMETHOD.

ENDCLASS.
