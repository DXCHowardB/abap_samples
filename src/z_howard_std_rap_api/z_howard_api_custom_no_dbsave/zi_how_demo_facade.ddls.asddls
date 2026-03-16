@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Facade'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_HOW_DEMO_FACADE
  as select from I_JournalEntry
{
  key CompanyCode, // Access control
  key FiscalYear,
  key AccountingDocument,

      //main attributes
      DocumentDate,
      PostingDate,

      // main item figures - currency relationship inherited
//      _MainItem._AcctDocItem.CompanyCodeCurrency         as Currency,
//      _MainItem._AcctDocItem.AmountInCompanyCodeCurrency as Amount,

      //Administrative data
      CreationTime                                       as CreatedAt,
      AccountingDocumentCreationDate                     as CreatedOn,
      AccountingDocCreatedByUser                         as CreatedBy,

      //Document reference used for employee field
      DocumentReferenceID                                as BonusRecipient
}
