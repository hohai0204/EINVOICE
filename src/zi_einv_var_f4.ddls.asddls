@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help variant using E-Invoice'
define view entity zi_einv_var_f4
  with parameters
    variant_name : zvar_name

  as select from    ztb_einv_var   as Variant
    left outer join ztb_einv_var_i as Item on Variant.variant_name = Item.variant_name
{

  key Variant.variant_name        as VariantName,
  key Item.zoption                as ZOption,
  key Item.zsign                  as ZSign,
  key Item.zlow                   as LowValue,
      Item.zhigh,
      Item.value_desc             as ValueDesc,
      Variant.variant_description as VariantDescription
}


where
  $parameters.variant_name = Variant.variant_name
