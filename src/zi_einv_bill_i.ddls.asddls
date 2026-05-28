@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity FI Doc type Bill - Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_einv_bill_i
  as select from    zi_einv_fi_doc_none            as Doc

    join            I_BillingDocument              as Bill          on Doc.BillingDocument = Bill.BillingDocument
    left outer join I_BillingDocumentItem          as BillItem      on BillItem.BillingDocument = Bill.BillingDocument

    join            zi_einv_var_i                  as VarItemHidden on  VarItemHidden.VariantName =  'HD_ITEMHIDE'
                                                                    and VarItemHidden.Zlow        <> BillItem.SalesDocumentItemCategory
                                                                    and VarItemHidden.Zoption     =  'EQ'
                                                                    and VarItemHidden.Zsign       =  'I'
    left outer join I_BillingDocumentItemPrcgElmnt as ItemCondition on  BillItem.BillingDocument     = ItemCondition.BillingDocument
                                                                    and BillItem.BillingDocumentItem = ItemCondition.BillingDocumentItem
                                                                    and 'ZPR1'                       = ItemCondition.ConditionType
//    left outer join zi_einv_var_i                  as VarItemBT     on  VarItemBT.VariantName = 'HD_ITEMBT'
//                                                                    and VarItemBT.Zlow        = BillItem.SalesDocumentItemCategory
//                                                                    and VarItemBT.Zoption     = 'EQ'
//                                                                    and VarItemBT.Zsign       = 'I'
    left outer join I_CustomerMaterial_2           as CustomerMaterial on  CustomerMaterial.SalesOrganization   = Bill.SalesOrganization
                                                                       and CustomerMaterial.DistributionChannel = '00'
                                                                       and CustomerMaterial.Customer            = Doc.Customer
                                                                       and CustomerMaterial.Product             = BillItem.Product
  association [0..1] to ZCDS_BP_PROFILE as _Profile on $projection.ShipToParty = _Profile.BusinessPartner
  association [0..1] to I_UnitOfMeasureText as _UnitOfMeasureText on  _UnitOfMeasureText.UnitOfMeasureCommercialName = $projection.ConditionQuantityUnit
                                                                  and _UnitOfMeasureText.Language                    = $session.system_language
  
{
  key Doc.BillingDocument,
      Doc.BillingDocumentType,
      Doc.BillingDocumentDate,
      Doc.BillingDocumentIsCancelled,
      Doc.CompanyCode,
      Doc.Customer,
      Doc.Buyer,
      Doc.CompanyName,
      //      Doc.CustomerName,
      //      Doc.CustomerAddress,
      //      Doc.MST,
      //      Doc.BankAccount,
      //      Doc.BankName,
      //      Doc.BankNumber,
      //      Doc.EmailAddress,
      //      Doc.Phone,
      //      Doc.AddressTitle,
      _Profile.name                             as CustomerName,
      _Profile.ADDRESS                          as CustomerAddress,
      _Profile.MST,
      _Profile.BankAccount,
      _Profile.BankName,
      _Profile.BankNumber,
      _Profile.EmailAddress,
      _Profile.Phone,
      _Profile.AddressTitle,
      Doc.PaymentMethodsList,
      Doc.PaymentMethodName,
      Bill.TransactionCurrency,
      cast('VND' as abap.cuky)                  as TransactionCurrencyVND,
      Bill.AccountingExchangeRate,
      Bill.CustomerTaxClassification1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Bill.TotalTaxAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Bill.TotalNetAmount,

      //Item
      BillItem.ShipToParty,
      _Profile.ADDRESS                          as ShipToAddress,
      BillItem.SalesDocumentItemCategory,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      BillItem.BillingQuantity,
      BillItem.BillingQuantityUnit,
      BillItem.BaseUnit,
      BillItem.BillingDocumentItem,
      BillItem.Product,
      CustomerMaterial.YY1_CustomerMaterial_CMR as CustomerMaterial,
      CustomerMaterial.MaterialDescriptionByCustomer,
      BillItem.BillingDocumentItemText,
      ItemCondition.ConditionCurrency,
      ItemCondition.ConditionBaseValue,
      ItemCondition.ConditionQuantityUnit,
      ItemCondition.ConditionQuantity,
      ItemCondition.ConditionRateValue,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      BillItem.TaxAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      (BillItem.TaxAmount + BillItem.NetAmount) as GrossAmount,
      BillItem.TaxCode,


      ItemCondition.ConditionBaseValue          as ProductQuantity,
      _UnitOfMeasureText.UnitOfMeasureName                                                              as ProductUnit,

      // Variant cho tính chất hàng hoá
      //1. Hàng hoá, dịch vụ, 2. KM, 3. CKTM, 4. Ghi chú diễn giải
      // 31.07.25/ Cập nhật mặc định truyền 1 thay vì 2
      1                                         as Feature,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      BillItem.NetAmount                        as NetAmount,
      ItemCondition.ConditionRateValue          as UnitPrice,

      '1'                                       as LoaiDieuChinh
}
