SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_DETAILS_BY_ENTITY] (@EntityID int,@UserID int)

AS

DECLARE @TodayDate varchar(50)
set @TodayDate = convert(varchar, getdate(), 23)


IF OBJECT_ID('tempdb..#CreditLimitData') IS NOT NULL DROP TABLE #CreditLimitData  
  
CREATE TABLE #CreditLimitData  
(  
EntityID int,  
AccountNumber varchar(4000),  
AccountName varchar(4000),  
Currency varchar(4000),  
CreditLimit money,  
PaymentTerms varchar(max),  
Invoiced money,  
[Paid] money,  
[Credited] money,  
[Balance] money,  
[AvailableCredit] money
) 

INSERT INTO #CreditLimitData  
EXEC [SP_API_AccountBalance] @TodayDate, @EntityID , 0, ''

DECLARE @IgnoreMinSellingPrice bit
DECLARE @CreditLimitOverrideBy decimal(18,2)
DECLARE @CreditLimit decimal(18,2)
DECLARE @Balance decimal(18,2)
DECLARE @PaymentTerms nvarchar(max)
SELECT Top 1 @IgnoreMinSellingPrice = isnull(IgnoreMinSellingPrice,0),@CreditLimitOverrideBy = ISNULL(s.CreditLimitOverrideBy,0) FROM Users u join
Staff s on u.StaffID = s.StaffID where userid = @UserID

DECLARE @CreditLimitOverridePerc decimal(18,2)
set @CreditLimitOverridePerc = (SELECT Top 1 isnull(CreditLimitOverridePerc,0) FROM Entity where EntityID = @EntityID)

select top 1 @CreditLimit = CreditLimit,@Balance = Balance,@PaymentTerms = PaymentTerms from #CreditLimitData

IF(@IgnoreMinSellingPrice != 1)
BEGIN
	IF(@CreditLimitOverridePerc > 0)
	BEGIN
		set @CreditLimit = (select (@CreditLimit + ((@CreditLimit * @CreditLimitOverridePerc) / 100)))
	END
	ELSE IF(@CreditLimitOverrideBy > 0)
	BEGIN
		set @CreditLimit = (select (@CreditLimit + ((@CreditLimit * @CreditLimitOverrideBy) / 100)))
	END
END

select @CreditLimit as CreditLimit,@Balance as Balance,@PaymentTerms as PaymentTerms


select ISNULL(e.PriceListID,0) as PriceCategoryID,
u.UserID as SalesConsID,
isnull(u.FirstName,'') + ' ' + isnull(u.Surname,'') as SalesConsName, 
e.SalesTeleID,
isnull(st.Firstname,'') + ' ' + isnull(st.Surname,'') as SalesTeleName,
e.SalesValueID,
isnull(sv.Firstname,'') + ' ' + isnull(sv.Surname,'') as SalesValueName, 
e.SalesSolutionID,
isnull(ss.Firstname,'') + ' ' + isnull(ss.Surname,'') as SalesSolutionName, 
e.IsRequiredOrderNumber,
e.MinimumGPPerc,
l.Value as AccountStatus,
ISNULL(l.Colour,'#000000') as AccountStatusColor,
pt.Value as PaymentTerms,
ISNULL(l.Colour,'#000000') as PaymentTermsColor
from Entity e
left join Users u on e.SalesConsID = u.StaffID
left join Users st on e.SalesTeleID = st.StaffID
left join Users sv on e.SalesValueID = sv.StaffID
left join Users ss on e.SalesSolutionID = ss.StaffID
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