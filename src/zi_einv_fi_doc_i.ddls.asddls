@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity FI Doc - Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_einv_fi_doc_i
  as select from    zi_einv_fi_doc     as FiDoc

    left outer join I_JournalEntryItem as _Item      on  '0L'                     = _Item.Ledger
                                                     and '0L'                     = _Item.SourceLedger
                                                     and FiDoc.CompanyCode        = _Item.CompanyCode
                                                     and FiDoc.FiscalYear         = _Item.FiscalYear
                                                     and FiDoc.AccountingDocument = _Item.AccountingDocument

    left outer join I_JournalEntryItem as _ItemAsset on  _ItemAsset.Ledger                = '0L'
                                                     and _ItemAsset.SourceLedger          = '0L'
                                                     and _ItemAsset.FinancialAccountType  = 'A'
                                                     and _ItemAsset.PostingKey            = '75'
                                                     and _ItemAsset.TaxCode               = ''
                                                     and _Item.CompanyCode                = substring(
      _ItemAsset.ReferenceDocumentContext, 1, 4
    )
                                                     and _Item.FiscalYear                 = substring(
      _ItemAsset.ReferenceDocumentContext, 5, 9
    )
                                                     and _ItemAsset.ReferenceDocument     = _Item.AccountingDocument
                                                     and _ItemAsset.ReferenceDocumentItem = _Item.LedgerGLLineItem

  association [0..1] to I_OperationalAcctgDocTaxItem as _TaxItem on  _TaxItem.AccountingDocument = FiDoc.AccountingDocument
                                                                 and _TaxItem.CompanyCode        = FiDoc.CompanyCode
                                                                 and _TaxItem.FiscalYear         = FiDoc.FiscalYear
                                                                 and _TaxItem.TaxCode            = _Item.TaxCode
{
  key FiDoc.CompanyCode,
  key FiDoc.FiscalYear,
  key FiDoc.AccountingDocument,
      FiDoc.AccountingDocumentType,
      FiDoc.PostingDate,
      FiDoc.AccountingDocumentCategory,
      FiDoc.DocumentDate,
      FiDoc.OriginalReferenceDocument,
      FiDoc.JournalEntryLastChangeDateTime,
      FiDoc.ReverseDocument,
      FiDoc.ReferenceDocumentType,
      FiDoc.ReverseDocumentFiscalYear,
      FiDoc.Reference1InDocumentHeader,
      FiDoc.Reference2InDocumentHeader,
      FiDoc.Ledger,
      FiDoc.IsReversal,
      FiDoc.IsReversed,
      FiDoc.TransactionCurrency,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      FiDoc.TotalAmount, //Amount sau thuế
      FiDoc.LoaiDieuChinh,
      FiDoc.Customer,
      FiDoc.Customer                                                                                             as Buyer,
      FiDoc.Customer                                                                                             as CompanyName,
      FiDoc.CustomerName,
      FiDoc.CustomerAddress,
      FiDoc.MST,
      FiDoc.BankAccount,
      FiDoc.BankName,
      FiDoc.BankNumber,
      FiDoc.EmailAddress,
      FiDoc.Phone,
      FiDoc.AddressTitle,
      FiDoc.PaymentMethodsList,
      FiDoc.PaymentMethodName,
      FiDoc.AbsoluteExchangeRate,
      //      case when FiDoc._ItemAsset.FinancialAccountType is not null then 'X'
      //      else '' end                                               as IsAssetDocument,

      FiDoc.AccountingDocumentHeaderText,

      // Item
      _Item.DocumentItemText                                                                                     as ItemText,
//      division(cast(_Item.AmountInTransactionCurrency as abap.dec(23,3)),cast($projection.Quantity as abap.dec(23,3)), 3) as UnitPrice,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      _Item.AmountInTransactionCurrency,

      @Semantics: { quantity : {unitOfMeasure: 'BaseUnit'} }
      case when $projection.IsAssetDocument = 'X' then _ItemAsset.Quantity else _Item.Quantity end               as Quantity,
      case when $projection.IsAssetDocument = 'X' then _ItemAsset.BaseUnit else _Item.BaseUnit end               as BaseUnit,

      // Item asset
      @Semantics: { quantity : {unitOfMeasure: 'BaseUnitAsset'} }
      _ItemAsset.Quantity                                                                                        as QuantityAsset,
      _ItemAsset.BaseUnit                                                                                        as BaseUnitAsset,
      _ItemAsset.LedgerGLLineItem                                                                                as LineItemAsset,

      // Tax
      _TaxItem.TaxCode,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      _TaxItem.TaxBaseAmountInTransCrcy,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      _TaxItem.TaxAmountInTransCrcy,

      // Financial Account
      _Item.LedgerGLLineItem,
      _Item.DebitCreditCode,
      _Item.FinancialAccountType,
      _Item.GLAccount,
      _Item.PostingKey,
//      cast('123' as zde_taxtype1 preserving type )                                                                                  as test,
      case when _ItemAsset.AccountingDocument is not initial then 'X'
           else '' end                                                                                           as IsAssetDocument

}
where

  (
       _Item.PostingKey =    '40'
    or _Item.PostingKey =    '50'
  )
    and  not(
       _Item.GLAccount    like '133%'
       or _Item.GLAccount like '333%'
     )
//  and  _Item.GLAccount  like '711%'

//  (
//         _Item.PostingKey                      =    '75'
//    and  _Item.TaxCode                         =    ''
//    and  FiDoc._ItemAsset.FinancialAccountType is not null
//  )
//  or(
//    (
//         _Item.PostingKey                      =    '40'
//      or _Item.PostingKey                      =    '50'
//    )
//    and  not(
//       _Item.GLAccount                         like '133%'
//       or _Item.GLAccount                      like '333%'
//     )
//    and  FiDoc._ItemAsset.FinancialAccountType is null
//  )
