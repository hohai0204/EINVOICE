@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity FI Doc Base Object'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_EINV_FI_DOC_BASE
  as select from zi_einv_fi_doc as FiDoc
{

  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
      cast( 'FI' as abap.char( 10 ) ) as TypeDataSource,
      AccountingDocumentType,
      PostingDate,
      cast ('' as abap.char( 10 ) )   as BillingDocument,
      cast ('' as abap.char( 4 ) )    as BillingDocumentType,
      IsReversed,
      Customer,
      CustomerName,
      CustomerAddress,
      PaymentMethodsList,
      PaymentMethodName,
//      cast ('' as abap.char( 2 ) )    as LoaiDieuChinh,
      cast ('' as abap.char( 20 ) )   as YY1_Reference4_JEI,
      TransactionCurrency,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      TotalAmount
}

union all select from zi_einv_sd_doc as SdDoc

{

  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
      cast( 'SD' as abap.char( 10 ) ) as TypeDataSource,
      AccountingDocumentType,
      PostingDate,
      BillingDocument,
      BillingDocumentType,
      IsReversed,
      Customer,
      CustomerName,
      CustomerAddress,
      PaymentMethodsList,
      PaymentMethodName,
//      LoaiDieuChinh,
      YY1_Reference4_JEI,
      TransactionCurrency,
      TotalAmount

}

union all select from zi_einv_fi_doc_none as FiDocNone

{

  key CompanyCode,
  key substring(BillingDocumentDate, 1 ,4) as FiscalYear,
  key BillingDocument                      as AccountingDocument,
      cast( 'BILL' as abap.char( 10 ) )  as TypeDataSource,
      substring(BillingDocumentType, 1 ,2) as AccountingDocumentType,
      BillingDocumentDate                  as PostingDate,
      BillingDocument,
      BillingDocumentType,
      BillingDocumentIsCancelled           as IsReversed,
      Customer,
      CustomerName,
      CustomerAddress,
      PaymentMethodsList,
      PaymentMethodName,
//      cast ('' as abap.char( 2 ) )         as LoaiDieuChinh,
      cast ('' as abap.char( 20 ) )        as YY1_Reference4_JEI,
      TransactionCurrency,
      TotalAmount
      

}
