SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   View [dbo].[V_RESOURCE_LIST]
AS
--created by    :
--created Date  :
--modified by   : Hemendra
--modified date : 06/06/2025
--comment		: Add StocksubsubType Column 

SELECT  
	st.StockID as ID,
	st.StockCode as Code,
	st.StockDescriptiON as Description,
	st.StockType as TypeID,
	stty.Value as Type,
	st.JournalID as GLGroupID,
	slby.Value as SoldIn,
	st.SoldBy as SoldinID,
	st.StockValuationMethod as ValuationMethodID,
	tax.TaxTypeName as Vat,
	st.TaxTypeID as VatID,
	st.SoldByToPurchasedByRatio as Ratio,
	prby.Value as PurchasedIn,
	st.PurchasedBy as PurchasedInID,
	st.Additional5,
	brd.Value as Additional5Name,
	st.Additional6,
	prt.Value as Additional6Name,
	st.Additional1,
	st.Additional2,
	st.Additional3,
	st.Additional4,
	st.Additional7,
	st.Additional8,
	st.Additional9,
	ad9.Value as Additional9Name,
	st.Additional10,
	ad10.Value as Additional10Name,
	st.Additionaldate,
	st.Specifications,
	ST.SubTypeID,
	subtyp.Value as SubType,
	st.StockImage,
	st.IsHidden, 
	isnull(st.TaxTypeID,0) as TaxTypeID,
	isnull(tax.TaxPercentage,0) AS TaxPercentage,
	st.ReportCategoryID,
	rc.Value as ReportCategory,
	st.LeadTime,
	st.Warranty,
	st.ResourceSource,
	rs.Value as ResourceSourceName,
	st.quoteGroupID,
	qg.Value as GroupName,
	st.ManufacureID,
	man.Value as ManufacturerName,
	st.Barcode,
	bg.LookupID as B2BGroupID,
	bg.Value as B2BGroupName,
	st.SubLinkLookupID,
	st.IsTangible,
	st.NoUploadRequired,
	st.ShowOnB2B,
	st.ShowOnB2C,
	st.IsPromotional,
	st.MiscItem,
	st.B2BTypeID,
	st.B2BSubTypeID,
	st.B2BSubSubTypeID,
	sst.Value as StockSubSubType
FROM AccStock st
LEFT JOIN (SELECT LookupID, Value, Class, TempID FROM Lookup) stty 
	ON st.StockType = stty.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) slby 
	ON st.SoldBy = slby.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) prby 
	ON st.PurchasedBy =prby.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) brd 
	ON st.Additional5 =brd.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) prt 
	ON st.Additional6 =prt.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) ad9 
	ON st.Additional9 =ad9.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) ad10 
	ON st.Additional10 =ad10.LookupID
LEFT JOIN (SELECT LinkLookupID, Value, Class FROM LinkLookup) subtyp 
	ON st.SubTypeID =subtyp.LinklookupID
LEFT JOIN (SELECT TaxTypeID, TaxTypeName,TaxPercentage FROM AccTaxType) tax 
	ON tax.TaxTypeID = st.TaxTypeID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) rc 
	ON st.ReportCategoryID = rc.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) rs 
	ON st.ResourceSource = rs.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) qg 
	ON st.quoteGroupID = qg.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) man 
	ON st.ManufacureID = man.LookupID
LEFT JOIN (SELECT LookupID, Value, Class FROM Lookup) bg 
	ON stty.TempID = bg.LookupID
LEFT JOIN (SELECT SubLinkLookupID, Value, Class FROM SubLinkLookup) sst
	ON st.SubLinkLookupID = sst.SubLinkLookupID
GO