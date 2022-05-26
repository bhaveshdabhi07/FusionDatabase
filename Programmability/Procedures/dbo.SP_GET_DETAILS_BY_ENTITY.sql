SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DETAILS_BY_ENTITY] (@EntityID int)

AS

EXEC SP_GetClientCreditDetails @EntityID

select ISNULL(e.PriceListID,0) as PriceCategoryID,
u.UserID as SalesConsID,
e.SalesTeleID,
e.SalesValueID,
e.SalesSolutionID,
e.IsRequiredOrderNumber,
e.MinimumGPPerc,
l.Value as AccountStatus,
ISNULL(l.Colour,'#000000') as AccountStatusColor,
pt.Value as PaymentTerms,
ISNULL(l.Colour,'#000000') as PaymentTermsColor
from Entity e
left join Users u on e.SalesConsID = u.StaffID
left join Lookup l on e.AccStatID = l.LookupID
left join Lookup pt on e.PaymentTerms = pt.LookupID
where e.EntityID = @EntityID

select STUFF((SELECT n.[Description] +'\r\n' from Notes n where n.EntityID = @EntityID and n.OrderComments = 1 FOR XML PATH ('')), 1, 1, '')

select en.TaxTypeID, ISNULL(att.TaxPercentage, 0) as TaxPercentage from Entity en left join AccTaxType att on en.TaxTypeID = att.TaxTypeID where en.EntityID = @EntityID

select TOP 1 ((CASE when a.Address1 is null THEN '' ELSE (a.Address1 + ',') END) + (CASE when a.Address2 is null THEN '' ELSE (a.Address2 + ', ') END) + 
(CASE when a.Address3 is null THEN '' ELSE (a.Address3 + ', ') END)) as [Address] ,
(CASE when a.City is null THEN '' ELSE (a.City + ', ') END) as City,
(CASE when a.Region is null THEN '' ELSE (a.Region + ', ') END) as Region,
(CASE when a.Country is null THEN '' ELSE (a.Country + ', ') END) as Country,
(CASE when a.Code is null THEN '' ELSE (a.Code) END) as Code,
(CASE when a.AddressType is null THEN '' ELSE (a.AddressType + ', ') END) as AddressType
from EntityAddress a where a.EntityID = @EntityID and a.IsDefault = 1


select ProjectID as ID, ISNULL(JobCode,'') as [Name] from Projects where EntityID = @EntityID AND ISNULL(isJob,0) = 1
GO