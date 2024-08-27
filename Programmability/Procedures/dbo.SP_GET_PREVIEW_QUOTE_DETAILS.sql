SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PREVIEW_QUOTE_DETAILS]              
(@DocID int,  
@Type int = null)              
AS              
/***************************************************************************                
Created by        :     Bhavesh Dabhi                
Created date      :     2021/03/19                
Last modified by  :     Freddy Schlechter               
Last modified     :     2024/05/06               
Comments   :            Added a Count to fool SQL Excecution plan caching  
***************************************************************************/    


--DECLARE @DocID int = 21122
--DECLARE @Type int = 1

    
DECLARE @QuoteApproveStatus as varchar(100) = (select SettingValue from SystemSetting where SettingName = 'QUOTE_ACCEPT_STATUS')  
DECLARE @QuoteRejectStatus as varchar(100) = (select SettingValue from SystemSetting where SettingName = 'QUOTE_REJECT_STATUS')  
DECLARE @B2BQuoteApproveStatus as varchar(100) = (select SettingValue from SystemSetting where SettingName = 'QUOTE_B2B_ACCEPT_STATUS')  
DECLARE @B2BQuoteRejectStatus as varchar(100) = (select SettingValue from SystemSetting where SettingName = 'QUOTE_B2B_REJECT_STATUS')  

/**************************************************************/
--This was done to get a Count of rows that is then used in the actual select to fool SQL in not allocating excessive memory to the Query
/**************************************************************/
DECLARE @Count int

Set @Count = (Select Count(*) from COST_ESTIMATE_MASTER d              
Left join (Select EntityID,Company, LegalName,SalesConsID, SalesValueID, SalesSolutionID, SalesTeleID, PaymentTerms, TaxTypeID, compregnum, VATnum,URL,accountnum, IsB2BDealer, ClientLogoPath, Switchboard, Fax, Email, website, AlternateCompanyID From Entity) cl on d.EntityID = cl.EntityID      
left join (Select UserID, StaffID, FirstName, Surname From Users) ps on cl.SalesValueID = ps.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) lg on cl.SalesSolutionID = lg.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) ts on cl.SalesTeleID = ts.StaffID      
LEFT join COST_ESTIMATE_DETAIL qi on d.DocID = qi.DocID    
left join (Select StaffID, FirstName, Surname, StaffNum, Email, Cell, StaffPicture From Staff) stf on qi.GuardLineID = stf.StaffID  
LEFT join AccStock stk on qi.StockID = stk.StockID              
left join (Select UserID, StaffID, FirstName, Surname From Users) salrep on d.SalesRepID = salrep.UserID              
left join (Select StaffID, FirstName, Surname, StaffNum, Email, Cell, StaffPicture From Staff) salrepstaff on salrep.StaffID = salrepstaff.StaffID        
left join (Select UserID, StaffID, FirstName, Surname From Users) cb on d.CreatedBy = cb.UserID      
left join (Select EntityContactID, FirstName, Surname, EntityID, Phone1, Cell, Email, JobTitle, Country From EntityContact) entcont on d.AttentionOf = entcont.EntityContactID              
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
OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%Physical%' and EntityID  = d.EntityID order by EntityAddressID desc )pAdd  
left join EntityAddressZone pheaz on pAdd.ZoneID = pheaz.EntityAddressZoneID  
OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%Postal%' and EntityID  = d.EntityID order by EntityAddressID desc)poAdd  
left join EntityAddressZone poeaz on poAdd.ZoneID = poeaz.EntityAddressZoneID  
OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%gps%' and EntityID  = d.EntityID order by EntityAddressID desc)gps
OUTER APPLY (select top(1)* from COST_ESTIMATE_STATUS_LOG where DocID  = d.DocID order by DateChanged desc)quotelog  
LEFT JOIN (select MIN(Description) as [Description], QuoteID from Notes where QuoteID IS NOT NULL AND Subject = 'Quote Rejected' Group By QuoteID) RNOTE
ON d.DocID = RNOTE.QuoteID
LEFT JOIN (select MAX(IPAddress) as [IPAddress], DocID from COST_ESTIMATE_STATUS_LOG   where DocID IS NOT NULL AND IPAddress IS NOT NULL Group by DocID) IPADD
ON d.DocID = IPADD.DocID
where d.DocID = @DocID AND  
(@Type IS NULL OR @Type != 0 OR (@Type = 0 AND d.DocStatus != (CASE WHEN d.QuoteType = 1 THEN @B2BQuoteApproveStatus ELSE @QuoteApproveStatus END) AND d.DocStatus != (CASE WHEN d.QuoteType = 1 THEN @B2BQuoteRejectStatus ELSE @QuoteRejectStatus END)  
AND (d.QLinkExpired = 0 OR d.QLinkExpired IS NULL))))
/**************************************************************/
  
select Top (@Count)
d.DocID,              
d.DateCompleted,              
d.EndDate,              
d.EntityID,              
d.DocStatus,              
d.ROE,        
d.ClientPO,              
d.DivisionID,              
l.Value as Division,              
d.Currency,              
d.Descr,              
d.SalesRepID,              
d.AttentionOf,              
entcont.Phone1 as AttenTel,      
entcont.Cell as AttenCell,  
d.DateCreated,              
d.CreatedBy,              
cl.Company as ClientName,              
cl.LegalName,              
cl.AlternateCompanyID,  
gps.Address5 as Location,  
entcont.Email,    
entcont.FirstName,  
entcont.Surname,  
entcont.FirstName + ' ' + entcont.Surname as AttentionName,    
entcont.JobTitle,  
entcont.BirthDate ContactBirthDate,
DATEDIFF(hour,entcont.BirthDate,GETDATE())/8766 AS ContactAge,
gn.Value ContactGender,
cpAdd.Address1 as ContactAddress1,              
cpAdd.Address2 as ContactAddress2,              
cpAdd.Address3 as ContactAddress3,              
cpAdd.Address4 as ContactAddress4,    
cpAdd.City as ContactCity,  
cpAdd.Code as ContactCode,  
cpAdd.Country as ContactCountry,  
cpAdd.Region as ContactRegion,  
salrep.FirstName + ' ' + salrep.Surname as SalesRepName,              
salrepstaff.Email as SalesRepEmail,              
salrepstaff.Cell as SalesRepCell,    
salrepstaff.StaffPicture as SalesRepPicture,    
ISNULL(bankdet.Banking,'No Details available') as Banking,              
bankdet.CoRegNo,              
bankdet.VatRegNo as VATRegNo,   
pAdd.Address1 as Address1,              
pAdd.Address2 as Address2,              
pAdd.Address3 as Address3,              
pAdd.Address4 as Address4,        
pAdd.City as PhCity,              
pAdd.Region as [State],              
pAdd.Code as PhCode,              
pAdd.Country as PhCountry,      
pAdd.Code as AddrCode,    
pAdd.Region as PhRegion,  
pAdd.ZoneID as PhZoneID,  
poAdd.Address1 as PostalAddress1,              
poAdd.Address2 as PostalAddress2,              
poAdd.Address3 as PostalAddress3,              
poAdd.Address4 as PostalAddress4,    
poAdd.City as PostalCity,  
poAdd.Code as PostalCode,  
poAdd.Country as PostalCountry,  
poAdd.Region as PostalRegion,  
poAdd.ZoneID as PostalZoneID,  
d.Address,      
cl.Switchboard as CoTel,              
cl.Fax as CoFax,              
cl.Email as CoEmail,              
cl.website as CoWebsite,              
[add].Address1 as DivAddr1,              
[add].Address2 as DivAddr2,              
[add].Address3 as DivAddr3,              
[add].Code as DivAddrCode,  
[add].Code as Zip,  
[add].City as City,  
[add].State as State,  
cl.VATnum as VatNo,              
bankdet.Telephone as BankTel,              
bankdet.Faxno as BankFax,              
bankdet.Emails as BankEmail,              
bankdet.URL as BankWebsite,              
bankdet.DivDeliveryAddress1 +' '+bankdet.DivDeliveryAddress2 + ' ' + bankdet.DivDeliveryAddress3 as BankAddress,              
bankdet.Footer as BankDirectors,              
bankdet.CoRegNo,              
bankdet.Terms as ExportedNo,      
bankdet.Banking as BankDetail,  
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
ISNULL(qi.TaxTypeID,ISNULL(tt.TaxTypeID,ISNULL(ttt.TaxTypeID,null))) as TaxTypeID,              
ISNULL(qi.Tax,ISNULL(tt.TaxPercentage,ISNULL(ttt.TaxPercentage,0))) as Tax,              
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
RNOTE.Description as RejectedComments,  
ISNULL(p.SupplierID,pp.SupplierID) as SupplierID,    
ISNULL(p.SupplierContactID,pp.SupplierContactID) as SupplierContactID,    
ISNULL(p.ProjectID,pp.ProjectID) as JobID,    
cb.FirstName + ' ' + cb.Surname as CreatedByName,   
IPADD.IPAddress as IPAddress,  
d.SignOffDate,    
d.FullName,    
cl.compregnum CoRegistrationNo,    
cl.URL CoURL,  
d.IsQlinkEdit,  
pheaz.ZoneName as PhZoneName,  
poeaz.ZoneName as PostalZoneName,  
EntityDivs = JSON_VALUE(      
       REPLACE(      
        (Select _ = CONVERT(varchar,ed.DivisionID) From EntityDivision ed Where ed.EntityID = d.EntityID FOR JSON PATH)      
        ,'"},{"_":"',','),'$[0]._'),  
stf.Firstname + ' ' + stf.Surname as StaffName,  
d.QLinkExpired,
quotelog.DateChanged as AcceptedDate  
from COST_ESTIMATE_MASTER d              
Left join (Select EntityID,Company, LegalName,SalesConsID, SalesValueID, SalesSolutionID, SalesTeleID, PaymentTerms, TaxTypeID, compregnum, VATnum,URL,accountnum, IsB2BDealer, ClientLogoPath, Switchboard, Fax, Email, website, AlternateCompanyID From Entity) cl on d.EntityID = cl.EntityID      
left join (Select UserID, StaffID, FirstName, Surname From Users) ps on cl.SalesValueID = ps.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) lg on cl.SalesSolutionID = lg.StaffID      
left join (Select UserID, StaffID, FirstName, Surname From Users) ts on cl.SalesTeleID = ts.StaffID      
LEFT join COST_ESTIMATE_DETAIL qi on d.DocID = qi.DocID    
left join (Select StaffID, FirstName, Surname, StaffNum, Email, Cell, StaffPicture From Staff) stf on qi.GuardLineID = stf.StaffID  
LEFT join AccStock stk on qi.StockID = stk.StockID              
left join (Select UserID, StaffID, FirstName, Surname From Users) salrep on d.SalesRepID = salrep.UserID              
left join (Select StaffID, FirstName, Surname, StaffNum, Email, Cell, StaffPicture From Staff) salrepstaff on salrep.StaffID = salrepstaff.StaffID        
left join (Select UserID, StaffID, FirstName, Surname From Users) cb on d.CreatedBy = cb.UserID      
left join (Select EntityContactID, FirstName, Surname, EntityID, Phone1, Cell, Email, JobTitle, Country, BirthDate, Gender From EntityContact) entcont on d.AttentionOf = entcont.EntityContactID 
left join Lookup gn on entcont.Gender = gn.LookupID  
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

--Left Join (Select EntityId, MAX(Address1) as [Address1], MAX(Address2) as [Address2], MAX(Address3) as [Address3], MAX(City) as [City], MAX(Region) as [Region], MAX(Code) as [Code], MAX(Country) as [Country], MAX(State) as [State], MAX(Address4) as [Address4], MAX(Address5) as [Address5], MAX(ZoneID) as [ZoneID] From EntityAddress where AddressType LIKE '%Physical%' Group By EntityID) pAdd
--ON d.EntityID = pAdd.EntityID
  
OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%Physical%' and EntityID  = d.EntityID order by EntityAddressID desc )pAdd  
left join EntityAddressZone pheaz on pAdd.ZoneID = pheaz.EntityAddressZoneID  

--Left Join (Select EntityId, MAX(Address1) as [Address1], MAX(Address2) as [Address2], MAX(Address3) as [Address3], MAX(City) as [City], MAX(Region) as [Region], MAX(Code) as [Code],  MAX(Country) as [Country], MAX(State) as [State], MAX(Address4) as [Address4], MAX(Address5) as [Address5], MAX(ZoneID) as [ZoneID] From EntityAddress where AddressType LIKE '%Postal%' Group By EntityID) poAdd
--ON d.EntityID = poAdd.EntityID

OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%Postal%' and EntityID  = d.EntityID order by EntityAddressID desc)poAdd  
left join EntityAddressZone poeaz on poAdd.ZoneID = poeaz.EntityAddressZoneID  

--Left Join (Select EntityId, MAX(Address1) as [Address1], MAX(Address2) as [Address2], MAX(Address3) as [Address3], MAX(City) as [City], MAX(Region) as [Region], MAX(Code) as [Code],  MAX(Country) as [Country], MAX(State) as [State], MAX(Address4) as [Address4], MAX(Address5) as [Address5], MAX(ZoneID) as [ZoneID] From EntityAddress where AddressType LIKE '%gps%' Group By EntityID) gps
--ON d.EntityID = gps.EntityID

OUTER APPLY (select top(1)* from EntityAddress where AddressType LIKE '%gps%' and EntityID  = d.EntityID order by EntityAddressID desc)gps

--Left Join (Select DocID, MAX(NewDocStatus) as [NewDocStatus], MAX(OldDocStatus) as [OldDocStatus], MAX(DateChanged) as [DateChanged], MAX(UserID) as [UserID], MAX(IPAddress) as [IPAddress] From COST_ESTIMATE_STATUS_LOG Group By DocID) quotelog
--ON d.DocID = quotelog.DocID

OUTER APPLY (select top(1)* from COST_ESTIMATE_STATUS_LOG where DocID  = d.DocID order by DateChanged desc)quotelog  
LEFT JOIN (select MIN(Description) as [Description], QuoteID from Notes where QuoteID IS NOT NULL AND Subject = 'Quote Rejected' Group By QuoteID) RNOTE
ON d.DocID = RNOTE.QuoteID
LEFT JOIN (select MAX(IPAddress) as [IPAddress], DocID from COST_ESTIMATE_STATUS_LOG   where DocID IS NOT NULL AND IPAddress IS NOT NULL Group by DocID) IPADD
ON d.DocID = IPADD.DocID
OUTER APPLY (select top(1)* from EntityContactAddress where AddressType LIKE '%Physical%' and EntityContactID  = entcont.EntityContactID order by EntityContactAddressID desc ) cpAdd  
left join EntityAddressZone cpz on cpAdd.ZoneID = cpz.EntityAddressZoneID  
where d.DocID = @DocID AND  
(@Type IS NULL OR @Type != 0 OR (@Type = 0 AND d.DocStatus != (CASE WHEN d.QuoteType = 1 THEN @B2BQuoteApproveStatus ELSE @QuoteApproveStatus END) AND d.DocStatus != (CASE WHEN d.QuoteType = 1 THEN @B2BQuoteRejectStatus ELSE @QuoteRejectStatus END)  
AND (d.QLinkExpired = 0 OR d.QLinkExpired IS NULL)))

select * from EntityContact

select * from EntityContactAddress
GO