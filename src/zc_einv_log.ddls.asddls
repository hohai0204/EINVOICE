@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
@ObjectModel.semanticKey: ['Ikey']
define root view entity ZC_EINV_LOG
  provider contract transactional_query
  as projection on ZR_EINV_LOG
{
  key Uuid,
      Ikey,
      Zdomain,
      UriPath,
      Request,
      Response,
      HttpCode,
      FieldExt1,
//      FieldExt2,
//      FieldExt3,
//      FieldExt4,
//      FieldExt5,
      RequestAttachment,
      RequestFilename,
      RequestMimetype,
      ResponseAttachment,
      ResponseFilename,
      ResponseMimetype,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt

}
