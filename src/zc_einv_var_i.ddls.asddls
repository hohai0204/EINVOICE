@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Variant Item'
@Metadata.allowExtensions: true
define view entity ZC_EINV_VAR_I
  as projection on zi_einv_var_i
{
  key VariantName,
  key Line,

      @Consumption.valueHelpDefinition: [ { entity: { name: 'zi_option_f4', element: 'value_low' },
                                            distinctValues: true,
                                             label  : 'Option - Value Help', useForValidation: true
                                            } ]
      Zoption,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'zi_sign_f4', element: 'value_low' },
                                            distinctValues: true,
                                             label  : 'Sign - Value Help', useForValidation: true
                                            } ]
      Zsign,
      Zlow,
      Zhigh,
      ValueDesc,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt,
      /* Associations */
      _Header : redirected to parent ZC_EINV_VAR
}
