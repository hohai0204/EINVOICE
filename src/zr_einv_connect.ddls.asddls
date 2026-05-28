@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_EINV_CONNECT
  as select from ztb_einv_connect
{
  key uuid                                            as Uuid,
      company_code                                    as CompanyCode,
      zdomain                                         as Zdomain,
      user_int                                        as UserInt,
      pass_int                                        as PassInt,
      cast(is_active as abap_boolean preserving type) as IsActive,

      @Semantics.user.createdBy: true
      created_by                                      as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at                                      as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by                           as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at                           as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at                                 as LastChangedAt

}
