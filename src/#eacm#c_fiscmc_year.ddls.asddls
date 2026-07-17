@EndUserText.label: 'Indennita meritocratica provv ult 5 anni'
@Metadata.allowExtensions: true
@ObjectModel.query.implementedBy: 'ABAP:/EACM/CL_FISCM_YEAR_QRY'
define custom entity /EACM/C_FISCMC_YEAR
{
  @EndUserText.label: 'Societa'
  key CompanyCode         : bukrs;

  @EndUserText.label: 'Data calcolo'
  key CalculationDate     : abap.dats;

  @EndUserText.label: 'Raggruppa per fornitore'
  key GroupBySupplier     : /eacm/fiscmc_groupby;

  @EndUserText.label: 'Fornitore'
  key Supplier            : lifnr;

  @EndUserText.label: 'Agente'
  key AgentCode           : /eacm/zcdaz;

  @UI.lineItem: [{ position: 10 }]
  @EndUserText.label: 'Anno'
  key FiscalYear          : gjahr;

  @UI.lineItem: [{ position: 20 }]
  @Semantics.amount.currencyCode: 'Currency'
  @EndUserText.label: 'Imponibile'
  TaxableAmount           : /eacm/zimlr;

  @UI.lineItem: [{ position: 30 }]
  @EndUserText.label: 'N. mesi'
  MonthsCount             : abap.int2;

  @UI.lineItem: [{ position: 40 }]
  @Semantics.currencyCode: true
  @EndUserText.label: 'Divisa'
  Currency                : waers;

  _Result                 : association [1..1] to /EACM/C_FISCMC_RESULT
                              on  $projection.CompanyCode     = _Result.CompanyCode
                              and $projection.CalculationDate = _Result.CalculationDate
                              and $projection.GroupBySupplier = _Result.GroupBySupplier
                              and $projection.Supplier        = _Result.Supplier
                              and $projection.AgentCode       = _Result.AgentCode;
}
