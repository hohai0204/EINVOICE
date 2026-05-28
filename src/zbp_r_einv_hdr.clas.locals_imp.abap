CLASS lsc_zr_einv_hdr DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup REDEFINITION.

ENDCLASS.

CLASS lsc_zr_einv_hdr IMPLEMENTATION.

  METHOD save_modified.
*    IF zbp_r_einv_hdr=>pdf IS NOT INITIAL.
*      DATA: ls_err_msg TYPE cl_print_queue_utils=>ty_msg.
*      DATA(lv_itemid) = cl_print_queue_utils=>create_queue_itemid( ).
*      cl_print_queue_utils=>create_queue_item_by_data(
*        EXPORTING
*          iv_qname            = 'PRINT_QUEUE'
*          iv_print_data       = zbp_r_einv_hdr=>pdf
*          iv_name_of_main_doc = |eInvoice Preview { sy-datum }{ sy-uzeit }|
*      iv_itemid           = lv_itemid
*        IMPORTING
*          ev_err_msg          = ls_err_msg
*      ).
*
*    ENDIF.

  ENDMETHOD.

  METHOD cleanup.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zr_einv_hdr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR invoice
        RESULT result,
      edit FOR MODIFY
        IMPORTING keys FOR ACTION invoice~edit,
      getpdf FOR MODIFY
        IMPORTING keys FOR ACTION invoice~getpdf RESULT result,
      updatepdf FOR DETERMINE ON SAVE
        IMPORTING keys FOR invoice~updatepdf,
      resume FOR MODIFY
        IMPORTING keys FOR ACTION invoice~resume,
      precheck_update FOR PRECHECK
        IMPORTING entities FOR UPDATE invoice,
      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR invoice RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR invoice RESULT result.

    METHODS previewinvoice FOR MODIFY
      IMPORTING keys FOR ACTION invoice~previewinvoice RESULT result.

    METHODS createinvoice FOR MODIFY
      IMPORTING keys FOR ACTION invoice~createinvoice RESULT result.

    METHODS adjustinvoice FOR MODIFY
      IMPORTING keys FOR ACTION invoice~adjustinvoice RESULT result.

    METHODS replaceinvoice FOR MODIFY
      IMPORTING keys FOR ACTION invoice~replaceinvoice RESULT result.

    METHODS deleteinvoicedraft FOR MODIFY
      IMPORTING keys FOR ACTION invoice~deleteinvoicedraft RESULT result.
    METHODS refreshinvoicestatus FOR MODIFY
      IMPORTING keys FOR ACTION invoice~refreshinvoicestatus RESULT result.


    .
ENDCLASS.

CLASS lhc_zr_einv_hdr IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
  METHOD edit.
*    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
*      ENTITY invoice
*      ALL FIELDS WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_invoices)
*
*      FAILED failed.
*
*    DATA(ls_invoice) = lt_invoices[ 1 ].
*    DATA: lv_ikey TYPE zeinv_ikey.
*    lv_ikey = zbp_r_einv_hdr=>get_ikey( i_company_code = ls_invoice-companycode
*                                        i_year         = ls_invoice-fiscalyear
*                                        i_document     = ls_invoice-accountingdocument ).
*    IF ls_invoice-attachment IS INITIAL.
*      GET TIME STAMP FIELD DATA(lv_timestamp).
*
*      ls_invoice-attachment = zcl_einvoice=>get_preview_pdf( ).
*      ls_invoice-filename   = |{ lv_timestamp }_{ lv_ikey }.pdf|.
*      ls_invoice-mimetype   = 'application/pdf'.
*      ls_invoice-ikey = lv_ikey.
*      ls_invoice-%is_draft = if_abap_behv=>mk-on.
*
*      MODIFY ENTITIES OF zr_einv_hdr IN LOCAL MODE
*             ENTITY invoice
*             UPDATE FIELDS ( ikey attachment filename mimetype )
*             WITH VALUE #( ( %tky       = ls_invoice-%tky
*                             attachment = ls_invoice-attachment
*                             filename   = ls_invoice-filename
*                             mimetype   = ls_invoice-mimetype ) )
*             MAPPED mapped
*             FAILED failed
*             REPORTED reported.
*    ENDIF.

  ENDMETHOD.

  METHOD getpdf.


*    DATA(temp) = zbp_r_einv_hdr=>mc_sap_status-created.
*
*    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
*         ENTITY invoice
*         ALL FIELDS WITH CORRESPONDING #( keys )
*         RESULT DATA(lt_invoices).
*    GET TIME STAMP FIELD DATA(lv_timestamp).
*    DATA(ls_invoice) = lt_invoices[ 1 ].
*    ls_invoice-attachment = zcl_einvoice=>get_preview_pdf( ).
*    ls_invoice-filename   = |Test Preview{ lv_timestamp }.pdf|.
*    ls_invoice-mimetype   = 'application/pdf'.
*
*    MODIFY ENTITIES OF zr_einv_hdr IN LOCAL MODE
*           ENTITY invoice
*           UPDATE FIELDS ( attachment filename mimetype )
*           WITH VALUE #( ( %tky       = ls_invoice-%tky
*                           attachment = ls_invoice-attachment
*                           filename   = ls_invoice-filename
*                           mimetype   = ls_invoice-mimetype ) )
*           MAPPED mapped
*           FAILED failed
*           REPORTED reported.
*
*    result = VALUE #(
*                      ( %tky   = ls_invoice-%tky
*                        %param = ls_invoice ) ).
  ENDMETHOD.

  METHOD updatepdf.
    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices).
*
*    delete lt_invoices where %is_draft = '00'.
*    check lt_invoices is not initial.
*
*    data:
*        lv_timestamp type timestamp.
*
*        get time stamp field lv_timestamp.


*    loop at lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).
*
*      <lfs_invoice>-attachment = zcl_einvoice=>get_preview_pdf( ).
*      <lfs_invoice>-filename   = |Test Preview_{ lv_timestamp }.pdf|.
*      <lfs_invoice>-mimetype   = 'application/pdf'.
*
*    endloop.
*
*   MODIFY ENTITIES OF zr_einv_hdr IN LOCAL MODE
*             ENTITY invoice
*             UPDATE FIELDS ( attachment filename mimetype )
*             WITH VALUE #( for ls_invoice in lt_invoices
*                            ( %tky       = <lfs_invoice>-%tky
*                             attachment = <lfs_invoice>-attachment
*                             filename   = <lfs_invoice>-filename
*                             mimetype   = <lfs_invoice>-mimetype ) )
*
*             FAILED data(lt_failed)
*             REPORTED data(lt_reported).

  ENDMETHOD.

  METHOD resume.
  ENDMETHOD.

  METHOD precheck_update.
  ENDMETHOD.

  METHOD get_instance_features.
    DATA:
      status_for_create  TYPE RANGE OF zeinv_sap_sts,
      status_for_approve TYPE RANGE OF zeinv_sap_sts,
      status_for_delete  TYPE RANGE OF zeinv_sap_sts,
      status_for_adjust  TYPE RANGE OF zeinv_sap_sts,
      status_for_replace TYPE RANGE OF zeinv_sap_sts,
      status_for_preview TYPE RANGE OF zeinv_sap_sts.


    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(invoices)
       FAILED failed.

    status_for_create = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-new )
        ( low = zbp_r_einv_hdr=>mc_sap_status-deleted )
     ).
    status_for_preview = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-new )
        ( low = zbp_r_einv_hdr=>mc_sap_status-deleted )
        ( low = zbp_r_einv_hdr=>mc_sap_status-waiting )
     ).

    status_for_delete = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-waiting )
     ).

    status_for_adjust = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-new )
     ).
    "Và số hoá đơn gốc đã được duyệt: DocRefId -> Status = zbp_r_einv_hdr=>mc_sap_status-approved

    status_for_replace = VALUE #(
        sign = 'I'
        option = 'EQ'
        ( low = zbp_r_einv_hdr=>mc_sap_status-new )
     ).

    DATA: ls_instance_feature LIKE LINE OF result.

    LOOP AT invoices INTO DATA(invoice).

      "Default
      ls_instance_feature = VALUE #( %tky                       = invoice-%tky
                                     %action-previewinvoice     = if_abap_behv=>fc-o-disabled
                                     %action-deleteinvoicedraft = if_abap_behv=>fc-o-disabled
                                     %action-createinvoice      = if_abap_behv=>fc-o-disabled
                                     %action-adjustinvoice      = if_abap_behv=>fc-o-disabled
                                     %action-replaceinvoice     = if_abap_behv=>fc-o-disabled ).

      ls_instance_feature-%action-previewinvoice     = COND #( WHEN invoice-sapstatus IN status_for_preview
                                                               THEN if_abap_behv=>fc-o-enabled
                                                               ELSE if_abap_behv=>fc-o-disabled   ).

      ls_instance_feature-%action-deleteinvoicedraft = COND #( WHEN invoice-sapstatus IN status_for_delete
                                                               THEN if_abap_behv=>fc-o-enabled
                                                               ELSE if_abap_behv=>fc-o-disabled   ).

      CASE invoice-invoicetype.
        WHEN zbp_r_einv_hdr=>mc_invoice_type-origin.
          ls_instance_feature-%action-createinvoice = COND #( WHEN invoice-sapstatus IN status_for_create
                                                              THEN if_abap_behv=>fc-o-enabled
                                                              ELSE if_abap_behv=>fc-o-disabled   ).

        WHEN zbp_r_einv_hdr=>mc_invoice_type-cancel.
        WHEN zbp_r_einv_hdr=>mc_invoice_type-replace.
          ls_instance_feature-%action-replaceinvoice = COND #( WHEN invoice-sapstatus               IN status_for_replace
                                                                AND invoice-reference3idstatus  = zbp_r_einv_hdr=>mc_sap_status-approved
                                                               THEN if_abap_behv=>fc-o-enabled
                                                               ELSE if_abap_behv=>fc-o-disabled   ).
        WHEN zbp_r_einv_hdr=>mc_invoice_type-adjust.
          ls_instance_feature-%action-adjustinvoice = COND #( WHEN invoice-sapstatus               IN status_for_adjust
                                                               AND invoice-reference4idstatus  = zbp_r_einv_hdr=>mc_sap_status-approved
                                                              THEN if_abap_behv=>fc-o-enabled
                                                              ELSE if_abap_behv=>fc-o-disabled   ).

      ENDCASE.


      APPEND ls_instance_feature TO result.
    ENDLOOP.


*    VALUE #(
*        FOR invoice IN invoices
*        ( %tky                       = invoice-%tky
*
*          %action-previewinvoice     = if_abap_behv=>fc-o-enabled
*          %action-deleteinvoicedraft = COND #( WHEN invoice-sapstatus in status_for_delete
*                                               THEN if_abap_behv=>fc-o-enabled
*                                               ELSE if_abap_behv=>fc-o-disabled   )
*          %action-createinvoice      = COND #( WHEN invoice-sapstatus in status_for_create
*                                               THEN if_abap_behv=>fc-o-enabled
*                                               ELSE if_abap_behv=>fc-o-disabled   )
*          %action-adjustinvoice      = if_abap_behv=>fc-o-disabled
*          %action-replaceinvoice     = if_abap_behv=>fc-o-disabled ) ).

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD previewinvoice.
    DATA read_invoice_copilot   TYPE TABLE FOR READ IMPORT zr_einv_copilot.
    DATA create_invoice_copilot TYPE TABLE FOR CREATE zr_einv_copilot.
    DATA update_invoice_copilot TYPE TABLE FOR UPDATE zr_einv_copilot.
*    DATA lv_update_pdf TYPE abap_boolean VALUE abap_false.
    DATA: ls_journal_entry_key TYPE zbp_r_einv_hdr=>ty_journal_entry.
    DATA: lv_message TYPE string VALUE 'Preview invoice successfully'.
    DATA: lv_pdf TYPE xstring.


    DATA: lo_api          TYPE REF TO zcl_einvoice.
    DATA: ls_data_invoice TYPE zcl_einvoice=>ty_invoice,
          ls_response     TYPE zcl_einvoice=>ty_response-preview_invoice,
          ls_error        TYPE zcl_einvoice=>ty_error.

    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices)

         FAILED failed.

   READ TABLE lt_invoices INDEX 1 INTO DATA(ls_first_invoice).
    lo_api = zbp_r_einv_hdr=>get_instance_api( i_company = ls_first_invoice-CompanyCode )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code


*    DATA(ls_invoice) = lt_invoices[ 1 ].
    DATA lv_ikey TYPE zeinv_ikey.

    LOOP AT lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).
      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_journal_entry_key = VALUE #( company_code        = <lfs_invoice>-companycode
                                      fiscal_year         = <lfs_invoice>-fiscalyear
                                      accounting_document = <lfs_invoice>-accountingdocument ).
      IF <lfs_invoice>-ikey IS INITIAL.
        lv_ikey = zbp_r_einv_hdr=>get_ikey( ls_journal_entry_key ).
        <lfs_invoice>-ikey = lv_ikey.
      ENDIF.

      zbp_r_einv_hdr=>get_data_invoice(
        EXPORTING i_data_source = CONV #( <lfs_invoice>-typedatasource )
                  i_param       = ls_journal_entry_key
        IMPORTING es_invoice    = ls_data_invoice ).

      IF ls_data_invoice IS INITIAL.
        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
                        %state_area = 'ZEINVOICE'
                        %msg        = new_message_with_text( text = 'Không tìm thấy dữ liệu' ) )
               TO reported-invoice.

        CONTINUE.
      ENDIF.

      lo_api->get_preview_pdf( EXPORTING i_param        = ls_journal_entry_key
                                         i_serial       = CONV #( <lfs_invoice>-serial )
                                         i_data_invoice = ls_data_invoice
                               IMPORTING es_response    = ls_response
                                         es_error       = ls_error ).

      IF ls_error-code IS NOT INITIAL OR ls_error-exception = abap_true.
        lv_message = ls_error-message.
*        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
*        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
*                        %state_area = 'ZEINVOICE'
*                        %msg        = new_message_with_text( text = ls_error-message ) )
*               TO reported-invoice.

      ELSE.
        CLEAR: <lfs_invoice>-attachment, <lfs_invoice>-filename, <lfs_invoice>-mimetype.
        IF ls_response-pdf_xstring IS NOT INITIAL.
          lv_pdf = ls_response-pdf_xstring.
          zbp_r_einv_hdr=>pdf = lv_pdf.
          <lfs_invoice>-attachment = ls_response-pdf_xstring.
          <lfs_invoice>-filename   = |{ lv_timestamp }_{ <lfs_invoice>-accountingdocument }.pdf|.
          <lfs_invoice>-mimetype   = 'application/pdf'.
        ENDIF.

      ENDIF.

      READ ENTITIES OF zr_einv_copilot
                   ENTITY invoicecopilot
                   ALL FIELDS WITH VALUE #( ( companycode        = <lfs_invoice>-companycode
                                              fiscalyear         = <lfs_invoice>-fiscalyear
                                              accountingdocument = <lfs_invoice>-accountingdocument ) )
                   RESULT DATA(lt_invoice_copilot).

      IF lt_invoice_copilot IS INITIAL.
        APPEND VALUE #( %cid               = <lfs_invoice>-ikey
                        companycode        = <lfs_invoice>-companycode
                        fiscalyear         = <lfs_invoice>-fiscalyear
                        accountingdocument = <lfs_invoice>-accountingdocument
                        ikey               = <lfs_invoice>-ikey
                        serial             = <lfs_invoice>-serial
                        invoiceno          = <lfs_invoice>-invoiceno
                        sapstatus          = <lfs_invoice>-sapstatus
                        attachment         = <lfs_invoice>-attachment
                        mimetype           = <lfs_invoice>-mimetype
                        filename           = <lfs_invoice>-filename
                        typedatasource = <lfs_invoice>-typedatasource
                        message = lv_message
                        )
               TO create_invoice_copilot.
      ELSE.
        update_invoice_copilot = VALUE #( ( %tky       = lt_invoice_copilot[ 1 ]-%tky
                                            ikey       = <lfs_invoice>-ikey
                                            serial     = <lfs_invoice>-serial
                                            invoiceno  = <lfs_invoice>-invoiceno
                                            sapstatus  = <lfs_invoice>-sapstatus
                                            attachment = <lfs_invoice>-attachment
                                            mimetype   = <lfs_invoice>-mimetype
                                            filename   = <lfs_invoice>-filename
                        message = lv_message ) ).


      ENDIF.

    ENDLOOP.

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES BO E-Invoice Log
*------------------------------------------------------------------------
    zbp_r_einv_hdr=>add_einv_log( ).

*------------------------------------------------------------------------
    IF create_invoice_copilot IS NOT INITIAL.

      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             CREATE FIELDS ( companycode fiscalyear accountingdocument ikey typedatasource attachment mimetype filename message )" serial invoiceno sapstatus )
             WITH create_invoice_copilot
             REPORTED DATA(reported_create)
             " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(mapped_create)
             FAILED DATA(failed_create).
    ELSEIF update_invoice_copilot IS NOT INITIAL.

      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             UPDATE FIELDS ( ikey attachment mimetype filename message ) "serial invoiceno sapstatus )
             WITH update_invoice_copilot
             REPORTED DATA(reported_update)
             " TODO: variable is assigned but never used (ABAP cleaner)
             MAPPED DATA(mapped_update)
             FAILED DATA(failed_update).

    ENDIF.
*    IF reported_create IS NOT INITIAL.
*
*      reported-invoice = VALUE #( FOR ls_report IN reported_create-invoicecopilot
*                                  ( %tky        = lt_invoices[ 1 ]-%tky
*                                    %state_area = 'ZEINVOICE'
*                                    %msg        = ls_report-%msg ) ).
*      failed-invoice = VALUE #( FOR ls_failed IN failed_create-invoicecopilot
*                                ( %tky = lt_invoices[ 1 ]-%tky ) ).
*    ENDIF.
*
*    IF reported_update IS NOT INITIAL.
*      reported-invoice = VALUE #( FOR ls_report IN reported_update-invoicecopilot
*                                  ( %tky        = lt_invoices[ 1 ]-%tky
*                                    %state_area = 'ZEINVOICE'
*                                    %msg        = ls_report-%msg ) ).
*      failed-invoice = VALUE #( FOR ls_failed IN failed_update-invoicecopilot
*                                ( %tky = lt_invoices[ 1 ]-%tky ) ).
*    ENDIF.

    result = VALUE #( FOR ls_inv IN lt_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).

  ENDMETHOD.

  METHOD createinvoice.

    DATA read_invoice_copilot   TYPE TABLE FOR READ IMPORT zr_einv_copilot.
    DATA create_invoice_copilot TYPE TABLE FOR CREATE zr_einv_copilot.
    DATA update_invoice_copilot TYPE TABLE FOR UPDATE zr_einv_copilot.

    DATA: lo_api          TYPE REF TO zcl_einvoice.
    DATA: ls_data_invoice TYPE zcl_einvoice=>ty_invoice,
          ls_request      TYPE zcl_einvoice=>ty_response-create_invoice,
          ls_response     TYPE zcl_einvoice=>ty_response-create_invoice,
          ls_error        TYPE zcl_einvoice=>ty_error.

    DATA: lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
          ls_invoice_receive  LIKE LINE OF lt_invoices_receive
          .

    DATA lv_ikey TYPE zeinv_ikey.
    DATA: ls_journal_entry_key TYPE zbp_r_einv_hdr=>ty_journal_entry.
    DATA: lv_message TYPE string VALUE 'Successfully'.


    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices).

   READ TABLE lt_invoices INDEX 1 INTO DATA(ls_first_invoice).
    lo_api = zbp_r_einv_hdr=>get_instance_api( i_company = ls_first_invoice-CompanyCode )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code

    LOOP AT lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).
      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_journal_entry_key = VALUE #( company_code        = <lfs_invoice>-companycode
                                      fiscal_year         = <lfs_invoice>-fiscalyear
                                      accounting_document = <lfs_invoice>-accountingdocument ).
      IF <lfs_invoice>-ikey IS INITIAL.
        lv_ikey = zbp_r_einv_hdr=>get_ikey( ls_journal_entry_key ).
        <lfs_invoice>-ikey = lv_ikey.
      ENDIF.

      zbp_r_einv_hdr=>get_data_invoice(
              EXPORTING i_data_source = CONV #( <lfs_invoice>-typedatasource )
                        i_param       = ls_journal_entry_key
              IMPORTING es_invoice    = ls_data_invoice ).

      IF ls_data_invoice IS INITIAL.
        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
                        %state_area = 'ZEINVOICE'
                        %msg        = new_message_with_text( text = 'Không tìm thấy dữ liệu' ) )
               TO reported-invoice.

        CONTINUE.
      ENDIF.

*------------------------------------------------------------------------
* API Get Invoice by IKeys
*------------------------------------------------------------------------
      lo_api->get_invoice_by_ikeys(
        EXPORTING
          it_ikeys    = VALUE #( ( CONV #( <lfs_invoice>-ikey ) ) )
        IMPORTING
          et_invoices = lt_invoices_receive
          es_error    = ls_error
      ).

      IF lt_invoices_receive IS NOT INITIAL.
        ls_invoice_receive = lt_invoices_receive[ 1 ].
        IF <lfs_invoice>-sapstatus <> ls_invoice_receive-invoice_status AND
          (   ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved OR
              ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-waiting ).

          <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
          IF ls_invoice_receive-no <> 0.
            <lfs_invoice>-invoiceno = ls_invoice_receive-no.
          ENDIF.
*          CLEAR ls_error.
*          lo_api->update_invoice(
*            EXPORTING
*              is_journal_entry   = ls_journal_entry_key
*              is_invoice_receive = ls_invoice_receive
*            IMPORTING
*              es_error           = ls_error
*          ).
*          IF ls_error-code IS INITIAL.
*            <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
*            IF ls_invoice_receive-no <> 0.
*              <lfs_invoice>-invoiceno = ls_invoice_receive-no.
*            ENDIF.
*          ENDIF.
        ENDIF.

      ELSE.

        CLEAR ls_error.
        lo_api->create_invoice( EXPORTING i_data      = ls_data_invoice
                                          i_serial    = CONV #( <lfs_invoice>-serial )
                                IMPORTING es_response = ls_response
                                          es_error    = ls_error ).
        IF ls_response-status = '2'.
          <lfs_invoice>-sapstatus = zbp_r_einv_hdr=>mc_sap_status-waiting.
        ENDIF.

      ENDIF.

      IF ls_error-code IS NOT INITIAL OR ls_error-exception = abap_true.
        lv_message = ls_error-message.
      ENDIF.

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES BO E-Invoice Log
*------------------------------------------------------------------------
      zbp_r_einv_hdr=>add_einv_log( ).

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES
*------------------------------------------------------------------------
      READ ENTITIES OF zr_einv_copilot
           ENTITY invoicecopilot
           ALL FIELDS WITH VALUE #( ( companycode        = <lfs_invoice>-companycode
                                      fiscalyear         = <lfs_invoice>-fiscalyear
                                      accountingdocument = <lfs_invoice>-accountingdocument ) )
           RESULT DATA(lt_invoice_copilot).
      IF lt_invoice_copilot IS INITIAL.
        APPEND VALUE #( %cid               = lv_ikey
                        companycode        = <lfs_invoice>-companycode
                        fiscalyear         = <lfs_invoice>-fiscalyear
                        accountingdocument = <lfs_invoice>-accountingdocument
                        ikey               = <lfs_invoice>-ikey
                        serial             = <lfs_invoice>-serial
                        invoiceno          = <lfs_invoice>-invoiceno
                        sapstatus          = <lfs_invoice>-sapstatus
                        typedatasource = <lfs_invoice>-typedatasource
                        message            = lv_message )
               TO create_invoice_copilot.
      ELSE.
        APPEND VALUE #( %tky      = lt_invoice_copilot[ 1 ]-%tky
                        ikey      = <lfs_invoice>-ikey
                        serial    = <lfs_invoice>-serial
                        invoiceno = <lfs_invoice>-invoiceno
                        sapstatus = <lfs_invoice>-sapstatus
                        message   = lv_message )
              TO update_invoice_copilot.
      ENDIF.
    ENDLOOP.


    IF create_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             CREATE FIELDS ( companycode fiscalyear accountingdocument ikey invoiceno serial message sapstatus typedatasource )
             WITH create_invoice_copilot
             REPORTED DATA(reported_create)
             MAPPED DATA(mapped_create)
             FAILED DATA(failed_create).

    ELSEIF update_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             UPDATE FIELDS ( ikey invoiceno serial message sapstatus )
             WITH update_invoice_copilot
             REPORTED DATA(reported_update)
             MAPPED DATA(mapped_update)
             FAILED DATA(failed_update).

    ENDIF.


    result = VALUE #( FOR ls_inv IN lt_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).

  ENDMETHOD.

  METHOD adjustinvoice.
    DATA read_invoice_copilot   TYPE TABLE FOR READ IMPORT zr_einv_copilot.
    DATA create_invoice_copilot TYPE TABLE FOR CREATE zr_einv_copilot.
    DATA update_invoice_copilot TYPE TABLE FOR UPDATE zr_einv_copilot.

    DATA: lo_api          TYPE REF TO zcl_einvoice.
    DATA: ls_data_invoice        TYPE zcl_einvoice=>ty_invoice,
          ls_data_adjust_invoice TYPE zcl_einvoice=>ty_adjust_invoice,
          ls_request             TYPE zcl_einvoice=>ty_response-adjust_invoice,
          ls_response            TYPE zcl_einvoice=>ty_response-adjust_invoice,
          ls_error               TYPE zcl_einvoice=>ty_error.

    DATA: lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
          ls_invoice_receive  LIKE LINE OF lt_invoices_receive
          .

    DATA lv_ikey TYPE zeinv_ikey.
    DATA: ls_journal_entry_key TYPE zbp_r_einv_hdr=>ty_journal_entry.
    DATA: lv_message TYPE string VALUE 'Successfully'.


    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices).

   READ TABLE lt_invoices INDEX 1 INTO DATA(ls_first_invoice).
    lo_api = zbp_r_einv_hdr=>get_instance_api( i_company = ls_first_invoice-CompanyCode )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code

    LOOP AT lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).
      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_journal_entry_key = VALUE #( company_code        = <lfs_invoice>-companycode
                                      fiscal_year         = <lfs_invoice>-fiscalyear
                                      accounting_document = <lfs_invoice>-accountingdocument ).

      <lfs_invoice>-ikey = zbp_r_einv_hdr=>get_ikey( ls_journal_entry_key ).

      zbp_r_einv_hdr=>get_data_invoice(
              EXPORTING i_data_source = CONV #( <lfs_invoice>-typedatasource )
                        i_param       = ls_journal_entry_key
              IMPORTING es_invoice    = ls_data_invoice ).

      IF ls_data_invoice IS INITIAL.
        lv_message = 'Không tìm thấy dữ liệu'.
        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
                        %state_area = 'ZEINVOICE'
                        %msg        = new_message_with_text( text = lv_message ) )
               TO reported-invoice.

        CONTINUE.
      ENDIF.

      IF <lfs_invoice>-loaidieuchinh IS INITIAL.
        lv_message = 'Không tìm thấy loại điều chỉnh'.
        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
                        %state_area = 'ZEINVOICE'
                        %msg        = new_message_with_text( text = lv_message ) )
               TO reported-invoice.

        CONTINUE.
      ENDIF.

      ls_data_adjust_invoice = CORRESPONDING #( ls_data_invoice ).
      CASE <lfs_invoice>-loaidieuchinh.
        WHEN '1'.
          ls_data_adjust_invoice-type = '2'.
        WHEN '-1'.
          ls_data_adjust_invoice-type = '3'.
        WHEN OTHERS.
          ls_data_adjust_invoice-type = '4'.
      ENDCASE.
*------------------------------------------------------------------------
* API Get Invoice by IKeys
*------------------------------------------------------------------------
      lo_api->get_invoice_by_ikeys(
        EXPORTING
          it_ikeys    = VALUE #( ( CONV #( <lfs_invoice>-ikey ) ) )
        IMPORTING
          et_invoices = lt_invoices_receive
          es_error    = ls_error
      ).

      IF lt_invoices_receive IS NOT INITIAL.
        ls_invoice_receive = lt_invoices_receive[ 1 ].
        IF <lfs_invoice>-sapstatus <> ls_invoice_receive-invoice_status AND
          (   ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved OR
              ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-waiting ).

          <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
          IF ls_invoice_receive-no <> 0.
            <lfs_invoice>-invoiceno = ls_invoice_receive-no.
          ENDIF.
        ENDIF.

      ELSE.

        CLEAR ls_error.
        lo_api->adjust_invoice( EXPORTING i_data      = ls_data_adjust_invoice
                                          i_serial    = CONV #( <lfs_invoice>-serial )
                                          i_ikey_ref  = <lfs_invoice>-reference4idikey
                                IMPORTING es_response = ls_response
                                          es_error    = ls_error ).
        IF ls_response-status = '2'.
          <lfs_invoice>-sapstatus = zbp_r_einv_hdr=>mc_sap_status-waiting.
        ENDIF.

      ENDIF.

      IF ls_error-code IS NOT INITIAL OR ls_error-exception = abap_true.
        lv_message = ls_error-message.
      ENDIF.

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES BO E-Invoice Log
*------------------------------------------------------------------------
      zbp_r_einv_hdr=>add_einv_log( ).

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES
*------------------------------------------------------------------------
      READ ENTITIES OF zr_einv_copilot
           ENTITY invoicecopilot
           ALL FIELDS WITH VALUE #( ( companycode        = <lfs_invoice>-companycode
                                      fiscalyear         = <lfs_invoice>-fiscalyear
                                      accountingdocument = <lfs_invoice>-accountingdocument ) )
           RESULT DATA(lt_invoice_copilot).
      IF lt_invoice_copilot IS INITIAL.
        APPEND VALUE #( %cid               = lv_ikey
                        companycode        = <lfs_invoice>-companycode
                        fiscalyear         = <lfs_invoice>-fiscalyear
                        accountingdocument = <lfs_invoice>-accountingdocument
                        ikey               = <lfs_invoice>-ikey
                        serial             = <lfs_invoice>-serial
                        invoiceno          = <lfs_invoice>-invoiceno
                        sapstatus          = <lfs_invoice>-sapstatus
                        typedatasource = <lfs_invoice>-typedatasource
                        message            = lv_message )
               TO create_invoice_copilot.
      ELSE.
        APPEND VALUE #( %tky      = lt_invoice_copilot[ 1 ]-%tky
                        ikey      = <lfs_invoice>-ikey
                        serial    = <lfs_invoice>-serial
                        invoiceno = <lfs_invoice>-invoiceno
                        sapstatus = <lfs_invoice>-sapstatus
                        message   = lv_message )
              TO update_invoice_copilot.
      ENDIF.
    ENDLOOP.


    IF create_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             CREATE FIELDS ( companycode fiscalyear accountingdocument ikey invoiceno serial message sapstatus typedatasource  )
             WITH create_invoice_copilot
             REPORTED DATA(reported_create)
             MAPPED DATA(mapped_create)
             FAILED DATA(failed_create).

    ELSEIF update_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             UPDATE FIELDS ( ikey invoiceno serial message sapstatus )
             WITH update_invoice_copilot
             REPORTED DATA(reported_update)
             MAPPED DATA(mapped_update)
             FAILED DATA(failed_update).

    ENDIF.


    result = VALUE #( FOR ls_inv IN lt_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).
  ENDMETHOD.

  METHOD replaceinvoice.
    DATA read_invoice_copilot   TYPE TABLE FOR READ IMPORT zr_einv_copilot.
    DATA create_invoice_copilot TYPE TABLE FOR CREATE zr_einv_copilot.
    DATA update_invoice_copilot TYPE TABLE FOR UPDATE zr_einv_copilot.

    DATA: lo_api          TYPE REF TO zcl_einvoice.
    DATA: ls_data_invoice         TYPE zcl_einvoice=>ty_invoice,
          ls_data_replace_invoice TYPE zcl_einvoice=>ty_replace_invoice,
          ls_request              TYPE zcl_einvoice=>ty_response-replace_invoice,
          ls_response             TYPE zcl_einvoice=>ty_response-replace_invoice,
          ls_error                TYPE zcl_einvoice=>ty_error.

    DATA: lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
          ls_invoice_receive  LIKE LINE OF lt_invoices_receive
          .

    DATA lv_ikey TYPE zeinv_ikey.
    DATA: ls_journal_entry_key TYPE zbp_r_einv_hdr=>ty_journal_entry.
    DATA: lv_message TYPE string VALUE 'Successfully'.


    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices).

   READ TABLE lt_invoices INDEX 1 INTO DATA(ls_first_invoice).
    lo_api = zbp_r_einv_hdr=>get_instance_api( i_company = ls_first_invoice-CompanyCode )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code

    LOOP AT lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).
      GET TIME STAMP FIELD DATA(lv_timestamp).
      ls_journal_entry_key = VALUE #( company_code        = <lfs_invoice>-companycode
                                      fiscal_year         = <lfs_invoice>-fiscalyear
                                      accounting_document = <lfs_invoice>-accountingdocument ).

      <lfs_invoice>-ikey = zbp_r_einv_hdr=>get_ikey( ls_journal_entry_key ).

      zbp_r_einv_hdr=>get_data_invoice(
              EXPORTING i_data_source = CONV #( <lfs_invoice>-typedatasource )
                        i_param       = ls_journal_entry_key
              IMPORTING es_invoice    = ls_data_invoice ).

      IF ls_data_invoice IS INITIAL.
        lv_message = 'Không tìm thấy loại điều chỉnh'.
        APPEND VALUE #( %tky = <lfs_invoice>-%tky ) TO failed-invoice.
        APPEND VALUE #( %tky        = <lfs_invoice>-%tky
                        %state_area = 'ZEINVOICE'
                        %msg        = new_message_with_text( text = lv_message ) )
               TO reported-invoice.

        CONTINUE.
      ENDIF.
      ls_data_replace_invoice = CORRESPONDING #( ls_data_invoice ).
*------------------------------------------------------------------------
* API Get Invoice by IKeys
*------------------------------------------------------------------------
      lo_api->get_invoice_by_ikeys(
        EXPORTING
          it_ikeys    = VALUE #( ( CONV #( <lfs_invoice>-ikey ) ) )
        IMPORTING
          et_invoices = lt_invoices_receive
          es_error    = ls_error
      ).

      IF lt_invoices_receive IS NOT INITIAL.
        ls_invoice_receive = lt_invoices_receive[ 1 ].
        IF <lfs_invoice>-sapstatus <> ls_invoice_receive-invoice_status AND
          (   ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved OR
              ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-waiting ).

          <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
          IF ls_invoice_receive-no <> 0.
            <lfs_invoice>-invoiceno = ls_invoice_receive-no.
          ENDIF.
*          CLEAR ls_error.
*          lo_api->update_invoice(
*            EXPORTING
*              is_journal_entry   = ls_journal_entry_key
*              is_invoice_receive = ls_invoice_receive
*            IMPORTING
*              es_error           = ls_error
*          ).
*          IF ls_error-code IS INITIAL.
*            <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
*            IF ls_invoice_receive-no <> 0.
*              <lfs_invoice>-invoiceno = ls_invoice_receive-no.
*            ENDIF.
*          ENDIF.
        ENDIF.

      ELSE.

        CLEAR ls_error.
        lo_api->replace_invoice( EXPORTING i_data      = ls_data_replace_invoice
                                          i_serial    = CONV #( <lfs_invoice>-serial )
                                          i_ikey_ref  = <lfs_invoice>-reference3idikey
                                IMPORTING es_response = ls_response
                                          es_error    = ls_error ).
        IF ls_response-status = '2'.
          <lfs_invoice>-sapstatus = zbp_r_einv_hdr=>mc_sap_status-waiting.
        ENDIF.

      ENDIF.

      IF ls_error-code IS NOT INITIAL OR ls_error-exception = abap_true.
        lv_message = ls_error-message.
      ENDIF.

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES BO E-Invoice Log
*------------------------------------------------------------------------
      zbp_r_einv_hdr=>add_einv_log( ).

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES
*------------------------------------------------------------------------
      READ ENTITIES OF zr_einv_copilot
           ENTITY invoicecopilot
           ALL FIELDS WITH VALUE #( ( companycode        = <lfs_invoice>-companycode
                                      fiscalyear         = <lfs_invoice>-fiscalyear
                                      accountingdocument = <lfs_invoice>-accountingdocument ) )
           RESULT DATA(lt_invoice_copilot).
      IF lt_invoice_copilot IS INITIAL.
        APPEND VALUE #( %cid               = lv_ikey
                        companycode        = <lfs_invoice>-companycode
                        fiscalyear         = <lfs_invoice>-fiscalyear
                        accountingdocument = <lfs_invoice>-accountingdocument
                        ikey               = <lfs_invoice>-ikey
                        serial             = <lfs_invoice>-serial
                        invoiceno          = <lfs_invoice>-invoiceno
                        sapstatus          = <lfs_invoice>-sapstatus
                        typedatasource = <lfs_invoice>-typedatasource
                        message            = lv_message )
               TO create_invoice_copilot.
      ELSE.
        APPEND VALUE #( %tky      = lt_invoice_copilot[ 1 ]-%tky
                        ikey      = <lfs_invoice>-ikey
                        serial    = <lfs_invoice>-serial
                        invoiceno = <lfs_invoice>-invoiceno
                        sapstatus = <lfs_invoice>-sapstatus
                        message   = lv_message )
              TO update_invoice_copilot.
      ENDIF.
    ENDLOOP.


    IF create_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             CREATE FIELDS ( companycode fiscalyear accountingdocument ikey invoiceno serial message sapstatus typedatasource )
             WITH create_invoice_copilot
             REPORTED DATA(reported_create)
             MAPPED DATA(mapped_create)
             FAILED DATA(failed_create).

    ELSEIF update_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             UPDATE FIELDS ( ikey invoiceno serial message sapstatus )
             WITH update_invoice_copilot
             REPORTED DATA(reported_update)
             MAPPED DATA(mapped_update)
             FAILED DATA(failed_update).

    ENDIF.


    result = VALUE #( FOR ls_inv IN lt_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).
  ENDMETHOD.

  METHOD deleteinvoicedraft.

    DATA read_invoice_copilot   TYPE TABLE FOR READ IMPORT zr_einv_copilot.
    DATA create_invoice_copilot TYPE TABLE FOR CREATE zr_einv_copilot.
    DATA update_invoice_copilot TYPE TABLE FOR UPDATE zr_einv_copilot.
    DATA: lo_api          TYPE REF TO zcl_einvoice.
    DATA: lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive,
          ls_invoice_receive  LIKE LINE OF lt_invoices_receive,
          ls_error            TYPE zcl_einvoice=>ty_error,
          ls_response         TYPE zcl_einvoice=>ty_base_response
          .

    DATA lv_ikey TYPE zeinv_ikey.
    DATA: ls_journal_entry_key TYPE zbp_r_einv_hdr=>ty_journal_entry.
    DATA: lv_message TYPE string VALUE 'Successfully'.

    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(lt_invoices)
         FAILED failed.

   READ TABLE lt_invoices INDEX 1 INTO DATA(ls_first_invoice).
    lo_api = zbp_r_einv_hdr=>get_instance_api( i_company = ls_first_invoice-CompanyCode )."ViHT9/15.04.2026/Update E-Invoice Easy connect company code


    LOOP AT lt_invoices ASSIGNING FIELD-SYMBOL(<lfs_invoice>).

*------------------------------------------------------------------------
* API Get Invoice by IKeys
*------------------------------------------------------------------------
      lo_api->get_invoice_by_ikeys(
        EXPORTING
          it_ikeys    = VALUE #( ( CONV #( <lfs_invoice>-ikey ) ) )
        IMPORTING
          et_invoices = lt_invoices_receive
          es_error    = ls_error
      ).

      IF lt_invoices_receive IS NOT INITIAL.
        ls_invoice_receive = lt_invoices_receive[ 1 ].
        IF     <lfs_invoice>-sapstatus           <> ls_invoice_receive-invoice_status
           AND ls_invoice_receive-invoice_status  = zbp_r_einv_hdr=>mc_sap_status-approved.

          <lfs_invoice>-sapstatus = ls_invoice_receive-invoice_status.
          IF ls_invoice_receive-no <> 0.
            <lfs_invoice>-invoiceno = ls_invoice_receive-no.
          ENDIF.

        ELSE.

          CLEAR ls_error.
          lo_api->delete_invoice_draft( EXPORTING i_ikey      = <lfs_invoice>-ikey
                                        IMPORTING es_response = ls_response
                                                  es_error    = ls_error ).
          IF ls_response-status = '2'.
            <lfs_invoice>-sapstatus = zbp_r_einv_hdr=>mc_sap_status-deleted.
          ENDIF.
        ENDIF.

      ENDIF.

      IF ls_error-code IS NOT INITIAL OR ls_error-exception = abap_true.
        lv_message = ls_error-message.
      ENDIF.

*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES BO E-Invoice Log
*------------------------------------------------------------------------
      zbp_r_einv_hdr=>add_einv_log( ).

*------------------------------------------------------------------------
* Business Object READ ENTITIES
*------------------------------------------------------------------------
      READ ENTITIES OF zr_einv_copilot
           ENTITY invoicecopilot
           ALL FIELDS WITH VALUE #( ( companycode        = <lfs_invoice>-companycode
                                      fiscalyear         = <lfs_invoice>-fiscalyear
                                      accountingdocument = <lfs_invoice>-accountingdocument ) )
           RESULT DATA(lt_invoice_copilot).
      IF lt_invoice_copilot IS INITIAL.
        APPEND VALUE #( %cid               = lv_ikey
                        companycode        = <lfs_invoice>-companycode
                        fiscalyear         = <lfs_invoice>-fiscalyear
                        accountingdocument = <lfs_invoice>-accountingdocument
                        ikey               = <lfs_invoice>-ikey
                        serial             = <lfs_invoice>-serial
                        invoiceno          = <lfs_invoice>-invoiceno
                        sapstatus          = <lfs_invoice>-sapstatus
                        message            = lv_message )
               TO create_invoice_copilot.
      ELSE.
        APPEND VALUE #( %tky      = lt_invoice_copilot[ 1 ]-%tky
                        ikey      = <lfs_invoice>-ikey
                        serial    = <lfs_invoice>-serial
                        invoiceno = <lfs_invoice>-invoiceno
                        sapstatus = <lfs_invoice>-sapstatus
                        message   = lv_message )
              TO update_invoice_copilot.
      ENDIF.


    ENDLOOP.


*------------------------------------------------------------------------
* Business Object MODIFY ENTITIES
*------------------------------------------------------------------------
    IF create_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             CREATE FIELDS ( companycode fiscalyear accountingdocument ikey invoiceno serial message sapstatus  )
             WITH create_invoice_copilot
             REPORTED DATA(reported_create)
             MAPPED DATA(mapped_create)
             FAILED DATA(failed_create).

    ELSEIF update_invoice_copilot IS NOT INITIAL.
      MODIFY ENTITIES OF zr_einv_copilot
             ENTITY invoicecopilot
             UPDATE FIELDS ( ikey invoiceno serial message sapstatus )
             WITH update_invoice_copilot
             REPORTED DATA(reported_update)
             MAPPED DATA(mapped_update)
             FAILED DATA(failed_update).

    ENDIF.

    result = VALUE #( FOR ls_inv IN lt_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).

  ENDMETHOD.

  METHOD refreshinvoicestatus.
    READ ENTITIES OF zr_einv_hdr IN LOCAL MODE
         ENTITY invoice
         ALL FIELDS WITH CORRESPONDING #( keys )
         RESULT DATA(et_invoices)
         FAILED failed.

    DATA lv_count_deleted    TYPE int4.
    DATA lv_count_approved   TYPE int4.
    DATA lr_condition_status TYPE RANGE OF zeinv_easy_sts.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    TYPES: BEGIN OF ty_ikey,
         ikey        TYPE string,
         company_code TYPE bukrs,
       END OF ty_ikey.
    DATA LV_company_code TYPE bukrs.
"ViHT9/15.04.2026/Update E-Invoice Easy connect company code
    lr_condition_status = VALUE #( sign   = 'I'
                                   option = 'EQ'
                                   ( low = zbp_r_einv_hdr=>mc_sap_status-waiting ) ).

    SELECT company_code,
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
    DATA lo_api_invoice      TYPE REF TO zcl_einvoice.
    DATA lt_invoices_receive TYPE zcl_einvoice=>tt_invoice_receive.
    DATA ls_invoice_receive  LIKE LINE OF lt_invoices_receive.
    DATA ls_error            TYPE zcl_einvoice=>ty_error.
    DATA ls_je               TYPE zcl_einvoice=>ty_journal_entry.
    DATA ls_invoice          LIKE LINE OF lt_invoices.


*    lo_api_invoice = NEW #( ).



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
          ls_invoice_receive-no             = ''.

      ENDTRY.

      ls_invoice = lt_invoices[ ikey = ikey-ikey ].
      IF ls_invoice-sap_status = ls_invoice_receive-invoice_status.
        CONTINUE.
      ENDIF.

      IF ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-deleted.
*          APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
*                                                        text     = |{ ikey } deleted| ) )
*                 TO reported-invoice.
      ENDIF.

      ls_je = VALUE #( company_code        = ls_invoice-company_code
                       fiscal_year         = ls_invoice-fiscal_year
                       accounting_document = ls_invoice-accounting_document ).

      CLEAR ls_error.
      lo_api_invoice->update_invoice( EXPORTING is_journal_entry   = ls_je
                                                is_invoice_receive = ls_invoice_receive
                                      IMPORTING es_error           = ls_error ).
      IF ls_error-message IS NOT INITIAL.
*          APPEND VALUE #(
*              %msg = new_message_with_text(
*                         severity = if_abap_behv_message=>severity-information
*                         text     = |Error updating invoice - { ikey }: [{ ls_error-code }]{ ls_error-message }| ) )
*                 TO reported-invoice.
        CONTINUE.
      ENDIF.

      IF    ls_invoice_receive-invoice_status <> zbp_r_einv_hdr=>mc_sap_status-approved
         OR ls_invoice_receive-no             IS INITIAL
         OR ls_invoice_receive-no              = '0'.
        CONTINUE.
      ENDIF.

      lv_count_approved += 1.

      IF ls_invoice_receive-invoice_status = zbp_r_einv_hdr=>mc_sap_status-approved.
*          APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
*                                                        text     = |{ ikey } approved| ) )
*                 TO reported-invoice.
      ENDIF.

*      assign et_invoices[ Ikey = ikey ] to field-symbol(<fs_invoice>).
*      check <fs_invoice> IS ASSIGNED.
*      check <fs_invoice>-TypeDataSource <> 'BILL'.

      "Với type BILL -> không có chứng từ, không thể update Document Reference ID
      CHECK ls_invoice-type_data_source <> 'BILL'.
      " Update Document Reference ID
      CLEAR ls_error.
      lo_api_invoice->job_update_invoice_no( EXPORTING is_journal_entry   = ls_je
                                                       is_invoice_receive = ls_invoice_receive
                                             IMPORTING es_error           = ls_error ).
      IF ls_error-message IS NOT INITIAL.
        APPEND VALUE #(
            %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-information
                       text     = |Error updating Document Reference ID - { ikey-ikey }: [{ ls_error-code }]{ ls_error-message }| ) )
               TO reported-invoice.
      ENDIF.

    ENDLOOP.

    IF lv_count_deleted > 0.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                    text     = |{ lv_count_deleted } invoices deleted| ) )
             TO reported-invoice.
    ENDIF.
    IF lv_count_approved > 0.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-success
                                                    text     = |{ lv_count_approved } invoices approved| ) )
             TO reported-invoice.
    ENDIF.

    IF lv_count_approved = 0 AND lv_count_deleted = 0.
      APPEND VALUE #( %msg = new_message_with_text( severity = if_abap_behv_message=>severity-information
                                                    text     = |No updates| ) )

             TO reported-invoice.
    ENDIF.

    result = VALUE #( FOR ls_inv IN et_invoices
                      ( %tky   = ls_inv-%tky
                        %param = ls_inv ) ).
  ENDMETHOD.

ENDCLASS.
