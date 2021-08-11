SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_API_ClientQuery] 
(
@UserID bigint, @FilterClientID bigint , @FilterClientAccountNumber varchar(4000), @FilterClientName varchar (4000), @FilterDivisionID bigint
)
AS
--Created by : Hal Fynn
--Created date : 2018/07/03 13:31
--Last modified by : Hal Fynn
--Last modified : 2018/07/03 15:51

SELECT 
E.EntityID as [ClientID],
isnull(E.DateAdded,'2000/01/01') as [DateCreated],
isnull(E.DateModified, '2000/01/01') as [DateLastEdited],
E.Accountnum as [ClientAccountNumber],
E.Company as [ClientName],
E.LegalName as [ClientLegalName],
E.Switchboard as [PhoneNumber],
E.Fax as [FaxNumber],
E.Email as [EmailAddress],
E.URL as [WebsiteAddress],
E.VatNum as [VATRegistrationNumber],
E.CompRegNum as [CompanyRegistrationNumber],
TT.TaxTypeID as  [TaxTypeID],
TT.TaxTypeName As [TaxType],
isnull(TT.TaxPercentage,0) as [TaxPercentage],
ER.ExchangeRateID as [CurrencyID],
ER.Currency as [Currency],
E.CreditLimit as [CreditLimit],
E.PaymentTerms as [PaymentTermsID],
LPT.Value as [PaymentTerms],
LPC.LookupID  as [PriceCategoryID],
LPC.value as [PriceCategory]
FROM Entity E
LEFT JOIN (SELECT * FROM AccTaxType ) TT
	ON (E.TaxTypeID  = TT.TaxTypeID) OR (isnull(E.TaxTypeID,0) = 0 AND TT.IsDefault = 1)
LEFT JOIN (SELECT * FROM ExchangeRates ) ER
	ON  (E.Currency = ER.ExchangeRateID )  OR (isnull(E.Currency,0) = 0 AND ER.IsDefault = 1)
LEFT JOIN (SELECT * FROM Lookup) LPT
	ON E.PaymentTerms = LPT.LookupID 
LEFT JOIN (SELECT * FROM Lookup) LPC
	ON E.PriceListID = LPC.LookupID 
WHERE isnull(E.IsSupplier,0) = 0
AND ( E.EntityID IN (SELECT EntityID FROM EntityDivision WHERE DivisionID IN (SELECT DivisionID FROM UserDivisions where UserID = @UserID )) )
AND ( E.EntityID = @FilterClientID  OR isnull(@FilterClientID,0) = 0  )
AND ( E.AccountNum like '%' + @FilterClientAccountNumber + '%' )
AND ( E.Company like '%' + @FilterClientName + '%' )
AND ( E.EntityID IN (SELECT EntityID FROM EntityDivision WHERE DivisionID = @FilterDivisionID) OR @FilterDivisionID = 0)
GO