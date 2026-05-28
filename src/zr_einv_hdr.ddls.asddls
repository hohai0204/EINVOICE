@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: '###GENERATED Core Data Service Entity'

@Metadata.allowExtensions: true

define root view entity ZR_EINV_HDR
  as select from zi_einv_doc as Doc

  association [1]    to ztb_einv_hdr        as _Invoice           on  _Invoice.accounting_document = $projection.AccountingDocument
                                                                  and _Invoice.fiscal_year         = $projection.FiscalYear
                                                                  and _Invoice.company_code        = $projection.CompanyCode

  association [1..*] to ZR_EINV_LOG         as _InvoiceLog        on  _InvoiceLog.Ikey = $projection.Ikey

  //  association [1]    to ztb_einv_log   as _LogInvoice           on  _LogInvoice.Ikey = $projection.Ikey
  association [1..*] to zi_einv_status      as _InvoiceStatusText on  $projection.SapStatus = _InvoiceStatusText.Status

  association [1..*] to zi_invoice_type     as _InvoiceTypeText   on  $projection.InvoiceType = _InvoiceTypeText.Type

  association [1]    to zi_einv_invoice_ref as _InvoiceRefReplace on  _InvoiceRefReplace.DocumentReferenceID = $projection.Reference3ID
  association [1]    to zi_einv_invoice_ref as _InvoiceRefAdjust  on  _InvoiceRefAdjust.DocumentReferenceID = $projection.Reference4ID

{
  key cast(Doc.CompanyCode as zcompany_code preserving type)                              as CompanyCode,
  key cast(Doc.FiscalYear as zfiscal_year preserving type)                                as FiscalYear,
  key cast(Doc.AccountingDocument as zaccounting_document preserving type)                as AccountingDocument,

      cast(Doc.AccountingDocumentType as abap.char(2))                                    as AccountingDocumentType,
      Doc.TypeDataSource,
      Doc.PostingDate,
      coalesce(Doc.BillingDocument, '')                                                   as BillingDocument,
      coalesce(Doc.BillingDocumentType, '')                                               as BillingDocumentType,
      cast(Doc.IsReversed as abap.char(1))                                                as IsReversed,


      //      case when Doc.DocumentReferenceID is not initial then Doc.DocumentReferenceID
      //           else _Invoice.invoice_no
      //      end                                                                                 as DocumentReferenceID,
      case when  Doc.DocumentReferenceID is not initial then Doc.DocumentReferenceID
      when Doc.TypeDataSource = 'BILL' and _Invoice.invoice_no is not initial then concat(_Invoice.serial,concat('.',_Invoice.invoice_no))
      else '' end                                                                         as DocumentReferenceID,

      // Thay the
      Doc.Reference3ID,
      _InvoiceRefReplace.Ikey                                                             as Reference3IDIkey,
      _InvoiceRefReplace.SapStatus                                                        as Reference3IDStatus,

      // Dieu chinh
      Doc.Reference4ID,
      _InvoiceRefAdjust.Ikey                                                              as Reference4IDIkey,
      _InvoiceRefAdjust.SapStatus                                                         as Reference4IDStatus,

      Doc.Customer,
      Doc.CustomerName,
      Doc.CustomerAddress,
      @ObjectModel.text.element: ['PaymentMethodName']
      Doc.PaymentMethodsList,
      cast(Doc.PaymentMethodName as text30)                                               as PaymentMethodName,

      case when Doc.IsReversed = 'X' then '2'
        else(case when $projection.reference3id is not initial and $projection.reference4id is initial then '3'
                  when $projection.reference4id is not initial and $projection.reference3id is initial  then '4'
                  else '1' end
            )
      end                                                                                 as InvoiceType,

      // Invoice
      Doc.LoaiDieuChinh,
      Doc.STK,

      cast(TransactionCurrency as zeinv_curr preserving type )                            as TransactionCurrency,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      cast(TotalAmount as abap.curr(23,2))                                                as TotalAmount,


      _Invoice.ikey                                                                       as Ikey,

      case when _Invoice.serial is not initial then _Invoice.serial else Doc.Serial
      end                                                                                 as Serial,

      _Invoice.invoice_no                                                                 as InvoiceNo,
      //      case when _Invoice.sap_status is not initial then _Invoice.sap_status
      //      else '-2' end                                                        as SapStatus,
      //      coalesce(_Invoice.sap_status, '-2')                                  as SapStatus,
      case when _Invoice.sap_status is not initial then _Invoice.sap_status else '-2' end as SapStatus,
      _Invoice.easy_status                                                                as EasyStatus,
      _Invoice.message                                                                    as Message,
      @Semantics.largeObject: { mimeType: 'MimeType', fileName: 'FileName', contentDispositionPreference: #INLINE }
      _Invoice.attachment                                                                 as Attachment,

      _Invoice.file_name                                                                  as FileName,

      @Semantics.mimeType: true
      _Invoice.mime_type                                                                  as MimeType,


      @Semantics.user.createdBy: true
      _Invoice.created_by                                                                 as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      _Invoice.created_at                                                                 as CreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      _Invoice.local_last_changed_by                                                      as LocalLastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      _Invoice.local_last_changed_at                                                      as LocalLastChangedAt,

      @Semantics.systemDateTime.lastChangedAt: true
      _Invoice.last_changed_at                                                            as LastChangedAt,

      /* Associations */
      Doc._JournalEntry,
      Doc._JournalEntryItem,

      _Invoice,
      _InvoiceLog,

      _InvoiceStatusText,
      _InvoiceTypeText
}
