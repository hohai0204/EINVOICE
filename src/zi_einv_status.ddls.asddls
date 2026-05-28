@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for E-Invoice Status Text'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity zi_einv_status
  as select from ZI_DOMAIN_F4( p_domain_name : 'ZDO_SAP_STS' )
{

      @ObjectModel.text.element: ['StatusText']
  key value_low as Status,

      @Semantics.language: true
  key language as LanguageCode,

      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Semantics.text: true
      text      as StatusText
}
