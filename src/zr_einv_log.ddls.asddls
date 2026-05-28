@AccessControl.authorizationCheck: #CHECK
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_EINV_LOG
//  as select from ztb_einv_log
as select from  ztb_einv_log_v1
{
  key uuid                  as Uuid,
      ikey                  as Ikey,
      zdomain               as Zdomain,
      uri_path              as UriPath,
      request               as Request,
      response              as Response,
      http_code             as HttpCode,
      field_ext_1           as FieldExt1,
//      field_ext_2           as FieldExt2,
//      field_ext_3           as FieldExt3,
//      field_ext_4           as FieldExt4,
//      field_ext_5           as FieldExt5,

      @Semantics.largeObject: {
          fileName: 'RequestFilename',
          mimeType: 'RequestMimetype',
          contentDispositionPreference: #INLINE,
          acceptableMimeTypes: [ '*' ]
      }
      request_attachment    as RequestAttachment,
      request_filename      as RequestFilename,
      @Semantics.mimeType: true
      request_mimetype      as RequestMimetype,

      @Semantics.largeObject: {
          fileName: 'ResponseFilename',
          mimeType: 'ResponseMimetype',
          contentDispositionPreference: #INLINE,
          acceptableMimeTypes: [ '*' ]
      }
      response_attachment    as ResponseAttachment,
      response_filename      as ResponseFilename,
      @Semantics.mimeType: true
      response_mimetype      as ResponseMimetype,


      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt

}
