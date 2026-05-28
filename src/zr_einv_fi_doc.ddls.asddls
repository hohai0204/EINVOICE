@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View entity FI Doc using for EInv'
@Metadata.ignorePropagatedAnnotations: true
define view entity zr_einv_fi_doc
  as select from I_JournalEntry as _JournalEntry
  association [1..*] to I_JournalEntryItem as _JournalEntryItem on  $projection.CompanyCode        = _JournalEntryItem.CompanyCode
                                                                and $projection.FiscalYear         = _JournalEntryItem.FiscalYear
                                                                and $projection.AccountingDocument = _JournalEntryItem.AccountingDocument


{
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
      AccountingDocumentType,
      AccountingDocumentCategory,
      DocumentDate,
      PostingDate,
      DocumentReferenceID,
      ReverseDocument,
      ReverseDocumentFiscalYear,
      TransactionCurrency,

      ReferenceDocumentType,
      OriginalReferenceDocument,
      Reference1InDocumentHeader,
      Reference2InDocumentHeader,
      Ledger,
      LedgerGroup,
      IsReversal,
      IsReversed,

      JournalEntryLastChangeDateTime,

      // Association
      _JournalEntryItem
}
