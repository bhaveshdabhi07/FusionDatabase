SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_RESOURCE_LIST]
AS

WITH LookupData (LookupID,Value,Class,TempID) as
(select LookupID,Value,Class,TempID from Lookup)


select st.StockID as ID,st.StockCode as Code,st.StockDescription as Description,st.StockType as TypeID,stty.Value as Type,st.JournalID as GLGroupID,
slby.Value as SoldIn,st.SoldBy as SoldinID,st.StockValuationMethod as ValuationMethodID,txtyp.TaxTypeName as Vat,st.TaxTypeID as VatID,
st.SoldByToPurchasedByRatio as Ratio,prby.Value as PurchasedIn,st.PurchasedBy as PurchasedInID,
st.Additional5,brd.Value as Additional5Name,st.Additional6,prt.Value as Additional6Name,st.Additional1,st.Additional2,st.Additional3,st.Additional4,
st.Additional7,st.Additional8,st.Additional9,ad9.Value as Additional9Name,st.Additional10,ad10.Value as Additional10Name,st.Additionaldate,
st.Specifications,ST.SubTypeID,subtyp.Value as SubType,st.StockImage,st.IsHidden, isnull(st.TaxTypeID,0) as TaxTypeID, isnull(tax.TaxPercentage,0) AS TaxPercentage,
st.ReportCategoryID,rc.Value as ReportCategory,st.LeadTime,st.Warranty,st.ResourceSource,rs.Value as ResourceSourceName,st.quoteGroupID,qg.Value as GroupName,st.ManufacureID,man.Value as ManufacturerName,
st.Barcode,bg.LookupID as B2BGroupID,bg.Value as B2BGroupName,st.SubLinkLookupID,st.IsTangible,st.NoUploadRequired,st.ShowOnB2B,st.ShowOnB2C,
st.IsPromotional,st.MiscItem,st.B2BTypeID,st.B2BSubTypeID,st.B2BSubSubTypeID
from AccStock st
left join LookupData stty on st.StockType = stty.LookupID
left join LookupData slby on st.SoldBy = slby.LookupID
left join AccTaxType txtyp on st.TaxTypeID = txtyp.TaxTypeID
left join LookupData prby on st.PurchasedBy =prby.LookupID
left join LookupData brd on st.Additional5 =brd.LookupID
left join LookupData prt on st.Additional6 =prt.LookupID
left join LookupData ad9 on st.Additional9 =ad9.LookupID
left join LookupData ad10 on st.Additional10 =ad10.LookupID
left join LinkLookup subtyp on st.SubTypeID =subtyp.LinklookupID
left join AccTaxType tax on tax.TaxTypeID = st.TaxTypeID
left join LookupData rc on st.ReportCategoryID = rc.LookupID
left join LookupData rs on st.ResourceSource = rs.LookupID
left join LookupData qg on st.quoteGroupID = qg.LookupID
left join LookupData man on st.ManufacureID = man.LookupID
left join LookupData bg on stty.TempID = bg.LookupID
GO