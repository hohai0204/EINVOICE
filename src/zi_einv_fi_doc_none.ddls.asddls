@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity FI Doc None'
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_einv_fi_doc_none
  as select from    I_BillingDocument                               as _BillingDocument
    inner join      zi_einv_var_f4( variant_name : 'HD_TYPE_BILL' ) as _Variant         on _Variant.LowValue = _BillingDocument.BillingDocumentType
    left outer join I_BillingDocumentPartner                        as _Partner         on  _BillingDocument.BillingDocument = _Partner.BillingDocument
                                                                                        and 'RE'                             = _Partner.PartnerFunction
    left outer join ZCDS_BP_PROFILE                                 as _Profile         on _Partner.Customer = _Profile.BusinessPartner
                                                                                        or _Partner.Supplier = _Profile.BusinessPartner
    left outer join I_Customer                                      as _Customer        on _Profile.BusinessPartner = _Customer.Customer
    left outer join I_CustomerCompany                               as _CustomerCompany on _CustomerCompany.Customer = _Customer.Customer and _CustomerCompany.CompanyCode = _BillingDocument.CompanyCode
    left outer join I_PaymentMethod                                 as _PaymentMethod   on  _PaymentMethod.Country       = 'VN'
                                                                                        and _PaymentMethod.PaymentMethod = _CustomerCompany.PaymentMethodsList
  //I_BPEmailAddress

{
  key _BillingDocument.BillingDocument,
      _BillingDocument.SalesOrganization,
      _BillingDocument.DistributionChannel,
      _BillingDocument.Division,
      _BillingDocument.BillingDocumentType,
      //billing
      _BillingDocument.BillingDocumentDate,
      _BillingDocument.BillingDocumentIsCancelled,
      _BillingDocument.CompanyCode,

      case when _Partner.Customer is not initial then _Partner.Customer
      else _Partner.Supplier end            as Customer,

      _BillingDocument.TransactionCurrency,

      _BillingDocument.YY1_Buyer_BDH        as Buyer,
      _BillingDocument.YY1_CompanysName_BDH as CompanyName,

      case when $projection.CompanyName is not initial and _Profile.AddressTitle = '0003' then $projection.CompanyName
      when $projection.Buyer is not initial and _Profile.AddressTitle = '0001' then $projection.Buyer
      when $projection.Buyer is not initial and _Profile.AddressTitle = '0002' then $projection.Buyer
      else _Profile.name end                as CustomerName,
      _Profile.ADDRESS                      as CustomerAddress,
      _Profile.MST,
      _Profile.BankAccount,
      _Profile.BankName,
      _Profile.BankNumber,
      _Profile.EmailAddress,
      _Profile.Phone,
      _Profile.AddressTitle,
      _CustomerCompany.PaymentMethodsList,
      _PaymentMethod.PaymentMethodName,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      _BillingDocument.TotalNetAmount + _BillingDocument.TotalTaxAmount as TotalAmount


}
where
  _BillingDocument.BillingDocumentIsCancelled <> 'X'
