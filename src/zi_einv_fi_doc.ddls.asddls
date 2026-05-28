@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity FI Doc'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity zi_einv_fi_doc
  as select from    I_JournalEntry                                as _JournalEntry

    inner join      zi_einv_var_f4( variant_name : 'HD_TYPE_FI' ) as _Variant         on _Variant.LowValue = _JournalEntry.AccountingDocumentType
  //  association [0..1] to I_JournalEntryItem as _Item             on  $projection.CompanyCode        = _Item.CompanyCode
  //                                                                and $projection.FiscalYear         = _Item.FiscalYear
  //                                                                and $projection.AccountingDocument = _Item.AccountingDocument
  //                                                                and (
  //                                                                   _Item.FinancialAccountType      = 'D'
  //                                                                   or _Item.FinancialAccountType   = 'K'
  //                                                                 )
  //                                                                and _Item.SourceLedger             = '2L'

    left outer join I_JournalEntryItem                            as _Item            on  '0L'                             = _Item.Ledger
                                                                                      and _JournalEntry.CompanyCode        = _Item.CompanyCode
                                                                                      and _JournalEntry.FiscalYear         = _Item.FiscalYear
                                                                                      and _JournalEntry.AccountingDocument = _Item.AccountingDocument
                                                                                      and '000001'                         = _Item.LedgerGLLineItem
    left outer join ZCDS_BP_PROFILE                               as _Profile         on _Item.Customer = _Profile.BusinessPartner
                                                                                      or _Item.Supplier = _Profile.BusinessPartner
    left outer join I_Customer                                    as _Customer        on _Profile.BusinessPartner = _Customer.Customer
    left outer join I_CustomerCompany                             as _CustomerCompany on _CustomerCompany.Customer = _Customer.Customer and _CustomerCompany.CompanyCode = _JournalEntry.CompanyCode
    left outer join I_PaymentMethod                               as _PaymentMethod   on  _PaymentMethod.Country       = 'VN'
                                                                                      and _PaymentMethod.PaymentMethod = _CustomerCompany.PaymentMethodsList

    left outer join zi_einv_var_i                                 as VarFiGiam        on  VarFiGiam.VariantName = 'HD_TYPE_FI_G'
                                                                                      and VarFiGiam.Zoption     = 'EQ'
                                                                                      and VarFiGiam.Zsign       = 'I'
                                                                                      and VarFiGiam.Zlow        = _JournalEntry.AccountingDocumentType
  //    association [0..1] to I_Address_2        as _I_Address_2      on  _I_BusPartAddress.AddressID = _I_Address_2.AddressID
  //I_BPEmailAddress
{
  key _JournalEntry.CompanyCode,
  key _JournalEntry.FiscalYear,
  key _JournalEntry.AccountingDocument,
      _JournalEntry.AccountingDocumentType,
      _JournalEntry.PostingDate,

      _JournalEntry.AccountingDocumentCategory,
      _JournalEntry.DocumentDate,
      _JournalEntry.OriginalReferenceDocument,
      _JournalEntry.JournalEntryLastChangeDateTime,
      _JournalEntry.ReverseDocument,
      _JournalEntry.ReferenceDocumentType,
      _JournalEntry.ReverseDocumentFiscalYear,
      _JournalEntry.Reference1InDocumentHeader,
      _JournalEntry.Reference2InDocumentHeader,
      _JournalEntry.Ledger,
      _JournalEntry.IsReversal,
      _JournalEntry.IsReversed,
      _JournalEntry.AbsoluteExchangeRate,

      _Item.TransactionCurrency,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      case when VarFiGiam.Zlow is not initial then -_Item.AmountInTransactionCurrency
           else _Item.AmountInTransactionCurrency
      end                                                                                    as TotalAmount,

      case when _Item.FinancialAccountType = 'D' then _Item.Customer else _Item.Supplier end as Customer,

      _Profile.name                                                                          as CustomerName,
      _Profile.ADDRESS                                                                       as CustomerAddress,
      _Profile.MST,
      _Profile.BankAccount,
      _Profile.BankName,
      _Profile.BankNumber,
      _Profile.EmailAddress,
      _Profile.Phone,
      _Profile.AddressTitle,
      _CustomerCompany.PaymentMethodsList,
      _PaymentMethod.PaymentMethodName,
      case when _Item.DocumentItemText is not initial then _Item.DocumentItemText
      else _JournalEntry.AccountingDocumentHeaderText end                                    as ItemText,
      _JournalEntry.AccountingDocumentHeaderText,

      case when VarFiGiam.Zlow is not initial then '-1'
           else '1'
      end                                                                                    as LoaiDieuChinh

//      _ItemAsset


}
where
          not(
            (
              _JournalEntry.IsReversed              = 'X'
              and _JournalEntry.DocumentReferenceID = ''
            )
            or    _JournalEntry.IsReversal          = 'X'
          )
// Không lấy lên chứng từ huỷ
// hoặc bị huỷ và không có số einvoice
