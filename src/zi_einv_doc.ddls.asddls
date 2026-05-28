@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity document E-Invoice'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_einv_doc
  as select from ZI_EINV_FI_DOC_BASE as _Base
  association [1]    to I_JournalEntry            as _JournalEntry            on  $projection.CompanyCode        = _JournalEntry.CompanyCode
                                                                              and $projection.FiscalYear         = _JournalEntry.FiscalYear
                                                                              and $projection.AccountingDocument = _JournalEntry.AccountingDocument


  association [1..*] to I_JournalEntryItem        as _JournalEntryItem        on  $projection.CompanyCode        = _JournalEntryItem.CompanyCode
                                                                              and $projection.FiscalYear         = _JournalEntryItem.FiscalYear
                                                                              and $projection.AccountingDocument = _JournalEntryItem.AccountingDocument
  association [1..1] to I_OperationalAcctgDocItem as _OperationalAcctgDocItem on  $projection.CompanyCode        = _OperationalAcctgDocItem.CompanyCode
                                                                              and $projection.FiscalYear         = _OperationalAcctgDocItem.FiscalYear
                                                                              and $projection.AccountingDocument = _OperationalAcctgDocItem.AccountingDocument
                                                                              and '001'                          = _OperationalAcctgDocItem.AccountingDocumentItem
  association [1]    to zi_einv_var_i             as _FormXuatKhau            on  _FormXuatKhau.VariantName = 'HD_XUATKHAU'
                                                                              and _FormXuatKhau.Zoption     = 'EQ'
                                                                              and _FormXuatKhau.Zsign       = 'I'
  association [1]    to zi_einv_var_i             as _FormNoiDia              on  _FormNoiDia.VariantName = 'HD_NOIDIA'
                                                                              and _FormNoiDia.Zoption     = 'EQ'
                                                                              and _FormNoiDia.Zsign       = 'I'
  association [1]    to zi_einv_var_i             as _STK                     on  _STK.VariantName = 'HD_STK'
                                                                              and _STK.Zoption     = 'EQ'
                                                                              and _STK.Zsign       = 'I'
  association [1]    to zi_einv_var_i             as _BillTang                on  _BillTang.VariantName = 'HD_BILTYPTG'
                                                                              and _BillTang.Zoption     = 'EQ'
                                                                              and _BillTang.Zsign       = 'I'
                                                                              and _BillTang.Zlow        = $projection.BillingDocumentType
  association [1]    to zi_einv_var_i             as _BillGiam                on  _BillGiam.VariantName = 'HD_BILTYPGG'
                                                                              and _BillGiam.Zoption     = 'EQ'
                                                                              and _BillGiam.Zsign       = 'I'
                                                                              and _BillGiam.Zlow        = $projection.BillingDocumentType
{

  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
      AccountingDocumentType,
      TypeDataSource,
      PostingDate,
      BillingDocument,
      BillingDocumentType,
      IsReversed,
      Customer,
      CustomerName,
      CustomerAddress,
      PaymentMethodsList,
      PaymentMethodName,
      
      cast(_JournalEntry.DocumentReferenceID as abap.char(16))                      as DocumentReferenceID,
      case when TransactionCurrency = 'USD' then _FormXuatKhau.Zlow
      when TransactionCurrency = 'VND' then _FormNoiDia.Zlow
      else '' end                                                                   as Serial,
//      LoaiDieuChinh,
            case when _BillGiam.Zlow is not null then '-1'
            when _BillTang.Zlow is not null then '1'
            else ''
            end                                                                    as LoaiDieuChinh,

      _STK.Zlow                                                                     as STK,
      cast(_OperationalAcctgDocItem.Reference3IDByBusinessPartner as abap.char(20)) as Reference3ID,
      YY1_Reference4_JEI                                                            as Reference4ID,
      
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      TotalAmount,
      TransactionCurrency,
      
      _JournalEntry,
      _JournalEntryItem

}
