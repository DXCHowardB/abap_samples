@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Facade API'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_HOW_DEMO_BAPI_FACADE
  as select from I_JournalEntry
{
  key CompanyCode, // Access control
  key FiscalYear,
  key AccountingDocument,

      //main attributes
      DocumentDate,
      PostingDate,
      AccountingDocumentType,

      //Administrative data
      CreationTime                   as CreatedAt,
      AccountingDocumentCreationDate as CreatedOn,
      AccountingDocCreatedByUser     as CreatedBy,

      //Document reference used for employee field
      DocumentReferenceID            as BonusRecipient
}
