CLASS zbp_r_einv_hdr DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF zr_einv_hdr .

  PUBLIC SECTION.
    TYPES:
        ty_dec_2 TYPE p DECIMALS 2 LENGTH 16.
    TYPES: BEGIN OF ty_journal_entry,
             company_code        TYPE string,
             fiscal_year         TYPE string,
             accounting_document TYPE string,
           END OF ty_journal_entry.
    TYPES: ty_invoice TYPE zcl_einvoice=>ty_invoice.
    CONSTANTS:
      BEGIN OF mc_sap_status,
        new       TYPE zeinv_sap_sts VALUE '-2',    "Tạo mới
        deleted   TYPE zeinv_sap_sts VALUE '-1',    "Xóa nháp
        waiting   TYPE zeinv_sap_sts VALUE '0',     "Chờ ký duyệt
        approved  TYPE zeinv_sap_sts VALUE '1',     "Đã duyệt
        replaced  TYPE zeinv_sap_sts VALUE '3',     "Hóa đơn bị thay thế
        adjusted  TYPE zeinv_sap_sts VALUE '4',     "Hoá đơn vị điều chỉnh
        cancelled TYPE zeinv_sap_sts VALUE '5',     "Hóa đơn bị hủy
      END OF mc_sap_status,

      BEGIN OF mc_data_source,
        fi   TYPE string VALUE 'FI',    "Nguồn FI
        sd   TYPE string VALUE 'SD',    "Nguồn SD
        bill TYPE string VALUE 'BILL',    "Nguồn Billing
      END OF mc_data_source,

      BEGIN OF mc_invoice_type,
        origin  VALUE '1',
        cancel  VALUE '2',
        replace VALUE '3',
        adjust  VALUE '4',
      END OF mc_invoice_type.

    CLASS-DATA:
      go_api TYPE REF TO zcl_einvoice,
      pdf    TYPE xstring.

    CLASS-METHODS: get_ikey
      IMPORTING
                i_param        TYPE zbp_r_einv_hdr=>ty_journal_entry
*                i_company_code TYPE zcompany_code
*                i_year         TYPE zfiscal_year
*                i_document     TYPE zaccounting_document
      RETURNING VALUE(rv_ikey) TYPE zeinv_ikey,

      get_instance_api IMPORTING i_company type zcompany_code RETURNING VALUE(ro_api) TYPE REF TO zcl_einvoice,
      get_data_invoice
        IMPORTING i_data_source TYPE string
                  i_param       TYPE zbp_r_einv_hdr=>ty_journal_entry
        EXPORTING es_invoice    TYPE zbp_r_einv_hdr=>ty_invoice,

      add_einv_log

      ...
  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS: format_negative_number
      IMPORTING iv_value        TYPE ty_dec_2
                i_negative      TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_value) TYPE string.
ENDCLASS.



CLASS ZBP_R_EINV_HDR IMPLEMENTATION.


  METHOD add_einv_log.
    CHECK go_api IS BOUND.

    DATA: lt_log  TYPE TABLE OF ztb_einv_log_v1.
    DATA: lt_create_log TYPE TABLE FOR CREATE zr_einv_log.

*    ls_log = go_api->get_log( ).
    go_api->get_logs(
      CHANGING
        rt_log = lt_log
    ).
    lt_create_log = VALUE #( FOR ls_log IN lt_log
                             ( ikey              = ls_log-ikey
                               zdomain           = ls_log-zdomain
                               uripath           = ls_log-uri_path
                               httpcode          = ls_log-http_code
                               request           = ls_log-request
                               response          = ls_log-response
                               fieldext1         = ls_log-field_ext_1
*                               fieldext2         = ls_log-field_ext_2
*                               fieldext3         = ls_log-field_ext_3
*                               fieldext4         = ls_log-field_ext_4
*                               fieldext5         = ls_log-field_ext_5
                               requestattachment = ls_log-request_attachment
                               requestfilename   = ls_log-request_filename
                               requestmimetype   = ls_log-request_mimetype
                               responseattachment = ls_log-response_attachment
                               responsefilename   = ls_log-response_filename
                               responsemimetype   = ls_log-response_mimetype
                               %control          = VALUE #( ikey              = if_abap_behv=>mk-on
                                                            zdomain           = if_abap_behv=>mk-on
                                                            uripath           = if_abap_behv=>mk-on
                                                            httpcode          = if_abap_behv=>mk-on
*                                                            request           = if_abap_behv=>mk-on
*                                                            response          = if_abap_behv=>mk-on
*                                                            fieldext1         = if_abap_behv=>mk-on
                                                            requestattachment = if_abap_behv=>mk-on
                                                            requestfilename   = if_abap_behv=>mk-on
                                                            requestmimetype   = if_abap_behv=>mk-on
                                                            responseattachment = if_abap_behv=>mk-on
                                                            responsefilename   = if_abap_behv=>mk-on
                                                            responsemimetype   = if_abap_behv=>mk-on ) ) ).

    MODIFY ENTITIES OF zr_einv_log
           ENTITY invoicelog
           CREATE AUTO FILL CID
*           FIELDS ( ikey zdomain uripath request response httpcode fieldext1 fieldext2 fieldext3 fieldext4 fieldext5 RequestAttachment RequestFileName RequestMimetype )
           WITH lt_create_log
           " TODO: variable is assigned but never used (ABAP cleaner)
           MAPPED DATA(ls_mapped_log)
           " TODO: variable is assigned but never used (ABAP cleaner)
           FAILED DATA(ls_failed_log)
           " TODO: variable is assigned but never used (ABAP cleaner)
           REPORTED DATA(ls_reported_log).

  ENDMETHOD.


  METHOD format_negative_number.
*    DATA: lv_value TYPE ty_dec_2.
*    lv_value = iv_value.
    RETURN COND #( WHEN iv_value < 0 THEN |-{ iv_value * -1 }| ELSE |{ iv_value }| ).
  ENDMETHOD.


  METHOD get_data_invoice.

    DATA ls_invoice                LIKE es_invoice.
    DATA lt_product                LIKE ls_invoice-products.
    DATA ls_product                LIKE LINE OF lt_product.
    DATA lv_date_now               TYPE d.
    DATA lv_stt                    TYPE int4 VALUE 0.
    DATA lv_rate_vnd TYPE i VALUE 100.
    DATA lv_negative_adjust TYPE abap_bool VALUE abap_false.
    DATA(lo_longtext) = NEW zcl_get_long_text(  ).


    DATA lv_amount                 TYPE zde_amount.
    DATA lv_amount_to_words        TYPE string.
    DATA lv_ikey                   TYPE zeinv_ikey.
    DATA lv_vat_rate               TYPE c LENGTH 2.
    DATA lv_vat_amount TYPE string.
    DATA lv_vat_rate_other         TYPE string.
    DATA lv_gross_value            TYPE string.
    DATA lv_gross_value_0          TYPE string.
    DATA lv_gross_value_5          TYPE string.
    DATA lv_gross_value_10         TYPE string.
    DATA lv_gross_value_n_declared TYPE string.
    DATA lv_gross_value_contractor TYPE string.
    DATA lv_vat_amount_0           TYPE string.
    DATA lv_vat_amount_5           TYPE string.
    DATA lv_vat_amount_10          TYPE string.
    DATA lv_vat_amount_n_declared  TYPE string.
    DATA lv_vat_amount_contractor  TYPE string.
    DATA lv_amount_0               TYPE string.
    DATA lv_amount_5               TYPE string.
    DATA lv_amount_10              TYPE string.
    DATA lv_amount_n_declared      TYPE string.
    DATA lv_amount_other           TYPE string.
    DATA lv_gross_value_8          TYPE string.
    DATA lv_vat_amount_8           TYPE string.
    DATA lv_amount_8               TYPE string.

    DATA:
      lv_buyer        TYPE string,
      lv_company_name TYPE string,
      lv_arising_date TYPE string.



    "Default = 0
    lv_amount_8 = '0'.
    lv_vat_amount_8 = lv_amount_8.
    lv_gross_value_8 = lv_vat_amount_8.
    lv_amount_other = lv_gross_value_8.
    lv_amount_n_declared = lv_amount_other.
    lv_amount_10 = lv_amount_n_declared.
    lv_amount_5 = lv_amount_10.
    lv_amount_0 = lv_amount_5.
    lv_vat_amount_contractor = lv_amount_0.
    lv_vat_amount_n_declared = lv_vat_amount_contractor.
    lv_vat_amount_10 = lv_vat_amount_n_declared.
    lv_vat_amount_5 = lv_vat_amount_10.
    lv_vat_amount_0 = lv_vat_amount_5.
    lv_gross_value_contractor = lv_vat_amount_0.
    lv_gross_value_n_declared = lv_gross_value_contractor.
    lv_gross_value_10 = lv_gross_value_n_declared.
    lv_gross_value_5 = lv_gross_value_10.
    lv_gross_value_0 = lv_gross_value_5.

    lv_ikey = zbp_r_einv_hdr=>get_ikey( i_param ).

    GET TIME STAMP FIELD DATA(timestamp).
    CONVERT TIME STAMP timestamp TIME ZONE 'UTC+7' INTO DATE lv_date_now.

    DATA(lv_now_string) = |{ lv_date_now+6(2) }/{ lv_date_now+4(2) }/{ lv_date_now(4) }|.

    CASE i_data_source.
      WHEN zbp_r_einv_hdr=>mc_data_source-fi.

        SELECT companycode,
               fiscalyear,
               accountingdocument,
               accountingdocumenttype,
               postingdate,
               documentdate,
               reversedocument,
               referencedocumenttype,
               reversedocumentfiscalyear,
               ledger,
               isreversal,
               isreversed,
               transactioncurrency,
               abs( totalamount ) AS grossamount,
               loaidieuchinh,
               customer,
               buyer,
               customername,
               customeraddress,
               mst,
               bankaccount,
               bankname,
               banknumber,
               emailaddress,
               phone,
               addresstitle,
               paymentmethodslist,
               paymentmethodname,
               absoluteexchangerate,
               isassetdocument,
               ledgergllineitem,
               debitcreditcode,
               itemtext AS prodname,
               financialaccounttype,
               glaccount,
               postingkey,
               abs( amountintransactioncurrency ) AS netamount,
               baseunit AS produnit,
               abs( quantity ) AS prodquantity,
               CAST( 0 AS CURR( 23, 2 ) ) AS prodprice,
               taxcode,
               abs( taxbaseamountintranscrcy ) AS netamountintranscrcy,
               abs( taxamountintranscrcy ) AS taxamount,
               loaidieuchinh           AS adjustvalue,
               CAST( 0 AS CURR( 23, 2 ) ) AS totaltaxamount,
               CAST( 0 AS CURR( 23, 2 ) ) AS totalnetamount,
               '1' AS feature                               "//1. Hàng hoá, dịch vụ, 2. KM, 3. CKTM, 4. Ghi chú diễn giải

          FROM zi_einv_fi_doc_i
          WHERE companycode        = @i_param-company_code
            AND fiscalyear         = @i_param-fiscal_year
            AND accountingdocument = @i_param-accounting_document
          " TODO: variable is assigned but never used (ABAP cleaner)
          INTO TABLE @DATA(lt_fi_doc).

        IF lt_fi_doc IS INITIAL.
          RETURN.
        ENDIF.

        DATA:
          ls_fi_document       LIKE LINE OF lt_fi_doc,
          lv_fi_totaltaxamount LIKE ls_fi_document-totaltaxamount,
          lv_fi_totalnetamount LIKE ls_fi_document-totalnetamount.

*        Total net amount and tax amount
        " using reduce sum field taxmount -> totaltaxamount
*        lv_fi_totaltaxamount = REDUCE #( INIT x = 0 FOR ls_fi_doc IN lt_fi_doc
*                                                 NEXT x = x + ls_fi_doc-taxamount ).

        " using reduce sum field netamount -> totalnetamount
*        lv_fi_totalnetamount = REDUCE #( INIT x = 0 FOR ls_fi_doc IN lt_fi_doc
*                                                 NEXT x = x + ls_fi_doc-netamountintranscrcy ).


        LOOP AT lt_fi_doc INTO ls_fi_document.
          ls_fi_document-totaltaxamount = ls_fi_document-taxamount.
          ls_fi_document-totalnetamount = ls_fi_document-netamountintranscrcy.
*          ls_fi_document-prodprice = '0.0'.
          IF ls_fi_document-prodquantity <> 0.
            ls_fi_document-prodprice = ls_fi_document-netamount / ls_fi_document-prodquantity.
          ENDIF.

          IF ls_fi_document-transactioncurrency = 'VND'.
            ls_fi_document-prodprice *= lv_rate_vnd.
            ls_fi_document-netamount *= lv_rate_vnd.
            ls_fi_document-taxamount *= lv_rate_vnd.
            ls_fi_document-grossamount *= lv_rate_vnd.

            ls_fi_document-totaltaxamount *= lv_rate_vnd.
            ls_fi_document-totalnetamount *= lv_rate_vnd.
          ENDIF.

          IF ls_fi_document-adjustvalue < 0.
            lv_negative_adjust = abap_true.
            ls_fi_document-prodprice *= ls_fi_document-adjustvalue.
            ls_fi_document-netamount *= ls_fi_document-adjustvalue.
            ls_fi_document-taxamount *= ls_fi_document-adjustvalue.
            ls_fi_document-grossamount *= ls_fi_document-adjustvalue.

            ls_fi_document-totaltaxamount *= ls_fi_document-adjustvalue.
            ls_fi_document-totalnetamount *= ls_fi_document-adjustvalue.
          ENDIF.


          lv_stt += 1.
          IF sy-tabix = 1.

            lv_buyer = ''.
            lv_company_name = ''. "ls_fi_document-companyname.

            IF  ls_fi_document-addresstitle = '0001' OR ls_fi_document-addresstitle = '0002' .
              lv_buyer = ls_fi_document-customername.
            ENDIF.
            IF lv_company_name IS INITIAL AND ls_fi_document-addresstitle = '0003'.
              lv_company_name = ls_fi_document-customername.
            ENDIF.
*
            lv_amount = ls_fi_document-grossamount. "ls_fi_document-totalnetamount + ls_fi_document-totaltaxamount.
            lv_amount_to_words = zcl_convert_amount_to_word=>excute( iv_amount   = lv_amount
                                                                     iv_currency = ls_fi_document-transactioncurrency
                                                                     iv_rate     = 1 "COND #( when ls_fi_document-transactioncurrency = 'USD' then 1 ELSE 1 )
                                                                     iv_langu    = 'VI' ).

            IF ls_fi_document-postingdate IS NOT INITIAL.
              lv_arising_date = |{ ls_fi_document-postingdate+6(2) }/{ ls_fi_document-postingdate+4(2) }/{ ls_fi_document-postingdate(4) }|.
            ENDIF.

            " fill header
            ls_invoice = VALUE #( ikey                   = lv_ikey
                                  cus_code               = ls_fi_document-customer
                                  buyer                  = lv_buyer
                                  cus_name               = ls_fi_document-customername
                                  cus_address            = ls_fi_document-customeraddress
                                  cus_phone              = ls_fi_document-phone
                                  cus_tax_code           = ls_fi_document-mst
                                  cus_bank_no            = ls_fi_document-bankaccount
                                  cus_bank_name          = ls_fi_document-bankname
                                  payment_method         = ls_fi_document-paymentmethodname
                                  arising_date           = lv_arising_date "lv_now_string
                                  exchange_rate          = ''"CONV #( ls_fi_document-accountingexchangerate )
                                  currency_unit          = ls_fi_document-transactioncurrency
                                  email                  = ls_fi_document-emailaddress
                                  email_cc               = ls_fi_document-emailaddress
                                  total                  = format_negative_number( iv_value   = CONV #( ls_fi_document-totalnetamount ) i_negative = lv_negative_adjust )
                                  vat_rate               = lv_vat_rate
                                  vat_rate_other         = lv_vat_rate_other
                                  vat_amount             = format_negative_number( iv_value   = CONV #( ls_fi_document-totaltaxamount ) i_negative = lv_negative_adjust )
                                  gross_value            = format_negative_number( iv_value   = CONV #( lv_gross_value ) i_negative = lv_negative_adjust )
                                  gross_value_n_declared = format_negative_number( iv_value   = CONV #( lv_gross_value_n_declared ) i_negative = lv_negative_adjust )
                                  gross_value_contractor = format_negative_number( iv_value   = CONV #( lv_gross_value_contractor ) i_negative = lv_negative_adjust )
                                  vat_amount_n_declared  = format_negative_number( iv_value   = CONV #( lv_vat_amount_n_declared ) i_negative = lv_negative_adjust )
                                  vat_amount_contractor  = format_negative_number( iv_value   = CONV #( lv_vat_amount_contractor ) i_negative = lv_negative_adjust )
                                  amount_n_declared      = format_negative_number( iv_value   = CONV #( lv_amount_n_declared ) i_negative = lv_negative_adjust )
                                  amount_other           = format_negative_number( iv_value   = CONV #( lv_amount_other ) i_negative = lv_negative_adjust )
                                  amount                 = format_negative_number( iv_value   = CONV #( lv_amount ) i_negative = lv_negative_adjust )
                                  amount_in_words        = lv_amount_to_words ).

          ENDIF.

          CONDENSE: ls_fi_document-taxcode.

          IF ls_fi_document-taxcode = 'O0' OR ls_fi_document-taxcode = 'I0'.
            lv_vat_rate = '0'.
            lv_gross_value_0 = lv_amount.
            lv_vat_amount_0 = ls_fi_document-totaltaxamount.
            lv_amount_0 = ls_fi_document-totalnetamount.

            ls_invoice-vat_rate = lv_vat_rate.
            ls_invoice-gross_value_0          = format_negative_number( iv_value   = CONV #( lv_gross_value_0 ) i_negative = lv_negative_adjust ).
            ls_invoice-amount_0               = format_negative_number( iv_value   = CONV #( lv_amount_0 ) i_negative = lv_negative_adjust ).
            ls_invoice-vat_amount_0           = format_negative_number( iv_value   = CONV #( lv_vat_amount_0 ) i_negative = lv_negative_adjust ).
          ENDIF.

          IF ls_fi_document-taxcode = 'O1' OR ls_fi_document-taxcode = 'I1'.
            lv_vat_rate = '5'.
            lv_gross_value_5 = lv_amount.
            lv_vat_amount_5 = ls_fi_document-totaltaxamount.
            lv_amount_5 = ls_fi_document-totalnetamount.

            ls_invoice-vat_rate = lv_vat_rate.
            ls_invoice-gross_value_5          = format_negative_number( iv_value   = CONV #( lv_gross_value_5 ) i_negative = lv_negative_adjust ).
            ls_invoice-amount_5               = format_negative_number( iv_value   = CONV #( lv_amount_5 ) i_negative = lv_negative_adjust ).
            ls_invoice-vat_amount_5           = format_negative_number( iv_value   = CONV #( lv_vat_amount_5 ) i_negative = lv_negative_adjust ).
          ENDIF.

          IF ls_fi_document-taxcode = 'O2' OR ls_fi_document-taxcode = 'I2'.
            lv_vat_rate = '8'.
            lv_gross_value_8 = lv_amount.
            lv_vat_amount_8 = ls_fi_document-totaltaxamount.
            lv_amount_8 = ls_fi_document-totalnetamount.

            ls_invoice-vat_rate = lv_vat_rate.
            ls_invoice-gross_value_8          = format_negative_number( iv_value   = CONV #( lv_gross_value_8 ) i_negative = lv_negative_adjust ).
            ls_invoice-amount_8               = format_negative_number( iv_value   = CONV #( lv_amount_8 ) i_negative = lv_negative_adjust ).
            ls_invoice-vat_amount_8           = format_negative_number( iv_value   = CONV #( lv_vat_amount_8 ) i_negative = lv_negative_adjust ).
          ENDIF.

          IF ls_fi_document-taxcode = 'O3' OR ls_fi_document-taxcode = 'I3'.
            lv_vat_rate = '10'.
            lv_gross_value_10 = lv_amount.
            lv_vat_amount_10 = ls_fi_document-totaltaxamount.
            lv_amount_10 = ls_fi_document-totalnetamount.

            ls_invoice-vat_rate = lv_vat_rate.
            ls_invoice-gross_value_10          = format_negative_number( iv_value   = CONV #( lv_gross_value_10 ) i_negative = lv_negative_adjust ).
            ls_invoice-amount_10               = format_negative_number( iv_value   = CONV #( lv_amount_10 ) i_negative = lv_negative_adjust ).
            ls_invoice-vat_amount_10           = format_negative_number( iv_value   = CONV #( lv_vat_amount_10 ) i_negative = lv_negative_adjust ).
          ENDIF.

          ls_product-product = VALUE #( no              = lv_stt
                                        code            = ''"ls_fi_document-prodcode
                                        feature         = ls_fi_document-feature
                                        prod_name       = ls_fi_document-prodname
                                        prod_unit       = ls_fi_document-produnit
                                        prod_quantity   = ls_fi_document-prodquantity
                                        prod_price      = format_negative_number( iv_value   = CONV #( ls_fi_document-prodprice ) i_negative = lv_negative_adjust )
                                        discount        = '0'
                                        discount_amount = '0'
                                        total           = format_negative_number( iv_value   = CONV #( ls_fi_document-netamount ) i_negative = lv_negative_adjust )
                                        vat_rate        = lv_vat_rate
                                        vat_rate_other  = lv_vat_rate_other
                                        vat_amount      = format_negative_number( iv_value   = CONV #( ls_fi_document-taxamount ) i_negative = lv_negative_adjust )
                                        amount          = format_negative_number( iv_value   = CONV #( ls_fi_document-grossamount ) i_negative = lv_negative_adjust ) ).

          APPEND ls_product TO lt_product.
          CLEAR ls_product.

        ENDLOOP.

        ls_invoice-products = lt_product.

      WHEN zbp_r_einv_hdr=>mc_data_source-sd.

        SELECT customer,
               buyer,
               companyname,
               addresstitle,
               customername,
               emailaddress,
               customeraddress,
               phone,
               mst,
               bankaccount,
               bankname,
               accountingexchangerate,
               transactioncurrency,
               billingdocumentitem,
               product     AS prodcode,
               customermaterial, "Uu tien 1
               billingdocumentitemtext, "Uu tien 3
               customermaterial AS prodname,
               unitprice,
               division( netamount, productquantity, 2 ) AS prodprice,
               productunit             AS produnit,
               feature,
               productquantity         AS prodquantity,
               conditioncurrency,
               netamount,
               taxcode,
               grossamount,
               taxamount,
               totalnetamount,
               totaltaxamount,
               paymentmethodname,
               loaidieuchinh           AS adjustvalue,
               postingdate,
               shiptoparty,
               shiptoaddress,
               yy1_companysname_bdh,
               yy1_buyer_bdh

          FROM zi_einv_sd_doc_i
          WHERE companycode        = @i_param-company_code
            AND fiscalyear         = @i_param-fiscal_year
            AND accountingdocument = @i_param-accounting_document
          INTO TABLE @DATA(lt_sd_doc).

        IF lt_sd_doc IS INITIAL.
          RETURN.
        ENDIF.

        "Process Product name
        LOOP AT lt_sd_doc ASSIGNING FIELD-SYMBOL(<lfs_data>).
          "Xử lý field Product Name theo ưu tiên

          "Uu tien 2
          IF <lfs_data>-prodname IS INITIAL.
            "Xử lý get long text với ưu tiên 2: lấy dữ liệu Basic data text
            DATA: lt_result_longtext TYPE zcl_get_long_text=>tt_longtext_res.
            DATA: lv_product_basic_text TYPE string.
            lo_longtext->get_longtext_product(
              EXPORTING
                productid = <lfs_data>-prodcode
              IMPORTING
                result    =  lt_result_longtext
            ).

            DELETE lt_result_longtext WHERE language <> 'V'.

            IF lt_result_longtext IS NOT INITIAL.
              lv_product_basic_text = lt_result_longtext[ 1 ]-longtext.
              <lfs_data>-prodname = lv_product_basic_text.
            ENDIF.
          ENDIF.

          "Uu tien 3
          IF <lfs_data>-prodname IS INITIAL.
            <lfs_data>-prodname = <lfs_data>-billingdocumentitemtext.
          ENDIF.

        ENDLOOP.


*         Gộp line item theo tên sản phẩm, đơn vị tính, đơn giá
*        SELECT prodname,
*               prodprice,
*               produnit,
*               SUM( prodquantity ) AS prodquantity,
*               SUM( netamount )    AS netamount,
*               SUM( taxamount )    AS taxamount,
*               SUM( grossamount )    AS grossamount
*
*          FROM @lt_sd_doc AS sddoc
*          GROUP BY prodname, prodprice, produnit
*        " TODO: variable is assigned but never used (ABAP cleaner)
*          INTO TABLE @DATA(lt_item_group).
*
*        SORT lt_item_group BY prodname prodprice produnit.


        LOOP AT lt_sd_doc INTO DATA(ls_document).

          " TODO: variable is assigned but never used (ABAP cleaner)
*          READ TABLE lt_item_group INTO DATA(ls_item_group)
*               WITH KEY prodname  = ls_document-prodname
*                        prodprice = ls_document-prodprice
*                        produnit  = ls_document-produnit
*               BINARY SEARCH.
*          IF sy-subrc <> 0.
*            CONTINUE.
*          ENDIF.
*
*          DELETE lt_item_group WHERE     prodname  = ls_document-prodname
*                                     AND produnit  = ls_document-produnit
*                                     AND prodprice = ls_document-prodprice.
*
*          ls_document-prodquantity = ls_item_group-prodquantity.
*          ls_document-netamount = ls_item_group-netamount.
*          ls_document-taxamount = ls_item_group-taxamount.
*          ls_document-grossamount = ls_item_group-grossamount.

          IF ls_document-conditioncurrency = 'VND'.
            ls_document-prodprice *= lv_rate_vnd.
            ls_document-netamount *= lv_rate_vnd.
            ls_document-taxamount *= lv_rate_vnd.
            ls_document-grossamount *= lv_rate_vnd.

            ls_document-totaltaxamount *= lv_rate_vnd.
            ls_document-totalnetamount *= lv_rate_vnd.
          ELSEIF ls_document-conditioncurrency = 'USD'.
            ls_document-emailaddress = ''.
          ENDIF.



          IF ls_document-adjustvalue < 0.
            lv_negative_adjust = abap_true.
            ls_document-prodprice *= ls_document-adjustvalue.
            ls_document-netamount *= ls_document-adjustvalue.
            ls_document-taxamount *= ls_document-adjustvalue.
            ls_document-grossamount *= ls_document-adjustvalue.

            ls_document-totaltaxamount *= ls_document-adjustvalue.
            ls_document-totalnetamount *= ls_document-adjustvalue.
          ENDIF.


          lv_stt += 1.
          IF sy-tabix = 1.

            lv_buyer = ls_document-buyer.
            lv_company_name = ls_document-companyname.
            "Customer name = shipto
            IF lv_buyer IS INITIAL AND ( ls_document-addresstitle = '0001' OR ls_document-addresstitle = '0002' ).
              lv_buyer = ls_document-customername.
            ENDIF.
            IF lv_company_name IS INITIAL AND ls_document-addresstitle = '0003'.
              lv_company_name = ls_document-customername.
            ENDIF.

            lv_vat_amount = ls_document-totaltaxamount.
            lv_amount = ls_document-totalnetamount + ls_document-totaltaxamount.
*            lv_amount_to_words = zcl_convert_amount_to_word=>spell_amount(
*                                     iv_amount   = lv_amount
*                                     iv_currency = ls_document-transactioncurrency ).
            lv_amount_to_words = zcl_convert_amount_to_word=>excute( iv_amount   = lv_amount
                                                                     iv_currency = ls_document-transactioncurrency
                                                                     iv_rate     = 1 "COND #( when ls_document-transactioncurrency = 'USD' then 1 ELSE 1 )
                                                                     iv_langu    = 'VI' ).


            CONDENSE: ls_document-taxcode, lv_vat_amount.
            CASE ls_document-taxcode.

              WHEN 'O0'. " 0%
                lv_vat_rate = '0'.
                lv_gross_value_0 = lv_amount.
                lv_vat_amount_0 = ls_document-totaltaxamount.
                lv_amount_0 = ls_document-totalnetamount.
              WHEN 'O1'. " 5%
                lv_vat_rate = '5'.
                lv_gross_value_5 = lv_amount.
                lv_vat_amount_5 = ls_document-totaltaxamount.
                lv_amount_5 = ls_document-totalnetamount.
              WHEN 'O2'. " 8%
*                lv_vat_rate = '-3'. " Easy Invoice kh có giá trị cho 8%, nhập thêm mục VatRateOther
*                lv_vat_rate_other = '0.08'.
                lv_vat_rate = '8'.
                lv_gross_value_8 = lv_amount.
                lv_vat_amount_8 = ls_document-totaltaxamount.
                lv_amount_8 = ls_document-totalnetamount.
              WHEN 'O3'. " 10%
                lv_vat_rate = '10'.
                lv_gross_value_10 = lv_amount.
                lv_vat_amount_10 = ls_document-totaltaxamount.
                lv_amount_10 = ls_document-totalnetamount.
            ENDCASE.
            DATA(lv_temp) = format_negative_number( iv_value   = CONV #( lv_amount ) i_negative = lv_negative_adjust ).
            lv_arising_date = |{ ls_document-postingdate+6(2) }/{ ls_document-postingdate+4(2) }/{ ls_document-postingdate(4) }|.
            " fill header
            ls_invoice = VALUE #( ikey                   = lv_ikey
                                  cus_code               = ls_document-customer
                                  buyer                  = lv_buyer
                                  cus_name               = lv_company_name
                                  cus_address            = ls_document-shiptoaddress "ls_document-customeraddress
                                  cus_phone              = ls_document-phone
                                  cus_tax_code           = ls_document-mst
                                  cus_bank_no            = ls_document-bankaccount
                                  cus_bank_name          = ls_document-bankname
                                  payment_method         = ls_document-paymentmethodname
                                  arising_date           = lv_arising_date "lv_now_string
                                  exchange_rate          = CONV #( ls_document-accountingexchangerate )
                                  currency_unit          = ls_document-transactioncurrency
                                  email                  = ls_document-emailaddress
                                  email_cc               = ls_document-emailaddress
                                  total                  = format_negative_number( iv_value   = CONV #( ls_document-totalnetamount ) i_negative = lv_negative_adjust )
                                  vat_rate               = lv_vat_rate
                                  vat_rate_other         = lv_vat_rate_other
                                  vat_amount             = format_negative_number( iv_value   = CONV #( ls_document-totaltaxamount ) i_negative = lv_negative_adjust )
                                  gross_value            = format_negative_number( iv_value   = CONV #( lv_gross_value ) i_negative = lv_negative_adjust )
                                  gross_value_0          = format_negative_number( iv_value   = CONV #( lv_gross_value_0 ) i_negative = lv_negative_adjust )
                                  gross_value_5          = format_negative_number( iv_value   = CONV #( lv_gross_value_5 ) i_negative = lv_negative_adjust )
                                  gross_value_10         = format_negative_number( iv_value   = CONV #( lv_gross_value_10 ) i_negative = lv_negative_adjust )
                                  gross_value_n_declared = format_negative_number( iv_value   = CONV #( lv_gross_value_n_declared ) i_negative = lv_negative_adjust )
                                  gross_value_contractor = format_negative_number( iv_value   = CONV #( lv_gross_value_contractor ) i_negative = lv_negative_adjust )
                                  vat_amount_0           = format_negative_number( iv_value   = CONV #( lv_vat_amount_0 ) i_negative = lv_negative_adjust )
                                  vat_amount_5           = format_negative_number( iv_value   = CONV #( lv_vat_amount_5 ) i_negative = lv_negative_adjust )
                                  vat_amount_10          = format_negative_number( iv_value   = CONV #( lv_vat_amount_10 ) i_negative = lv_negative_adjust )
                                  vat_amount_n_declared  = format_negative_number( iv_value   = CONV #( lv_vat_amount_n_declared ) i_negative = lv_negative_adjust )
                                  vat_amount_contractor  = format_negative_number( iv_value   = CONV #( lv_vat_amount_contractor ) i_negative = lv_negative_adjust )
                                  amount_0               = format_negative_number( iv_value   = CONV #( lv_amount_0 ) i_negative = lv_negative_adjust )
                                  amount_5               = format_negative_number( iv_value   = CONV #( lv_amount_5 ) i_negative = lv_negative_adjust )
                                  amount_10              = format_negative_number( iv_value   = CONV #( lv_amount_10 ) i_negative = lv_negative_adjust )
                                  amount_n_declared      = format_negative_number( iv_value   = CONV #( lv_amount_n_declared ) i_negative = lv_negative_adjust )
                                  amount_other           = format_negative_number( iv_value   = CONV #( lv_amount_other ) i_negative = lv_negative_adjust )
                                  gross_value_8          = format_negative_number( iv_value   = CONV #( lv_gross_value_8 ) i_negative = lv_negative_adjust )
                                  vat_amount_8           = format_negative_number( iv_value   = CONV #( lv_vat_amount_8 ) i_negative = lv_negative_adjust )
                                  amount_8               = format_negative_number( iv_value   = CONV #( lv_amount_8 ) i_negative = lv_negative_adjust )
                                  amount                 = format_negative_number( iv_value   = CONV #( lv_amount ) i_negative = lv_negative_adjust )
                                  amount_in_words        = lv_amount_to_words ).

          ENDIF.

          ls_product-product = VALUE #( no              = lv_stt
                                        code            = ls_document-prodcode
                                        feature         = ls_document-feature
                                        prod_name       = ls_document-prodname
                                        prod_unit       = ls_document-produnit
                                        prod_quantity   = ls_document-prodquantity
                                        prod_price      = format_negative_number( iv_value   = CONV #( ls_document-prodprice ) i_negative = lv_negative_adjust )
                                        discount        = '0'
                                        discount_amount = '0'
                                        total           = format_negative_number( iv_value   = CONV #( ls_document-netamount ) i_negative = lv_negative_adjust )
                                        vat_rate        = lv_vat_rate
                                        vat_rate_other  = lv_vat_rate_other
                                        vat_amount      = format_negative_number( iv_value   = CONV #( ls_document-taxamount ) i_negative = lv_negative_adjust )
                                        amount          = format_negative_number( iv_value   = CONV #( ls_document-grossamount ) i_negative = lv_negative_adjust ) ).

          APPEND ls_product TO lt_product.
          CLEAR ls_product.

        ENDLOOP.

        ls_invoice-products = lt_product.

      WHEN zbp_r_einv_hdr=>mc_data_source-bill.
        SELECT billingdocumentdate,
               customer,
               buyer,
               companyname,
               addresstitle,
               customername,
               emailaddress,
               customeraddress,
               phone,
               mst,
               bankaccount,
               bankname,
               accountingexchangerate,
               transactioncurrency,
               billingdocumentitem,
               product     AS prodcode,
               customermaterial, "Uu tien 1
               billingdocumentitemtext, "Uu tien 3
               customermaterial AS prodname,
               productunit             AS produnit,
               feature,
               productquantity         AS prodquantity,
               unitprice,
               division( netamount, productquantity, 2 ) AS prodprice,
               conditioncurrency,
               netamount,
               taxcode,
               grossamount,
               taxamount,
               totalnetamount,
               totaltaxamount,
               paymentmethodname,
               loaidieuchinh           AS adjustvalue,
               shiptoparty,
               shiptoaddress

          FROM zi_einv_bill_i
          WHERE companycode        = @i_param-company_code
            AND billingdocument = @i_param-accounting_document
          INTO TABLE @DATA(lt_bill_doc).

        IF lt_bill_doc IS INITIAL.
          RETURN.
        ENDIF.

        "Process Product name
        LOOP AT lt_bill_doc ASSIGNING FIELD-SYMBOL(<lfs_data_bill>).
          "Xử lý field Product Name theo ưu tiên

          "Uu tien 2
          IF <lfs_data_bill>-prodname IS INITIAL.
            "Xử lý get long text với ưu tiên 2: lấy dữ liệu Basic data text
            DATA: lt_result_longtext1 TYPE zcl_get_long_text=>tt_longtext_res.
            DATA: lv_product_basic_text1 TYPE string.
            lo_longtext->get_longtext_product(
              EXPORTING
                productid = <lfs_data_bill>-prodcode"<lfs_data>-prodcode"ViHT9/17.04.2026/fix prodcode
              IMPORTING
                result    =  lt_result_longtext1
            ).

            DELETE lt_result_longtext1 WHERE language <> 'V'.

            IF lt_result_longtext1 IS NOT INITIAL.
              lv_product_basic_text1 = lt_result_longtext1[ 1 ]-longtext.
              <lfs_data_bill>-prodname = lv_product_basic_text1.
            ENDIF.
          ENDIF.

          "Uu tien 3
          IF <lfs_data_bill>-prodname IS INITIAL.
            <lfs_data_bill>-prodname = <lfs_data_bill>-billingdocumentitemtext.
          ENDIF.

        ENDLOOP.


*        Gộp line item theo tên sản phẩm, đơn vị tính, đơn giá
*        SELECT prodname,
*               prodprice,
*               produnit,
*               SUM( prodquantity ) AS prodquantity,
*               SUM( netamount )    AS netamount,
*               SUM( taxamount )    AS taxamount,
*               SUM( grossamount )    AS grossamount
*
*          FROM @lt_bill_doc AS billdoc
*          GROUP BY prodname, prodprice, produnit
*        " TODO: variable is assigned but never used (ABAP cleaner)
*          INTO TABLE @DATA(lt_bill_item_group).
*
*        SORT lt_bill_item_group BY prodname prodprice produnit.

        LOOP AT lt_bill_doc INTO DATA(ls_bill_document)." TODO: variable is assigned but never used (ABAP cleaner)
*          READ TABLE lt_bill_item_group INTO DATA(ls_bill_item_group)
*               WITH KEY prodname  = ls_bill_document-prodname
*                        prodprice = ls_bill_document-prodprice
*                        produnit  = ls_bill_document-produnit
*               BINARY SEARCH.
*          IF sy-subrc <> 0.
*            CONTINUE.
*          ENDIF.
*
*          DELETE lt_bill_item_group WHERE     prodname  = ls_bill_document-prodname
*                                          AND produnit  = ls_bill_document-produnit
*                                          AND prodprice = ls_bill_document-prodprice.
*
*          ls_bill_document-prodquantity = ls_bill_item_group-prodquantity.
*          ls_bill_document-netamount    = ls_bill_item_group-netamount.
*          ls_bill_document-taxamount    = ls_bill_item_group-taxamount.
*          ls_bill_document-grossamount  = ls_bill_item_group-grossamount.

          IF ls_bill_document-conditioncurrency = 'VND'.
            ls_bill_document-prodprice *= lv_rate_vnd.
            ls_bill_document-netamount *= lv_rate_vnd.
            ls_bill_document-taxamount *= lv_rate_vnd.
            ls_bill_document-grossamount *= lv_rate_vnd.

            ls_bill_document-totaltaxamount *= lv_rate_vnd.
            ls_bill_document-totalnetamount *= lv_rate_vnd.
          ENDIF.

          IF ls_bill_document-adjustvalue < 0.
            lv_negative_adjust = abap_true.
            ls_bill_document-prodprice *= ls_bill_document-adjustvalue.
            ls_bill_document-netamount *= ls_bill_document-adjustvalue.
            ls_bill_document-taxamount *= ls_bill_document-adjustvalue.
            ls_bill_document-grossamount *= ls_bill_document-adjustvalue.

            ls_bill_document-totaltaxamount *= ls_bill_document-adjustvalue.
            ls_bill_document-totalnetamount *= ls_bill_document-adjustvalue.
          ENDIF.


          lv_stt += 1.
          IF sy-tabix = 1.
            lv_arising_date = |{ ls_bill_document-billingdocumentdate+6(2) }/{ ls_bill_document-billingdocumentdate+4(2) }/{ ls_bill_document-billingdocumentdate(4) }|.
            lv_buyer = ls_bill_document-buyer.
            lv_company_name = ls_bill_document-companyname.

            IF lv_buyer IS INITIAL AND ( ls_bill_document-addresstitle = '0001' OR ls_bill_document-addresstitle = '0002' ).
              lv_buyer = ls_bill_document-customername.
            ENDIF.
            IF lv_company_name IS INITIAL AND ls_bill_document-addresstitle = '0003'.
              lv_company_name = ls_bill_document-customername.
            ENDIF.

            lv_vat_amount = ls_bill_document-totaltaxamount.
            lv_amount = ls_bill_document-totalnetamount + ls_bill_document-totaltaxamount.
            lv_amount_to_words = zcl_convert_amount_to_word=>excute( iv_amount   = lv_amount
                                                                     iv_currency = ls_bill_document-transactioncurrency
                                                                     iv_rate     = 1 "COND #( when ls_bill_document-transactioncurrency = 'USD' then 1 ELSE 1 )
                                                                     iv_langu    = 'VI' ).


            CONDENSE: ls_bill_document-taxcode, lv_vat_amount.
            CASE ls_bill_document-taxcode.

              WHEN 'O0'. " 0%
                lv_vat_rate = '0'.
                lv_gross_value_0 = lv_amount.
                lv_vat_amount_0 = ls_bill_document-totaltaxamount.
                lv_amount_0 = ls_bill_document-totalnetamount.
              WHEN 'O1'. " 5%
                lv_vat_rate = '5'.
                lv_gross_value_5 = lv_amount.
                lv_vat_amount_5 = ls_bill_document-totaltaxamount.
                lv_amount_5 = ls_bill_document-totalnetamount.
              WHEN 'O2'. " 8%
*                lv_vat_rate = '-3'. " Easy Invoice kh có giá trị cho 8%, nhập thêm mục VatRateOther
*                lv_vat_rate_other = '0.08'.
                lv_vat_rate = '8'.
                lv_gross_value_8 = lv_amount.
                lv_vat_amount_8 = ls_bill_document-totaltaxamount.
                lv_amount_8 = ls_bill_document-totalnetamount.
              WHEN 'O3'. " 10%
                lv_vat_rate = '10'.
                lv_gross_value_10 = lv_amount.
                lv_vat_amount_10 = ls_bill_document-totaltaxamount.
                lv_amount_10 = ls_bill_document-totalnetamount.
            ENDCASE.
            " fill header
            ls_invoice = VALUE #( ikey                   = lv_ikey
                                  cus_code               = ls_bill_document-customer
                                  buyer                  = lv_buyer
                                  cus_name               = lv_company_name
                                  cus_address            = ls_bill_document-shiptoaddress "customeraddress
                                  cus_phone              = ls_bill_document-phone
                                  cus_tax_code           = ls_bill_document-mst
                                  cus_bank_no            = ls_bill_document-bankaccount
                                  cus_bank_name          = ls_bill_document-bankname
                                  payment_method         = ls_bill_document-paymentmethodname
                                  arising_date           = lv_arising_date "lv_now_string
                                  exchange_rate          = CONV #( ls_bill_document-accountingexchangerate )
                                  currency_unit          = ls_bill_document-transactioncurrency
                                  email                  = ls_bill_document-emailaddress
                                  email_cc               = ls_bill_document-emailaddress
                                  total                  = format_negative_number( iv_value   = CONV #( ls_bill_document-totalnetamount ) i_negative = lv_negative_adjust )
                                  vat_rate               = lv_vat_rate
                                  vat_rate_other         = lv_vat_rate_other
                                  vat_amount             = format_negative_number( iv_value   = CONV #( ls_bill_document-totaltaxamount ) i_negative = lv_negative_adjust )
                                  gross_value            = format_negative_number( iv_value   = CONV #( lv_gross_value ) i_negative = lv_negative_adjust )
                                  gross_value_0          = format_negative_number( iv_value   = CONV #( lv_gross_value_0 ) i_negative = lv_negative_adjust )
                                  gross_value_5          = format_negative_number( iv_value   = CONV #( lv_gross_value_5 ) i_negative = lv_negative_adjust )
                                  gross_value_10         = format_negative_number( iv_value   = CONV #( lv_gross_value_10 ) i_negative = lv_negative_adjust )
                                  gross_value_n_declared = format_negative_number( iv_value   = CONV #( lv_gross_value_n_declared ) i_negative = lv_negative_adjust )
                                  gross_value_contractor = format_negative_number( iv_value   = CONV #( lv_gross_value_contractor ) i_negative = lv_negative_adjust )
                                  vat_amount_0           = format_negative_number( iv_value   = CONV #( lv_vat_amount_0 ) i_negative = lv_negative_adjust )
                                  vat_amount_5           = format_negative_number( iv_value   = CONV #( lv_vat_amount_5 ) i_negative = lv_negative_adjust )
                                  vat_amount_10          = format_negative_number( iv_value   = CONV #( lv_vat_amount_10 ) i_negative = lv_negative_adjust )
                                  vat_amount_n_declared  = format_negative_number( iv_value   = CONV #( lv_vat_amount_n_declared ) i_negative = lv_negative_adjust )
                                  vat_amount_contractor  = format_negative_number( iv_value   = CONV #( lv_vat_amount_contractor ) i_negative = lv_negative_adjust )
                                  amount_0               = format_negative_number( iv_value   = CONV #( lv_amount_0 ) i_negative = lv_negative_adjust )
                                  amount_5               = format_negative_number( iv_value   = CONV #( lv_amount_5 ) i_negative = lv_negative_adjust )
                                  amount_10              = format_negative_number( iv_value   = CONV #( lv_amount_10 ) i_negative = lv_negative_adjust )
                                  amount_n_declared      = format_negative_number( iv_value   = CONV #( lv_amount_n_declared ) i_negative = lv_negative_adjust )
                                  amount_other           = format_negative_number( iv_value   = CONV #( lv_amount_other ) i_negative = lv_negative_adjust )
                                  gross_value_8          = format_negative_number( iv_value   = CONV #( lv_gross_value_8 ) i_negative = lv_negative_adjust )
                                  vat_amount_8           = format_negative_number( iv_value   = CONV #( lv_vat_amount_8 ) i_negative = lv_negative_adjust )
                                  amount_8               = format_negative_number( iv_value   = CONV #( lv_amount_8 ) i_negative = lv_negative_adjust )
                                  amount                 = format_negative_number( iv_value   = CONV #( lv_amount ) i_negative = lv_negative_adjust )
                                  amount_in_words        = lv_amount_to_words ).

          ENDIF.

          ls_product-product = VALUE #( no              = lv_stt
                                        code            = ls_bill_document-prodcode
                                        feature         = ls_bill_document-feature
                                        prod_name       = ls_bill_document-prodname
                                        prod_unit       = ls_bill_document-produnit
                                        prod_quantity   = ls_bill_document-prodquantity
                                        prod_price      = format_negative_number( iv_value   = CONV #( ls_bill_document-prodprice ) i_negative = lv_negative_adjust )
                                        discount        = '0'
                                        discount_amount = '0'
                                        total           = format_negative_number( iv_value   = CONV #( ls_bill_document-netamount ) i_negative = lv_negative_adjust )
                                        vat_rate        = lv_vat_rate
                                        vat_rate_other  = lv_vat_rate_other
                                        vat_amount      = format_negative_number( iv_value   = CONV #( ls_bill_document-taxamount ) i_negative = lv_negative_adjust )
                                        amount          = format_negative_number( iv_value   = CONV #( ls_bill_document-grossamount ) i_negative = lv_negative_adjust ) ).

          APPEND ls_product TO lt_product.
          CLEAR ls_product.

        ENDLOOP.

        ls_invoice-products = lt_product.
    ENDCASE.


    es_invoice = ls_invoice.

  ENDMETHOD.


  METHOD get_ikey.
    rv_ikey = |{ sy-sysid }{ sy-mandt }{ i_param-fiscal_year }{ i_param-company_code }{ i_param-accounting_document }|.
  ENDMETHOD.


  METHOD get_instance_api.
    go_api = NEW #( i_company = i_company )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    ro_api = go_api.
  ENDMETHOD.
ENDCLASS.
