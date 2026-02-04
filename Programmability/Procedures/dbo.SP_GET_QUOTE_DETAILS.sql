SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_QUOTE_DETAILS]                
(@DocID int)                
AS                
--/***************************************************************************                  
--Created by        :     Bhavesh Dabhi                  
--Created date      :     2024/03/15                  
--Last modified by  :     Hashir
--Last modified     :     2025/07/01                
--Comments   :            Fixed Vat Type    
--***************************************************************************/          
--DECLARE @DocID int = 83388    
DECLARE @DisplayAccountNumber varchar(50)= (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')    
   
DECLARE @DefaultTaxTypeID INT,
            @DefaultTax DECIMAL(18,2);

SELECT TOP 1
    @DefaultTaxTypeID = TaxTypeID,
    @DefaultTax       = TaxPercentage
FROM AccTaxType
WHERE IsDefault = 1
ORDER BY TaxTypeID;;

select 
Distinct
d.DocID,                
d.DateCompleted,                
d.EndDate,                
d.EntityID,                
d.DocStatus,                
d.ROE,                
ISNULL(qi.TaxTypeID, d.TaxTypeID) AS TaxTypeID,                
ISNULL(qi.Tax, d.Tax) AS Tax,                
d.ClientPO,                
d.DivisionID,  
dv.Value Division,
d.Currency,                
d.Descr,      
accstat.Value as AccountStatus,    
ISNULL(accstat.Colour,'#000000') as AccountStatusColor,    
payterm.Value as PaymentTermsName,    
ISNULL(payterm.Colour,'#000000') as PaymentTermsColor,    
d.SalesRepID,    
d.ValueAddRepID,    
d.TeleSalesRepID,    
d.SolutionRepID,    
d.AttentionOf,                  
d.DateCreated,                
d.CreatedBy,        
d.DateCreated as DocDate,    
d.Memo,                
d.TermCondition,    
d.Address,    
d.City,    
d.Region as State,    
d.Code as Zip,    
d.QuoteType,    
d.PipelineLeadFromId as LinkedLeadID,    
d.MasterAssetID,    
salrep.FirstName + ' ' + salrep.Surname as SalesRepName,    
entcont.FirstName + ' ' + entcont.Surname +  
iif(d.QuoteType =1 and d.B2BDealerClientID is null,iif(entcont.BirthDate is not null and isnull(entcont.Cell,'')!='',' ( '+CONVERT (varchar(10), entcont.BirthDate, 103) +' - '+entcont.Cell+' )',  
iif(entcont.BirthDate is not null,' ( '+CONVERT (varchar(10), entcont.BirthDate, 103) +' )',  
iif(isnull(entcont.Cell,'')!='',' ( '+entcont.Cell+' )',''))),'') as ContactDetails,  
cl.Company + ISNULL((CASE WHEN @DisplayAccountNumber = 'TRUE' THEN ' - ' + cl.accountnum ELSE '' END),'') as CompanyName,                
ISNULL(ass.SerialNo,'') + ' - ' + assstk.StockDescription as AssetName,                
d.RevisedToDoc as RevisedOfDocID,    
qs.StationaryID,    
qs.Description,    
d.ScopeOfWork,                
d.B2BDealerClientID,                
d.B2BDealerContactID,            
bdc.Company as B2BDealerClient,    
bdcont.FirstName + ' ' + bdcont.Surname as B2BDealerContact,    
pp.ProjectID as JobID,    
pp.ProjectName as JobName,    
st.LookupID as StatusID,    
d.accCostOther1,    
d.accCostOther2,    
d.accCostOther3,    
d.accCostOther4,    
d.accCostOther5,    
d.accCostOther6,    
d.ProjectID,    
d.QuoteForID,    
d.QuoteSourceID,    
d.OrderTypeID,    
d.OrderTypeID2,    
d.DeliveryDate as DelDate,    
d.IsQlinkEdit,              
ISNULL(qi.LineID,0) as LineID,                  
qi.StockID,                
qi.StockDescription,                
qi.StockCode,                
qi.Qty,                
qi.PriceCategoryID,      
qi.ReportCategoryID,    
ISNULL(qi.CostPriceEx,0) as CostPriceEx      ,      
ISNULL(qi.PriceEx,0) as PriceEx,            
ISNULL(qi.DiscPerc,0) as DiscPerc,                  
ISNULL(qi.TaxTypeID,ISNULL(tt.TaxTypeID,ISNULL(@DefaultTaxTypeID,null))) as TaxTypeID,                
ISNULL(qi.Tax,ISNULL(tt.TaxPercentage,ISNULL(@DefaultTax,0))) as Tax,                
qi.MarkupPerc,                
qi.WastePerc,                
qi.Comments,                
qi.ContainerID,            
ISNULL(qi.SplitQty,'0')as X,          
ISNULL(qi.SplitLength,'0') as Y,                
ISNULL(qi.Currency_ROE,0) as Currency_ROE,                
qi.Currency_Type,                
ISNULL(qi.ROE_Amount,0) as ROE_Amount,          
CAST(0 as float) as QtyAvailable,    
ISNULL(stk.StockImage,'/Uploads/Stock/NoimageStock.jpg') as StockImage,                
qi.Additional_Text,                
qi.GroupName,                
qi.Rank,    
qi.RevisedToLineID,    
qi.GuardLineID as StaffID,    
ISNULL(stk.Weight,0) as StockWeight,                
ISNULL(stk.Width,0) as StockWidth,                
ISNULL(stk.Length,0) as StockLength,    
concat(stf.Firstname ,' ',stf.Surname) as StaffName,
c.Value as StockContainer,    
ISNULL(asp.NoDiscountAllowed,0) as NoDiscountAllowed,    
ISNULL(asp.MinSellingPriceEx,0) as StockMinSellingPriceEx,    
ISNULL(asp.CostPriceEx,0) as StockCostPriceEx,    
ISNULL(asp.SellingPriceEx,0) as StockPriceEx,    
r.StartDate as RentalFrom,    
r.EndDate as RentalTo,    
r.Duration,    
r.RentalID,    
stk.IsRentable,    
stk.quoteGroupID,    
stk.IsManufactured,    
((ISNULL(stk.Weight,0) * qi.Qty) / 1000) as mass,    
(((stk.Length * stk.Width) / 1000) * qi.Qty) as area,    
stk.ExcludeMinGPB2B,    
stk.ExcludeMinGPQuotes,    
hrm.ReportLineID as HumeReportLineID,    
hrm.ReportType as HumeReportType,    
tcd.TransportCostID,    
atc.XAxisZoneID,    
atc.YAxizZoneID,    
atc.TransportTypeID,    
atc.CostPriceEx as TransportCost,    
(CASE WHEN usf.UserStockFavouriteID IS NOT NULL THEN 1 ELSE 0 END) as isFav,    
(qi.PriceEx * qi.Qty* ((100 - (qi.DiscPerc)) / 100)) as TotalExcl,    
(qi.PriceEx * qi.Qty * ((100 - (qi.DiscPerc)) / 100)* (qi.Tax / 100 + 1)) as TotalIncl,    
(ISNULL(qi.CostPriceEx,0) * ISNULL(qi.Qty,0)) as TotalCost  ,
concat(Solrep.FirstName , ' ' , Solrep.Surname) as SolutionRep,
concat(valrep.FirstName , ' ' , valrep.Surname) as ValueAddRep,
concat(telsale.FirstName , ' ' , telsale.Surname) as TeleSalesRep,
quotefor.Value as QuoteFor,
ot.Value  as OrderType,
ot1.Value  as OrderType2,
qsl.Value  as QuoteSource,
concat(cr.FirstName , ' ' , cr.Surname) as CreatedByName,
(ent_cont.FirstName + ' ' + ent_cont.Surname) as ContactName,
pbq.ProjBudgetQuoteID
from COST_ESTIMATE_MASTER d                
join Entity cl on d.EntityID = cl.EntityID      
left join EntityContact ent_cont on d.AttentionOf = ent_cont.EntityContactID  
left join AccASSET ass on d.MasterAssetID = ass.AssetID    
left join AccStock assstk on ass.StockID = assstk.StockID    
LEFT join COST_ESTIMATE_DETAIL qi on d.DocID = qi.DocID      
left join Staff stf on qi.GuardLineID = stf.StaffID    
LEFT join AccStock stk on qi.StockID = stk.StockID                
left join Users salrep on d.SalesRepID = salrep.UserID                
left join Staff salrepstaff on salrep.StaffID = salrepstaff.StaffID      
left join EntityContact entcont on d.AttentionOf = entcont.EntityContactID        
LEFT join B2B_DealerClients bdc on d.B2BDealerClientID = bdc.DealerClientID    
LEFT join B2B_DealerContacts bdcont on d.B2BDealerContactID = bdcont.DealerContactID    
left join (select * from Lookup where Class = 'quotestatus')st on d.DocStatus = st.Value    
left join Lookup accstat on cl.AccStatID = accstat.LookupID    
left join Lookup payterm on cl.PaymentTerms = payterm.LookupID                
left join LinkLookup c on qi.ContainerID = c.LinkLookupID                
left join AccStockPrice asp on stk.StockID = asp.StockId AND c.LinkedTo = asp.DivisionId AND qi.PriceCategoryID = asp.PriceCategoryID                
left join Rental r on qi.LineID = r.LineID                
left join Hume_QuoteReportMapping hrm on qi.LineID = hrm.QuoteLineID            
left join TRANSPORT_COST_DETAIL tcd on d.DocID = tcd.DocID AND qi.LineID = tcd.LineID        
left join AccTranportCost atc on tcd.TransportCostID = atc.TransportCostID                
left join QuoteStationary qs on d.DocID = qs.QuoteID                
left join Stationaries s on qs.StationaryID = s.ID      
left join AccTaxType tt on cl.TaxTypeID = tt.TaxTypeID                 
left join (select * from Projects where ISNULL(isJob,0) = 1) pp on d.ProjectID = pp.ProjectID      
left join UserStockFavourite usf on qi.StockID = usf.StockID  
left join staff Solrep on d.SolutionRepID = Solrep.StaffID  
left join staff valrep on d.ValueAddRepID = valrep.StaffID  
left join staff telsale on d.TeleSalesRepID = telsale.StaffID  
left join Lookup quotefor on d.QuoteForID = quotefor.LookupID
left join Lookup Ot on d.OrderTypeID = Ot.LookupID
left join Lookup Ot1 on d.OrderTypeID2 = Ot1.LookupID
left join Lookup qsl on d.QuoteSourceID = qsl.LookupID
left join Lookup dv on d.DivisionID = dv.LookupID
left join Users cr on d.CreatedBy = cr.UserID
left join ProjectBudgetQuotes pbq on pbq.DocID = d.DocID and pbq.ProjectID = d.ProjectID
where d.DocID = @DocID
GO