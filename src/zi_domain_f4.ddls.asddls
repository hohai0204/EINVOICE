@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help from Domain'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZI_DOMAIN_F4
  with parameters
    p_domain_name : sxco_ad_object_name --abap.char(30)
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T(p_domain_name: $parameters.p_domain_name)
{
  key domain_name,
  key value_position,
  key language,
      value_low,
      text
}
