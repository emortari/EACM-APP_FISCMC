@EndUserText.label: 'Indennita meritocratica - risultati'
@Metadata.allowExtensions: true
@ObjectModel.query.implementedBy: 'ABAP:/EACM/CL_FISCM_RESULT_QRY'
@Search.searchable: true
@UI.headerInfo: {
  typeName: 'Calcolo indennita',
  typeNamePlural: 'Calcoli indennita',
  title: { type: #STANDARD, value: 'SupplierName' },
  description: { value: 'Supplier' }
}
define root custom entity /EACM/C_FISCMC_RESULT
{
  @EndUserText.label: 'Societa'
  @Consumption.filter.mandatory: true
  key CompanyCode             : bukrs;

  @EndUserText.label: 'Data calcolo'
  @Consumption.filter.mandatory: true
  key CalculationDate         : abap.dats;

  @EndUserText.label: 'Raggruppa per fornitore'
  key GroupBySupplier         : /eacm/fiscmc_groupby;

  @EndUserText.label: 'Fornitore'
  @Search.defaultSearchElement: true
  key Supplier                : lifnr;

  @EndUserText.label: 'Agente'
  @Search.defaultSearchElement: true
  key AgentCode               : /eacm/zcdaz;

  @EndUserText.label: 'Nome fornitore'
  SupplierName                : abap.char(35);

  @EndUserText.label: 'Inizio rapporto'
  StartDate                   : abap.dats;

  @EndUserText.label: 'Fine rapporto'
  EndDate                     : abap.dats;

  @EndUserText.label: 'Durata anni'
  DurationYears               : abap.int2;

  @EndUserText.label: 'Indice intervallo'
  IntervalIndex               : abap.int2;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Imponibile iniziale'
  InitialTaxableAmount        : /eacm/zimlr;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Imponibile finale'
  FinalTaxableAmount          : /eacm/zimlr;

  @EndUserText.label: 'Tasso incremento'
  IncreaseRate                : abap.dec(9,2);

  @EndUserText.label: 'Aliquota applicata'
  AppliedRate                 : abap.dec(9,2);

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Media ultimi 5 anni'
  AverageAmountLast5Years     : /eacm/zimlr;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'FIRR'
  FirrAmount                  : /eacm/zimlr;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'FISC'
  FiscAmount                  : /eacm/zimlr;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Indennita lorda'
  GrossIndemnityAmount        : /eacm/zimlr;

  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Indennita dovuta'
  DueIndemnityAmount          : /eacm/ziprv;

  @Semantics.currencyCode: true
  @EndUserText.label: 'Divisa'
  Currency                    : waers;

  _Commissions                : association [0..*] to /EACM/C_FISCMC_YEAR
                                  on  $projection.CompanyCode     = _Commissions.CompanyCode
                                  and $projection.CalculationDate = _Commissions.CalculationDate
                                  and $projection.GroupBySupplier = _Commissions.GroupBySupplier
                                  and $projection.Supplier        = _Commissions.Supplier
                                  and $projection.AgentCode       = _Commissions.AgentCode;
}
