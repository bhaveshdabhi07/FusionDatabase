SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PREVIEW_QUOTE_DETAILS]          
(@DocID int)          
AS          
/***************************************************************************            
Created by        :     Bhavesh Dabhi            
Created date      :     2021/03/19            
Last modified by  :                
Last modified     :                
Comments   :          
***************************************************************************/          
select          
d.DocID,          
d.DateCompleted,          
d.EndDate,          
d.EntityID,          
d.DocStatus,          
d.ROE,          
d.TaxTypeID,          
d.Tax,          
d.ClientPO,          
d.DivisionID,          
l.Value as Division,          
d.Currency,          
d.Descr,          
d.SalesRepID,          
d.AttentionOf,          
entcont.Cell as AttenTel,          
d.DateCreated,          
d.CreatedBy,          
cl.Company as ClientName,          
cl.LegalName,          
cl.AlternateCompanyID,          
entcont.Email,          
entcont.FirstName + ' ' + entcont.Surname as AttentionName,          
salrep.FirstName + ' ' + salrep.Surname as SalesRepName,          
salrepstaff.Email as SalesRepEmail,          
salrepstaff.Cell as SalesRepCell,          
ISNULL(bankdet.Banking,'No Details available') as Banking,          
bankdet.CoRegNo,          
bankdet.VatRegNo as VATRegNo,          
(select TOP 1 Address1 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Physical%') as Address1,          
(select TOP 1 Address2 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Physical%') as Address2,          
(select TOP 1 Address3 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Physical%') as Address3,          
(select TOP 1 Address4 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Physical%') as Address4,          
(select TOP 1 Address1 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Postal%') as PostalAddress1,          
(select TOP 1 Address2 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Postal%') as PostalAddress2,          
(select TOP 1 Address3 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Postal%') as PostalAddress3,          
(select TOP 1 Address4 from EntityAddress where EntityID = cl.EntityID AND AddressType LIKE '%Postal%') as PostalAddress4,          
d.Address,          
d.City,          
d.Region as [State],          
d.Code as [Zip],          
d.Country,          
cl.Switchboard as CoTel,          
cl.Fax as CoFax,          
cl.Email as CoEmail,          
cl.website as CoWebsite,          
[add].Address1 as DivAddr1,          
[add].Address2 as DivAddr2,          
[add].Address3 as DivAddr3,          
[add].Code as DivAddrCode,          
cl.VATnum as VatNo,          
bankdet.Telephone as BankTel,          
bankdet.Faxno as BankFax,          
bankdet.Emails as BankEmail,          
bankdet.URL as BankWebsite,          
bankdet.DivDeliveryAddress1 +' '+bankdet.DivDeliveryAddress2 + ' ' + bankdet.DivDeliveryAddress3 as BankAddress,          
bankdet.Footer as BankDirectors,          
bankdet.CoRegNo as BankReg,          
bankdet.Terms as ExportedNo,          
d.DateCreated as DocDate,          
d.Memo,          
d.TermCondition,          
payterm.Value as PaymentTerms,          
cl.accountnum as AccountNum,          
(case when d.RevisedToDoc is not null then cast(d.RevisedToDoc as bigint) else null end) as RevisedOfDocID,          
ISNULL(cl.IsB2BDealer,0) as IsB2BDealer,          
ISNULL(cl.ClientLogoPath,'/Uploads/Stock/NoimageStock.jpg') as ClientLogoPath,          
d.B2BDealerClientID,          
d.B2BDealerContactID,          
d.DeliveryAddress as DelAddress,          
d.DeliveryDate as DelDate,          
d.ScopeOfWork,          
d.ProjectID,          
ot1.Value as accCostOther1String,          
ot2.Value as accCostOther2String,          
ot3.Value as accCostOther3String,          
d.accCostOther4,          
d.accCostOther5,          
d.accCostOther6,          
qs.StationaryID,          
qs.Description,          
ISNULL(s.AddToEmail,0) as AddToEmail,          
ISNULL(qi.LineID,0) as LineID,            
qi.StockID,          
qi.StockDescription,          
qi.StockCode,          
qi.Qty,          
qi.PriceCategoryID,          
ISNULL(qi.CostPriceEx,0) as    CostPriceEx      ,
ISNULL(qi.PriceEx,0) as   PriceEx,       
ISNULL(qi.DiscPerc,0) as   DiscPerc,            
ISNULL(qi.TaxTypeID,ISNULL(tt.TaxTypeID,ISNULL(ttt.TaxTypeID,null))) as LineTaxTypeID,          
ISNULL(qi.Tax,ISNULL(tt.TaxPercentage,ISNULL(ttt.TaxPercentage,0))) as LineTax,          
qi.MarkupPerc,          
qi.WastePerc,          
qi.Comments,          
qi.ContainerID,          
qi.DivisionID as LineDivisionID,          
ISNULL(qi.SplitQty,'0')as X,    
ISNULL(qi.SplitLength,'0') as Y,           
ISNULL(qi.Currency_ROE,0) as Currency_ROE,          
qi.Currency_Type,          
ISNULL(qi.ROE_Amount,0) as ROE_Amount,          
ISNULL(stk.StockImage,'/Uploads/Stock/NoimageStock.jpg') as StockImage,          
qi.Additional_Text,          
qi.GroupName,          
qi.Rank,          
ISNULL(stk.Weight,0) as StockWeight,          
ISNULL(stk.Width,0) as StockWidth,          
ISNULL(stk.Length,0) as StockLength,  
ps.FirstName + ' '+ ps.Surname as ValueAddRep,  
lg.FirstName + ' '+ lg.Surname as SolutionRep,  
ts.FirstName + ' '+ ts.Surname as TeleSalesRep,
d.ExportedDoc,
rr.Value as RejectedReason,
(select TOP 1 Description from Notes where QuoteID = d.DocID AND Subject = 'Quote Rejected') as RejectedComments,
ISNULL(p.SupplierID,pp.SupplierID) as SupplierID,
ISNULL(p.SupplierContactID,pp.SupplierContactID) as SupplierContactID,
ISNULL(p.ProjectID,pp.ProjectID) as JobID,
cb.FirstName + ' ' + cb.Surname as CreatedByName
from COST_ESTIMATE_MASTER d          
join Entity cl on d.EntityID = cl.EntityID  
left join Users ps on cl.SalesValueID = ps.StaffID  
left join Users lg on cl.SalesSolutionID = lg.StaffID  
left join Users ts on cl.SalesTeleID = ts.StaffID  
LEFT join (select * from COST_ESTIMATE_DETAIL where ComponentOfLineID IS NULL) qi on d.DocID = qi.DocID          
LEFT join AccStock stk on qi.StockID = stk.StockID          
left join Users salrep on d.SalesRepID = salrep.UserID          
left join Staff salrepstaff on salrep.StaffID = salrepstaff.StaffID    
left join Users cb on d.CreatedBy = cb.UserID  
left join EntityContact entcont on d.AttentionOf = entcont.EntityContactID          
left join AccDocumentSetup bankdet on d.DivisionID = bankdet.DivisionID          
left join DivisionAddress [add] on d.DivisionID = [add].DivisionID          
left join Lookup payterm on cl.PaymentTerms = payterm.LookupID          
left join Lookup l on d.DivisionID = l.LookupID          
left join Lookup ot1 on d.accCostOther1 = ot1.LookupID          
left join Lookup ot2 on d.accCostOther2 = ot2.LookupID          
left join Lookup ot3 on d.accCostOther3 = ot3.LookupID       
left join Lookup rr on d.RejectReasonID = rr.LookupID  
left join QuoteStationary qs on d.DocID = qs.QuoteID          
left join Stationaries s on qs.StationaryID = s.ID          
left join AccTaxType tt on cl.TaxTypeID = tt.TaxTypeID          
left join AccTaxType ttt on ttt.IsDefault = 1     
left join (select * from Projects where ISNULL(isJob,0) = 1) p on d.DocID = p.CEDocID
left join (select * from Projects where ISNULL(isJob,0) = 1) pp on d.ProjectID = pp.ProjectID
where d.DocID = @DocID
GO