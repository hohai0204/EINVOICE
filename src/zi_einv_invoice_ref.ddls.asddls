@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity Invoice Reference'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zi_einv_invoice_ref
  as select from ztb_einv_hdr
{
  key ikey                                   as Ikey,
      concat(serial, concat('.',invoice_no)) as DocumentReferenceID,
      serial                                 as Serial,
      invoice_no                             as InvoiceNo,
      message                                as Message,
      sap_status                             as SapStatus,
      created_by                             as CreatedBy,
      created_at                             as CreatedAt,
      local_last_changed_by                  as LocalLastChangedBy,
      local_last_changed_at                  as LocalLastChangedAt,
      last_changed_at                        as LastChangedAt
}
