@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'CDS Testing'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_test_cds
  as select from I_GLAccountLineItem


{

  key SourceLedger,
  key CompanyCode,
  key FiscalYear,
  key Ledger,
  key AccountingDocument,
  key LedgerGLLineItem,
      PostingDate,
      DocumentDate,
      DocumentItemText,
      OffsettingAccount, //vendor, customer, GL account
      OffsettingAccountType,
      _OffsettingAccountText.OffsettingAccountName,
      GLAccount,
      GLAccountType,
      DebitCreditCode,
      TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      DebitAmountInTransCrcy,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      CreditAmountInTransCrcy,

      PostingKey,
      FiscalPeriod,
      FiscalYearPeriod,
      FiscalYearVariant,
      ProfitCenter,
      Segment,
      BalanceTransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      AmountInTransactionCurrency,
      AssignmentReference,
      AccountingDocumentType,
      AccountingDocumentItem,
      _GLAccountTxt[Language = $session.system_language].GLAccountName                            as GLAccountText,
      _AccountingDocumentTypeText[Language = $session.system_language].AccountingDocumentTypeName as AccDocTypeText,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when TransactionCurrency = 'VND' and DebitCreditCode = 'S' then DebitAmountInTransCrcy
        else cast( 0 as abap.curr( 23, 2 ))
      end                                                                                         as ThuVND,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when TransactionCurrency = 'VND' and DebitCreditCode = 'H' then CreditAmountInTransCrcy 
      else cast( 0 as abap.curr( 23, 2 ))
      end                                                                                         as ChiVND,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when TransactionCurrency <> 'VND' and DebitCreditCode = 'S' then DebitAmountInTransCrcy
        else cast( 0 as abap.curr( 23, 2 ))
      end                                                                                         as ThuNgoaiTe,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      case when TransactionCurrency <> 'VND' and DebitCreditCode = 'H' then CreditAmountInTransCrcy 
      else cast( 0 as abap.curr( 23, 2 ))
      end                                                                                         as ChiNgoaiTe

}
where
       SourceLedger =    '0L'
  and  Ledger       =    '0L'
  and GLAccount = '1540000001'
//  and(
//       GLAccount    like '111%'
//    or GLAccount    like '112%'
//  )
