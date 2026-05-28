@Metadata.allowExtensions: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E-Invoice'
//@ObjectModel.semanticKey: ['Ikey']
define root view entity ZC_EINV_HDR
  provider contract transactional_query
  as projection on ZR_EINV_HDR
{
      @Consumption.valueHelpDefinition: [
              { entity:  { name:    'I_CompanyCodeStdVH',
                           element: 'CompanyCode' }
              }]
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
      AccountingDocumentType,
      TypeDataSource,
      PostingDate,

      BillingDocument,
      BillingDocumentType,

      IsReversed,
      DocumentReferenceID,
      Reference3ID,
      Reference4ID,
      Customer,
      CustomerName,
      CustomerAddress,
      STK,
      LoaiDieuChinh,
      TotalAmount,
      TransactionCurrency,
      Ikey,
      Serial,
      InvoiceNo,
      @ObjectModel.text.element: ['InvoiceStatusText']
      SapStatus,
      _InvoiceStatusText.StatusText as InvoiceStatusText      : localized,

      @ObjectModel.text.element: ['InvoiceTypeDescription']
      InvoiceType                   as InvType,
      _InvoiceTypeText.Description  as InvoiceTypeDescription : localized,
      PaymentMethodsList,
      PaymentMethodName,
      Message,
      EasyStatus,
      Attachment,
      FileName,
      MimeType,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _Invoice,
      _InvoiceLog : redirected to ZC_EINV_LOG,
      _JournalEntry,
      _JournalEntryItem,
      _InvoiceStatusText,
      _InvoiceTypeText

}
