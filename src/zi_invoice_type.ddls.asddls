@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for Invoice type text'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity zi_invoice_type
  as select from ZI_DOMAIN_F4( p_domain_name : 'ZDO_INV_TYPE' )
{

      @ObjectModel.text.element: ['Description']
  key value_low as Type,

      @Semantics.language: true
  key language  as LanguageCode,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Semantics.text: true
      text      as Description
}
