@Metadata.allowExtensions: true
@EndUserText.label: 'Connection'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_EINV_CONNECT
  provider contract transactional_query
  as projection on ZR_EINV_CONNECT
{
  key Uuid,
  Zdomain,
  CompanyCode,
  UserInt,
  PassInt,
  IsActive,
  CreatedBy,
  CreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  LastChangedAt
  
}
