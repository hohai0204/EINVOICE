@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Root View Entity for ZTB_EINV_VAR'
define root view entity ZR_EINV_VAR
  as select from ztb_einv_var
  composition [0..*] of zi_einv_var_i as _Item
{
  key variant_name          as VariantName,
      variant_description   as VariantDescription,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      _Item // Make association public
}
