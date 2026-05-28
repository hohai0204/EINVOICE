@AbapCatalog.viewEnhancementCategory: [ #PROJECTION_LIST ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@EndUserText.label: 'View entity FI Doc type SD'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.usageType: { serviceQuality: #X, sizeCategory: #S, dataClass: #MIXED }

define view entity zi_einv_sd_doc
  as select from    I_JournalEntry                 as _JournalEntry

    inner join      zi_einv_var_f4(
                      variant_name : 'HD_TYPE_SD') as _Variant         on _Variant.LowValue = _JournalEntry.AccountingDocumentType

    left outer join I_BillingDocument              as _BillingDocument on _JournalEntry.OriginalReferenceDocument = _BillingDocument.BillingDocument
      left outer join zi_einv_var_f4( variant_name : 'HD_BILTYPGG' ) as _VariantBillGiam on _VariantBillGiam.LowValue = _BillingDocument.BillingDocumentType
  //    left outer join zi_einv_var_f4( variant_name : 'HD_BILTYPTG' ) as _VariantBillTang on _VariantBillTang.LowValue = _JournalEntry.AccountingDocumentType

  //  association [0..1] to I_JournalEntryItem as _Item            on  $projection.CompanyCode        = _Item.CompanyCode
  //                                                               and $projection.FiscalYear         = _Item.FiscalYear
  //                                                               and $projection.AccountingDocument = _Item.AccountingDocument
  //                                                               and (
  //                                                                  _Item.FinancialAccountType      = 'D'
  //                                                                  or _Item.FinancialAccountType   = 'K'
  //                                                                )
  //                                                               and _Item.SourceLedger             = '2L'

    left outer join I_JournalEntryItem             as _Item            on  '2L'                             = _Item.SourceLedger
                                                                       and _JournalEntry.CompanyCode        = _Item.CompanyCode
                                                                       and _JournalEntry.FiscalYear         = _Item.FiscalYear
                                                                       and _JournalEntry.AccountingDocument = _Item.AccountingDocument
                                                                       and '000001'                         = _Item.LedgerGLLineItem
    left outer join ZCDS_BP_PROFILE                as _Profile         on _Item.Customer = _Profile.BusinessPartner
                                                                       or _Item.Supplier = _Profile.BusinessPartner

    left outer join I_Customer                     as _Customer        on _Profile.BusinessPartner = _Customer.Customer
    left outer join I_CustomerCompany              as _CustomerCompany on _CustomerCompany.Customer = _Customer.Customer and _CustomerCompany.CompanyCode = _JournalEntry.CompanyCode
    left outer join I_PaymentMethod                as _PaymentMethod   on  _PaymentMethod.Country       = 'VN'
                                                                       and _PaymentMethod.PaymentMethod = _CustomerCompany.PaymentMethodsList
    
{
  key _JournalEntry.CompanyCode,
  key _JournalEntry.FiscalYear,
  key _JournalEntry.AccountingDocument,

      _JournalEntry.AccountingDocumentType,
      _JournalEntry.DocumentDate,
      _JournalEntry.PostingDate,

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
      _JournalEntry.TransactionCurrency,

      _BillingDocument.BillingDocument,
      _BillingDocument.BillingDocumentType,
      case when _Item.FinancialAccountType = 'D' then _Item.Customer
       when _Item.FinancialAccountType = 'K' then _Item.Supplier else '' end         as Customer,
      _BillingDocument.YY1_Buyer_BDH                                                 as Buyer,
      _BillingDocument.YY1_CompanysName_BDH                                          as CompanyName,
      
      case when $projection.CompanyName is not initial and _Profile.AddressTitle = '0003' then $projection.CompanyName
      when $projection.Buyer is not initial and _Profile.AddressTitle = '0001' then $projection.Buyer
      when $projection.Buyer is not initial and _Profile.AddressTitle = '0002' then $projection.Buyer
      else _Profile.name end                                                         as CustomerName,
      _Profile.ADDRESS as CustomerAddress,
      _Profile.MST,
      _Profile.BankAccount,
      _Profile.BankName,
      _Profile.BankNumber,
      _Profile.EmailAddress,
      _Profile.Phone,
      _Profile.AddressTitle,
      _CustomerCompany.PaymentMethodsList,
      _PaymentMethod.PaymentMethodName,
      _Item.YY1_Reference4_JEI,

      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      case when _VariantBillGiam.LowValue is not initial then
      ( _BillingDocument.TotalNetAmount + _BillingDocument.TotalTaxAmount ) * -1
      else ( _BillingDocument.TotalNetAmount + _BillingDocument.TotalTaxAmount ) end as TotalAmount

}

where
          not(
            (
              _JournalEntry.IsReversed              = 'X'
              and _JournalEntry.DocumentReferenceID = _JournalEntry.OriginalReferenceDocument
            )
            or    _JournalEntry.IsReversal          = 'X'
          )
