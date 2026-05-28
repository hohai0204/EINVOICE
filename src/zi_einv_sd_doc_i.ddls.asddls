@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'View entity FI Doc type SD - Item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_EINV_SD_DOC_I
  as select from    zi_einv_sd_doc                 as SdDoc
    join            I_BillingDocument              as Bill             on SdDoc.BillingDocument = Bill.BillingDocument
    left outer join I_BillingDocumentItem          as BillItem         on BillItem.BillingDocument = Bill.BillingDocument

    join            zi_einv_var_i                  as VarItemHidden    on  VarItemHidden.VariantName =  'HD_ITEMHIDE'
                                                                       and VarItemHidden.Zlow        <> BillItem.SalesDocumentItemCategory
                                                                       and VarItemHidden.Zoption     =  'EQ'
                                                                       and VarItemHidden.Zsign       =  'I'
    left outer join I_BillingDocumentItemPrcgElmnt as ItemCondition    on  BillItem.BillingDocument     = ItemCondition.BillingDocument
                                                                       and BillItem.BillingDocumentItem = ItemCondition.BillingDocumentItem
                                                                       and 'ZPR1'                       = ItemCondition.ConditionType
    left outer join zi_einv_var_i                  as VarItemTH        on  VarItemTH.VariantName = 'HD_ITEMTH'
                                                                       and VarItemTH.Zlow        = BillItem.SalesDocumentItemCategory
                                                                       and VarItemTH.Zoption     = 'EQ'
                                                                       and VarItemTH.Zsign       = 'I'

    left outer join zi_einv_var_i                  as VarItemBT        on  VarItemBT.VariantName = 'HD_ITEMBT'
                                                                       and VarItemBT.Zlow        = BillItem.SalesDocumentItemCategory
                                                                       and VarItemBT.Zoption     = 'EQ'
                                                                       and VarItemBT.Zsign       = 'I'

    left outer join zi_einv_var_i                  as VarItemGG        on  VarItemGG.VariantName = 'HD_ITEMGG'
                                                                       and VarItemGG.Zlow        = BillItem.SalesDocumentItemCategory
                                                                       and VarItemGG.Zoption     = 'EQ'
                                                                       and VarItemGG.Zsign       = 'I'
    left outer join zi_einv_var_i                  as VarBillTang      on  VarBillTang.VariantName = 'HD_BILTYPTG'
                                                                       and VarBillTang.Zoption     = 'EQ'
                                                                       and VarBillTang.Zsign       = 'I'
                                                                       and VarBillTang.Zlow        = Bill.BillingDocumentType
    left outer join zi_einv_var_i                  as VarBillGiam      on  VarBillGiam.VariantName = 'HD_BILTYPGG'
                                                                       and VarBillGiam.Zoption     = 'EQ'
                                                                       and VarBillGiam.Zsign       = 'I'
                                                                       and VarBillGiam.Zlow        = Bill.BillingDocumentType
    left outer join I_ProductText                  as ProductText      on  BillItem.Product     = ProductText.Product
                                                                       and ProductText.Language = $session.system_language
    left outer join I_CustomerMaterial_2           as CustomerMaterial on  CustomerMaterial.SalesOrganization   = Bill.SalesOrganization
                                                                       and CustomerMaterial.DistributionChannel = '00'
                                                                       and CustomerMaterial.Customer            = SdDoc.Customer
                                                                       and CustomerMaterial.Product             = BillItem.Product


  association [0..1] to ZCDS_BP_PROFILE     as _Profile           on  $projection.ShipToParty = _Profile.BusinessPartner
  association [0..1] to I_UnitOfMeasureText as _UnitOfMeasureText on  _UnitOfMeasureText.UnitOfMeasureCommercialName = $projection.ConditionQuantityUnit
                                                                  and _UnitOfMeasureText.Language                    = $session.system_language



  //  association [1..*] to I_BillingDocumentItem          as _BillItem      on  $projection.BillingDocument = _BillItem.BillingDocument
  //  association [1..*] to I_BillingDocumentItem          as _BillItem1      on  $projection.BillingDocument = _BillItem1.BillingDocument
  //  and  $projection.BillingDocumentItem = _BillItem1.BillingDocumentItem
  //  and 'ZPR1' = _BillItem1.

{
  key SdDoc.CompanyCode,
  key SdDoc.FiscalYear,
  key SdDoc.AccountingDocument,
      SdDoc.AccountingDocumentType,
      SdDoc.DocumentDate,
      SdDoc.PostingDate,
      SdDoc.OriginalReferenceDocument,
      SdDoc.IsReversal,
      SdDoc.IsReversed,
      SdDoc.BillingDocument,
      SdDoc.BillingDocumentType,

      SdDoc.Customer,
      SdDoc.Buyer,
      SdDoc.CompanyName,
      //      SdDoc.CustomerName,
      //      SdDoc.CustomerAddress,
      //      SdDoc.MST,
      //      SdDoc.BankAccount,
      //      SdDoc.BankName,
      //      SdDoc.BankNumber,
      //      SdDoc.EmailAddress,
      //      SdDoc.Phone,
      //      SdDoc.AddressTitle,
      _Profile.name                                                                                     as CustomerName,
      _Profile.ADDRESS                                                                                  as CustomerAddress,
      _Profile.MST,
      _Profile.BankAccount,
      _Profile.BankName,
      _Profile.BankNumber,
      _Profile.EmailAddress,
      _Profile.Phone,
      _Profile.AddressTitle,
      SdDoc.PaymentMethodsList,
      SdDoc.PaymentMethodName,
      Bill.SalesOrganization,
      Bill.SalesDistrict,
      Bill.DistributionChannel,

      Bill.TransactionCurrency,
      cast('VND' as abap.cuky)                                                                          as TransactionCurrencyVND,
      Bill.AccountingExchangeRate * 1000                                                                as AccountingExchangeRate,

      Bill.CustomerTaxClassification1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Bill.TotalTaxAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Bill.TotalNetAmount,
      Bill.YY1_Buyer_BDH,
      Bill.YY1_CompanysName_BDH,

      //Item
      BillItem.ShipToParty,
      _Profile.ADDRESS                                                                                  as ShipToAddress,
      BillItem.SalesDocumentItemCategory,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      BillItem.BillingQuantity,
      BillItem.BillingQuantityUnit,
      BillItem.BaseUnit,
      BillItem.BillingDocumentItem,
      BillItem.Product,
      ProductText.ProductName,
      CustomerMaterial.YY1_CustomerMaterial_CMR                                                         as CustomerMaterial,
      CustomerMaterial.MaterialDescriptionByCustomer,
      BillItem.BillingDocumentItemText,

      //      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_EINV_VIRTUAL_ELEMENT'
      //      cast('' as abap.char(255) ) as ProductBasicDataText,
      ItemCondition.ConditionCurrency,
      ItemCondition.ConditionBaseValue,
      ItemCondition.ConditionQuantityUnit,
      ItemCondition.ConditionQuantity,
      ItemCondition.ConditionRateValue,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      BillItem.TaxAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      (BillItem.TaxAmount + BillItem.NetAmount)                                                         as GrossAmount,
      BillItem.TaxCode,

      // Trường hợp trả hàng hiển thị âm (-)
      case when VarItemTH.Zlow is not initial then -ItemCondition.ConditionBaseValue
      else ItemCondition.ConditionBaseValue end                                                         as ProductQuantity,
      _UnitOfMeasureText.UnitOfMeasureName                                                              as ProductUnit,

      // Variant cho tính chất hàng hoá
      //1. Hàng hoá, dịch vụ, 2. KM, 3. CKTM, 4. Ghi chú diễn giải
      // 31.07.25/ Cập nhật ItemBT --> Truyền 1 thay vì 2
      case when VarItemBT.Zlow is not initial then 1
      else 1 end                                                                                        as Feature,

      @Semantics.amount.currencyCode: 'ConditionCurrency'

      case when VarItemBT.Zlow is not initial then (BillItem.NetAmount * 0) else BillItem.NetAmount end as NetAmount,
      case when VarItemBT.Zlow is not initial then 0
      //           when VarBillGiam.Zlow is not initial then -ItemCondition.ConditionRateValue
      //           when VarItemGG.Zlow is not initial then -ItemCondition.ConditionRateValue

      //Trả hàng đơn giá (+), nhưng trả ra (-) vì có nhân thêm LoaiDieuChinh
           when VarItemTH.Zlow is not initial then -ItemCondition.ConditionRateValue
           else ItemCondition.ConditionRateValue
       end                                                                                              as UnitPrice,

      case when VarBillGiam.Zlow is not null then '-1'
      else '1'
      end                                                                                               as LoaiDieuChinh,

      //      @Semantics.amount.currencyCode: 'TransactionCurrencyVND'
      //      currency_conversion(
      //      CLIENT => $session.client,
      //      amount => $projection.GrossAmount,
      //      source_currency => $projection.transactioncurrency,
      //      target_currency => $projection.TransactionCurrencyVND,
      //      exchange_rate_date => Bill.BillingDocumentDate,
      //      error_handling => 'SET_TO_NULL' )                                                                 as AmountTargetCurrency,
      _Profile
}
