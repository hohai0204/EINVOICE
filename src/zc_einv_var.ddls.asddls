@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Variant'
@Metadata.allowExtensions: true
define root view entity ZC_EINV_VAR
  provider contract transactional_query
  as projection on ZR_EINV_VAR
{
  key VariantName,
      VariantDescription,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _Item : redirected to composition child ZC_EINV_VAR_I
}
