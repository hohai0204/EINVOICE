@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity for E-Invoice Action'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zr_einv_copilot
  as select from ztb_einv_hdr
{
  key company_code          as CompanyCode,
  key fiscal_year           as FiscalYear,
  key accounting_document   as AccountingDocument,
      ikey                  as Ikey,
      serial                as Serial,
      invoice_no            as InvoiceNo,
      type_data_source      as TypeDataSource,
      message               as Message,
      sap_status            as SapStatus,
      easy_status           as EasyStatus,

      @Semantics.largeObject: { mimeType: 'MimeType', fileName: 'FileName', contentDispositionPreference: #INLINE }
      attachment            as Attachment,

      file_name             as FileName,

      @Semantics.mimeType: true
      mime_type             as MimeType,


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
