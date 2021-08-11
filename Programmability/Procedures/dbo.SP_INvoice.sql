SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure  [dbo].[SP_INvoice]
 @DocID int
 
 as
 
Declare @CommentsBelow as bit
Declare @ShowComponents as integer
Declare @HideZeros as bit
Declare @PrintComponentsDQP as Bit
Declare @PrintComponentsDQ as Bit
Declare @PrintComponentsD as Bit

SET @CommentsBelow  = isnull((SELECT Top 1 Selected from crmSetup where variable = 'CommentsBelow'),0)
SET @ShowComponents = isnull((SELECT top 1 Selected  FROM CRMSetup WHERE [Description]  = 'AccPrint' AND Variable = 'PrintComponents' and custValue = (SELECT Top 1 DocType FROM DEBTOR_MASTER where DocID = @DocID)),0)
SET @HideZeros = (SELECT Top 1 isnull(Selected,0) FROM CRMSetup where [Description] =  'AccPrint' AND Variable = 'HideZeroValues')


SET @PrintComponentsDQP = (SELECT Top 1 isnull(Selected,0) FROM CRMSetup where [Description] =  'AccPrint' AND Variable = 'PrintComponentsDQP')
SET @PrintComponentsDQ = (SELECT Top 1 isnull(Selected,0) FROM CRMSetup where [Description] =  'AccPrint' AND Variable = 'PrintComponentsDQ')
SET @PrintComponentsD = (SELECT Top 1 isnull(Selected,0) FROM CRMSetup where [Description] =  'AccPrint' AND Variable = 'PrintComponentsD')



--Put results into a tempory table so Line Numbers can be added
SET ANSI_WARNINGS OFF
SET NoCount ON
SELECT IDENTITY(int, 1,1) AS [Line], *
INTO #Temp
FROM

(
	SELECT 
	LineId, 
	isnull(ESC.EntityStockCode,StockCode) as [Code], 
	isnull(ESC.EntityStockDescription,StockDescription)  as [Description],
	Comments,
	LL.Value as [Container],
	convert(varchar,round((Qty),4))  as [Qty], 
	convert(varchar,round((DN.PriorDocQty),4))  as [PriorDocQty], 
	CASE WHEN @HideZeros = 1 AND (CostPriceEx / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber(CostPriceEx / isnull(DM.ROE,1)) END as [Cost Price],
	CASE WHEN @HideZeros = 1 AND (PriceEx / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber(PriceEx / isnull(DM.ROE,1)) END as [Price Ex. VAT],
	CASE WHEN @HideZeros = 1 AND ((PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100)  * Tax/100 ) = 0 THEN '' ELSE dbo.fnFormatNumber( (PriceEx / isnull(DM.ROE,1)) * ((100 - isnull(DiscPerc,0)) /100) * (1 + isnull(HandlingFeePerc,0) /100)  * (Tax/100)   ) END as [VAT], 
	CASE WHEN @HideZeros = 1 AND ((PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100) * (1 + Tax/100)  ) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100) * (1 + isnull(HandlingFeePerc,0) /100)  * (1 + Tax/100)  ) END as [Price Incl. VAT],
	CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) ) END as [Total Ex. VAT],
	CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 ) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100) * (1 + isnull(HandlingFeePerc,0) /100) * (Tax/100) ) END as [Total VAT],
	CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) + (Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100)) END as [Total Ex. - Discount],
	CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 + (Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) * ((100- isnull(DiscPerc,0)) /100) *  (1 + isnull(HandlingFeePerc,0) /100)  * (1 + Tax/100) ) END as [Total Incl],
	Convert(varchar,Cast(isnull(discperc,0) as money),1) + '%' as [Discount%],
	convert(varchar,Cast(isnull(DD.HandlingFeePerc,0) as money),1) + '%' as [Handling%],
	CASE WHEN DD.StockID is null THEN '' ELSE convert(varchar,Cast(isnull(DD.Tax,0) as money),1) + '%' END as [VAT%],
	CASE WHEN @HideZeros = 1 AND (PriceEx * (isnull(discperc,0))/100) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx * (isnull(discperc,0))/100)) END as [Discount],
	CASE WHEN @HideZeros = 1 AND ((PriceEx * Qty * (isnull(discperc,0))/100)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx * Qty * (isnull(discperc,0))/100)) END as [Total Discount],
	CASE WHEN @HideZeros = 1 AND isnull(PriceEx,0) = 0 THEN '' ELSE  dbo.fnFormatNumber(PriceEx * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) )  END as [Handling],
	CASE WHEN @HideZeros = 1 AND isnull(PriceEx,0) = 0 THEN '' ELSE  dbo.fnFormatNumber(PriceEx * qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) )  END as [Total Handling],
	CASE WHEN @HideZeros = 1 AND ((PriceEx * Qty * (isnull(WastePerc,0))/100)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx * Qty * (isnull(WastePerc,0))/100)) END as [Wastage],
	isnull(BarCode,'') as [Barcode],
	isnull(SBat.BatchNumber,'') as [Batch],
	isnull(SB.Value,'') as [Sold In],
	1 as [Rank],
	CASE WHEN isnull(DD.Comments,'') = '' THEN isnull(ESC.EntityStockDescription,StockDescription) ELSE DD.Comments END  as [Comments Instead Of Description],
	P.ProjectNum + ' - ' + P.ProjectName As [Project],
	R.StartDate As [Rental Start Date],
	R.EndDate As [Rental End Date],
	DD.GroupName as [Group Name],
	--For IMD Bula only!
	dbo.fnFormatNumber(isnull(DD.MarkupPerc,0)) + '%' as [Markup%],
	--For IMD Bula only!
	dbo.fnFormatNumber(isnull(DD.MarkupPerc,0)/100 * (CostPriceEx * ((100 - isnull(Discperc,0))/100) / isnull(DM.ROE,1)) ) as [Markup Amt],
	LRC.Value as [Report Category]
	,DD.DocID as Docid
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT StockID , BarCode, SoldBy FROM AccStock ) ACC
		ON DD.StockID = ACC.StockID 
	LEFT JOIN (SELECT * FROM Lookup) SB 
		ON ACC.SoldBy = SB.LookupID
	LEFT JOIN (SELECT DocID , ROE, EntityID, ProjectID, PreviousDocID FROM DEBTOR_MASTER ) DM
		ON DD.DocID = DM.DocID 
	LEFT JOIN (SELECT ProjectNum,ProjectName,ProjectID FROM PROJECTS) AS P
		ON P.ProjectID = isnull(DD.ProjectID,DM.ProjectID)
	LEFT JOIN (SELECT * FROM EntityStockCode) ESC
		ON DD.StockID = ESC.StockID AND DM.EntityID = ESC.EntityID
	LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LL 
		ON LL.LinkLookupID = DD.ContainerID
	LEFT JOIN (Select StartDate,EndDate,RentalID from RENTAL) R
		on R.RentalID = DD.RentalLineID
	LEFT JOIN (SELECT StockBatchID, BatchNumber FROM AccStockBatch) SBat
		ON DD.StockBatchID = SBat.StockBatchID
	LEFT JOIN Lookup LRC
		ON DD.ReportCategoryID = LRC.LookupID		
	LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [PriorDocQty],StockBatchID, DD.DocID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted, PreviousDocID FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL) DDM
            ON isnull(DD.ComponentOfLineID,0) = DDM.LineID
            WHERE DM.DocType in ( 'Sales Order', 'Invoice', 'Credit Note')
            Group by StockID, ContainerID,StockBatchID,DD.DocID ) DN
	ON DM.PreviousDocID =  DN.DocID AND DD.StockID = DN.StockID AND DD.ContainerID = DN.ContainerID AND isnull(DD.StockBatchID,0) = isnull(DN.StockBatchID,0)	
	WHERE DD.DocID = @docid
	AND isnull(ComponentOfLineID,0) = 0
	AND (isnull(ComponentOfLineID,0) = @ShowComponents OR @ShowComponents = 1) 
    

UNION ALL
--Components
	SELECT 
	LineId, 
	'-    ' + isnull(ESC.EntityStockCode,StockCode) as [Code], 
	CASE WHEN @PrintComponentsDQ = 1 OR @PrintComponentsD = 1  OR @PrintComponentsDQP = 1 THEN
		'-    ' + isnull(ESC.EntityStockDescription,StockDescription)  
	ELSE
		''
	END AS [Description],
	Comments,
	LL.Value as [Container],
	CASE WHEN @PrintComponentsDQ = 1 OR @PrintComponentsDQP = 1 THEN
		convert(varchar,round((Qty),4))  
	ELSE
		''
	END as [Qty], 
	CASE WHEN @PrintComponentsDQ = 1 OR @PrintComponentsDQP = 1 THEN
		convert(varchar,round((DN.PriorDocQty),4))  
	ELSE
		''
	END as [Qty],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND (CostPriceEx / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber(CostPriceEx / isnull(DM.ROE,1)) END
	ELSE
		''
	END as [Cost Price],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND (PriceEx / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber(PriceEx / isnull(DM.ROE,1)) END
	ELSE
		''
	END as [Price Ex. VAT],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND (PriceEx / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx) / isnull(DM.ROE,1) *Tax/100 ) END
	ELSE
		''
	END as [VAT], 
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((PriceEx) / isnull(DM.ROE,1) *Tax/100 + (PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx) / isnull(DM.ROE,1) *Tax/100 + (PriceEx) / isnull(DM.ROE,1) ) END
	ELSE
		''
	END as [Price Incl. VAT],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) ) END 
	ELSE
		''
	END as [Total Ex. VAT],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 ) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 ) END 
	ELSE
		''
	END as [Total VAT],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) + (Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) + (Qty * PriceEx) / isnull(DM.ROE,1) ) END 
	ELSE
		''
	END as [Total Ex. - Discount],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 + (Qty * PriceEx) / isnull(DM.ROE,1)) = 0 THEN '' ELSE dbo.fnFormatNumber((Qty * PriceEx) / isnull(DM.ROE,1) *Tax/100 + (Qty * PriceEx) / isnull(DM.ROE,1) ) END 
	ELSE
		''
	END as [Total Incl],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		dbo.fnFormatNumber(isnull(discperc,0)) 
	ELSE
		''
	END as [Discount%],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		dbo.fnFormatNumber(isnull(DD.HandlingFeePerc,0)) 
	ELSE
		''
	END as [Handling%],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		''
	ELSE
		''
	END as [VAT%],
	'' as [Unit Discount],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((PriceEx * Qty * (isnull(discperc,0))/100)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx * Qty * (isnull(discperc,0))/100)) END
	ELSE
		''
	END as [Discount],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND (PriceEx *  ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) ) = 0 THEN '' ELSE   dbo.fnFormatNumber(PriceEx * qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) )  END 
	ELSE
		''
	END as [Handling],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND (PriceEx * qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) ) = 0 THEN '' ELSE   dbo.fnFormatNumber(PriceEx * qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100) )  END 
	ELSE
		''
	END as [Total Handling],
	CASE WHEN @PrintComponentsDQP = 1 THEN
		CASE WHEN @HideZeros = 1 AND ((PriceEx * Qty * (isnull(WastePerc,0))/100)) = 0 THEN '' ELSE dbo.fnFormatNumber((PriceEx * Qty * (isnull(WastePerc,0))/100)) END
	ELSE
		''
	END as [Wastage],
	'' as [BarCode],
	'' as [Batch],
	'' as [Sold In],
	1 as [Rank],
	CASE WHEN isnull(DD.Comments,'') = '' THEN isnull(ESC.EntityStockDescription,StockDescription) ELSE DD.Comments END  as [Comments Instead Of Description],
	P.ProjectNum + ' - ' + P.ProjectName As [Project],
	'' As [Rental Start Date],
	'' As [Rental End Date],
	'' as [Group Name],'' as [Markup],'' as [Markup Amt],
	'' as [Report Category]
	,DD.DocID as Docid
	FROM DEBTOR_DETAIL DD
	LEFT JOIN (SELECT DocID , ROE, EntityID, ProjectID, PreviousDocID FROM DEBTOR_MASTER ) DM
	ON DD.DocID = DM.DocID 
        LEFT JOIN (SELECT ProjectNum,ProjectName,ProjectID FROM PROJECTS) AS P
	ON P.ProjectID = isnull(DD.ProjectID,DM.ProjectID)
	LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LL 
		ON LL.LinkLookupID = DD.ContainerID
	LEFT JOIN (SELECT * FROM EntityStockCode) ESC
		ON DD.StockID = ESC.StockID AND DM.EntityID = ESC.EntityID
	LEFT JOIN (SELECT StockID, ContainerID, Sum(DD.Qty * isnull(DDM.Qty,1)) as [PriorDocQty],StockBatchID, DD.DocID FROM DEBTOR_DETAIL DD
            LEFT JOIN (SELECT DOCID, DocType, DateCompleted, PreviousDocID FROM DEBTOR_MASTER where DocStatus <> 'Rejected') DM
            ON DD.DocID = DM.DocID
            LEFT JOIN (SELECT LineID, Qty FROM DEBTOR_DETAIL) DDM
            ON isnull(DD.ComponentOfLineID,0) = DDM.LineID
            WHERE DM.DocType in ( 'Sales Order', 'Invoice', 'Credit Note')
            Group by StockID, ContainerID,StockBatchID,DD.DocID ) DN
	ON DM.PreviousDocID =  DN.DocID AND DD.StockID = DN.StockID AND DD.ContainerID = DN.ContainerID AND isnull(DD.StockBatchID,0) = isnull(DN.StockBatchID,0)	
	WHERE DD.DocID = @docid
	AND isnull(ComponentOfLineID,0) <> 0
	AND (isnull(ComponentOfLineID,0) = @ShowComponents OR @ShowComponents = 1)  
    
    
UNION ALL

 
    SELECT 
    LineId, 
    '' as [Code],
    '-  ' + Comments as [Description],
    '' as [Comments], 
    '' as [Container], 
    '' as [Qty], 
    '' as [PriorDocQty],
    '' as [Cost Price],
    '' as [Price Ex. VAT],
    '' as [VAT],
    '' as [Price Incl. VAT], 
    '' as [Total Ex. VAT],
    '' as [Total VAT],
    '' as [Total Ex. - Discount],
    '' as [Total Incl],
    '' as [Discount%],
    '' as [Handling%],
    '' as [VAT%],
    '' as [Discount],
    '' as [Total Discount],
    '' as [Handling],
    '' as [Total Handling],
    '' as [Wastage],    
    '' as [BarCode],
    '' as [Batch],	
	'' as [Sold In],    
    2 as [Rank],
    CASE WHEN isnull(DD.Comments,'') = '' THEN StockDescription ELSE DD.Comments END  as [Comments Instead Of Description],
    '' as Project,
    '' as [Rental Start Date],
    '' As [Rental End Date],
    '' as [Group Name],
    '' as [Markup],
    '' as [Markup Amt],
    '' as [Report Category]
    ,'' as DocID
    FROM DEBTOR_DETAIL DD
    LEFT JOIN (SELECT DocID , ROE FROM DEBTOR_MASTER ) DM
    ON DD.DocID = DM.DocID 
    WHERE DD.DocID = @docid
    AND @CommentsBelow = 1
    AND ltrim(rtrim(isnull(DD.Comments,''))) <> ''
    AND (isnull(ComponentOfLineID,0) = @ShowComponents OR @ShowComponents = 1) 
    
    ) A
ORDER By Lineid,Rank

Select *  from #Temp T
Left Join 
(
SELECT Top 1
                E.Legalname as [Legal Name],
                Case When isnull(DM.UseEC,0) = 0 then E.Company ELSE EC.Contact END as [Client],
                Case When isnull(DM.UseEC,0) = 0 then E.Company ELSE EC.Contact END as [Client 1],
                isnull(EH.Accountnum,'') as [Holding Account],
                ISNULL(EH.LegalName,'') AS [Holding Company],
                isnull(E.Accountnum,'') as [Company Acc],
                isnull(E.Switchboard,'') as [Telephone]   ,
                isnull(E.Fax,'') as [Fax],
                isnull(E.RefNo,'') as [Order No.],
                ISNULL(EAC.Address1,EACA.Address1) as [address11],
                ISNULL(EAC.Address2,EACA.Address2) as [<address12>],
                ISNULL(EAC.Address3,EACA.Address3) as [<address13>],
                CASE WHEN ISNULL(EAPo.Address1,'') = '' THEN (COALESCE(EAPoNo.Address1 + ', ','') + COALESCE(EAPoNo.Address2 + ', ','') + COALESCE(EAPoNo.Address3 + ', ','') + COALESCE(EAPoNo.City + ', ','') + COALESCE(EAPoNo.Code + ', ','') + COALESCE(EAPoNo.Region + '','')) ELSE (COALESCE(EAPo.Address1 + ', ','') + COALESCE(EAPo.Address2 + ', ','') + COALESCE(EAPo.Address3 + ', ','') + COALESCE(EAPo.City + ', ','') + COALESCE(EAPo.Code + ', ','') + COALESCE(EAPo.Region + '','')) END as [<postaladdress>],
                CASE WHEN ISNULL(EACA.Address1,'') = '' THEN (COALESCE(EAC.Address1 + ', ','') + COALESCE(EAC.Address2 + ', ','') + COALESCE(EAC.Address3 + ', ','') + COALESCE(EAC.City + ', ','') + COALESCE(EAC.Code + ', ','') + COALESCE(EAC.Region + '','')) ELSE (COALESCE(EACA.Address1 + ', ','') + COALESCE(EACA.Address2 + ', ','') + COALESCE(EACA.Address3 + ', ','') + COALESCE(EACA.City + ', ','') + COALESCE(EACA.Code + ', ','') + COALESCE(EACA.Region + '','')) END as [<physicaladdress>],
                ISNULL(ISNULL(ISNULL(EACA.Address1,EAPo.Address1),IsNull(EAC.Address1,EAPoNo.Address1)),'') as [<address1>],
                ISNULL(ISNULL(ISNULL(EACA.Address2,EAPo.Address2),IsNull(EAC.Address2,EAPoNo.Address2)),'') as [<address2>],
                ISNULL(ISNULL(ISNULL(EACA.Address3,EAPo.Address3),IsNull(EAC.Address3,EAPoNo.Address3)),'') as [<address3>],
                ISNULL(ISNULL(ISNULL(EACA.Region,EAPo.Region),IsNull(EAC.Region,EAPoNo.Region)),'') as [<region>],
                ISNULL(ISNULL(ISNULL(EACA.Code,EAPo.Code),IsNull(EAC.Code,EAPoNo.Code)),'') as [<address4>],
                ISNULL(ISNULL(ISNULL(EACA.city,EAPo.city),IsNull(EAC.City,EAPoNo.City)),'') as [<address5>],
                case ISNULL(DM.Delivery,0) when 0 then 'For collection' ELSE ISNULL(DM.Address,'') END as [<Daddress1>],
                ISNULL(DM.City,'') as [<Daddress2>],
                ISNULL(DM.Code,'') as [<Daddress3>],
                ISNULL(DM.region,'') as [<Daddress4>],
                ISNULL(DM.Country,'') as [<Daddress5>],
                isnull(E.compregnum,'') as [<cregno>],
                isnull(E.VATnum,'') as [<cvat>],
                CASE WHEN isnull(EA.Address1,'') <> '' THEN isnull(EA.Address1,'') + Char(13) ELSE '' END +
                CASE WHEN isnull(EA.Address2,'') <> '' THEN isnull(EA.Address2,'') + Char(13) ELSE '' END +
                CASE WHEN isnull(EA.Address3,'') <> '' THEN isnull(EA.Address3,'') + Char(13) ELSE '' END +
                CASE WHEN isnull(EA.City,'') <> '' THEN isnull(EA.City,'') + Char(13) ELSE '' END +
                CASE WHEN isnull(EA.Country,'') <> '' THEN isnull(EA.Country,'') + Char(13) ELSE '' END +
                CASE WHEN isnull(EA.Code,'') <> '' THEN isnull(EA.Code,'') ELSE '' END as [<address>],
                --ISNULL(u.[Consultant],'') as [<consultant>],
                ISNULL(u.[Consultant],'') as [<consultant>],
                isnull(ET.TaxTypeName,'') as [<TaxType>],
                --ISNULL(u.staffmail,'') as[<Semail>],
                ISNULL(u.staffmail,'') as[<semail>],
                ISNULL(u.staffTel,'') as [<Stel>],
                ISNULL(u.staffFax,'') as [<Sfax>],
                ISNULL(u.staffcell,'') as [<salesrepcell>],
                ISNULL(u.staffext,'') as [<ext>],
                ISNULL(u.staffext,'') as [<sext>],
                ISNULL(DM.ClientPo,'') as [<refno>],
                ISNULL(DM.ClientPo,'') as [<refno1>],
                ISNULL(DM.descr,'') as [<description>],
                Case when isnull(DM.UseEC,0) = 0 then isnull(E.AccountNum, E.EntityID) ELSE isnull(EC.Accountnum, EC.EntitycontactID) END as [<accounts>],
                Case when isnull(DM.UseEC,0) = 0 then isnull(E.AccountNum, E.EntityID) ELSE isnull(EC.Accountnum, EC.EntitycontactID) END as [<account>],
                E.VatNum as [<clientvat>],
                E.CompRegNum as [<clientreg>],
                ISNULL(Case when Att.Entitycontactid is not null then Att.[Attention] ELSE
                Case when ECP.Entitycontactid is not null then ECP.[ProjContact] ELSE 
                                  Case when isnull(DM.UseEC,0) = 0 then AEC.[AccountContact] ELSE EC.Contact END
                END
                END,'') as [<contact1>],
                ISNULL(Att.Cell,'') as [<Cell>],
                ISNULL(Att.Fax,'') as [<attfax>],
                ISNULL(Case when Att.Entitycontactid is not null then Att.[Attention] ELSE
                Case when ECP.Entitycontactid is not null then ECP.[ProjContact] ELSE 
                                  Case when isnull(DM.UseEC,0) = 0 then AEC.[AccountContact] ELSE EC.Contact END
                END
                END,'') as [<contact>],
                ISNULL(P.ProjectNum,P.ProjectID) as [<projectno>],
                ISNULL(P.ProjectName,'') as [<projectname>],
                ISNULL(P.ProjectNum,'') as [<projectcode>],
                ISNULL(LBU.Value,'') as [<jobdepartment>],
                ----convert(varchar,isnull(DM.DateCompleted, getdate()),103) as [<docdate>],
                convert(varchar,isnull(DM.DateCompleted, getdate()),103) as [<docdate>],
                CONVERT(varchar,isnull(DM.DueDate, getdate()),103) as [<duedate>],
                IsNull(EA.Address1,'') as [<poaddress1>],
                IsNull(EA.Address2,'') as  [<poaddress2>],
                IsNull(EA.Address3,'') as  [<poaddress3>],
                IsNull(EA.City,'') as  [<pocity>],
                IsNull(EA.Region,'') as [<poprovince>],
                IsNull(EA.Code,'') as [<pocode>],
                Isnull(ACT.TaxTypeName,'') as [<exempt>],
                --CASE WHEN DM.Doctype = 'Invoice' and DocStatus = 'Open' THEN 'PROFORMA INVOICE' WHEN DM.Doctype = 'Invoice' and DocStatus <> 'Open' AND DM.TAX = 0 THEN 'INVOICE' WHEN DM.Doctype = 'Invoice' and DocStatus <> 'Open' AND DM.TAX <> 0 THEN 'TAX INVOICE' WHEN DM.Doctype = 'Credit Note' AND DM.TAX <> 0 THEN 'TAX CREDIT NOTE' ELSE upper(DM.DocType) END as [<doctype>],
                CASE WHEN DM.Doctype = 'Invoice' and DocStatus = 'Open' THEN 'PROFORMA INVOICE' WHEN DM.Doctype = 'Invoice' and DocStatus <> 'Open' AND DM.TAX = 0 THEN 'INVOICE' WHEN DM.Doctype = 'Invoice' and DocStatus <> 'Open' AND DM.TAX <> 0 THEN 'TAX INVOICE' WHEN DM.Doctype = 'Credit Note' AND DM.TAX <> 0 THEN 'TAX CREDIT NOTE' ELSE upper(DM.DocType) END as [<doctype>],
                isnull(DS.Prefix,'') + ' ' + isnull(POP.DocPrefix,'') + convert(varchar,DM.DocNo) as [<docno>],
                DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalEx / isnull(DM.ROE,1)) as [<totalex>],
                DM.Currency + ' ' + dbo.fnFormatNumber(((DD.TotalEx / isnull(DM.ROE,1))-(DD.Discount / isnull(DM.ROE,1)))) as [<totalexcl>],
                DM.Currency + ' ' + dbo.fnFormatNumber((DD.Discount / isnull(DM.ROE,1))) as [<discount>],
				DM.Currency + ' ' + dbo.fnFormatNumber(( DD.Handling / DM.ROE)) as [<handling>],
                --DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalIncl / isnull(DM.ROE,1)) as [<totalincl>],
                DM.Currency + ' ' + dbo.fnFormatNumber(DD.TotalIncl / isnull(DM.ROE,1)) as [<totalincl>],
                DM.Currency + ' ' + dbo.fnFormatNumber(((DD.TotalIncl  - (DD.TotalEx - DD.Discount + isnull(DD.Handling,0)) )  / isnull(DM.ROE,1) )) as [<totalvat>], 
                DM.Currency + ' ' + dbo.fnFormatNumber((DDP.TotalEx / isnull(DM.ROE,1))) as [<prevtotalex>],
                DM.Currency + ' ' + dbo.fnFormatNumber(((DDP.TotalEx / isnull(DM.ROE,1))-(DDP.Discount / isnull(DM.ROE,1)) )) as [<prevtotalexcl>],
                DM.Currency + ' ' + dbo.fnFormatNumber((DDP.Discount / isnull(DM.ROE,1))) as [<prevdiscount>],
                DM.Currency + ' ' + dbo.fnFormatNumber((DDP.TotalIncl / isnull(DM.ROE,1) )) as [<prevtotalincl>],
                --DM.Currency + ' ' + dbo.fnFormatNumber((DDP.TotalIncl / isnull(DM.ROE,1) )) as [<prevtotalincl>],
                DM.Currency + ' ' + dbo.fnFormatNumber(((DDP.TotalIncl  - (DDP.TotalEx - DDP.Discount  + isnull(DDP.Handling,0)))  / isnull(DM.ROE,1) )) as [<prevtotalvat>], 
                ISNULL(DM.Currency,'') + ' ' + dbo.fnFormatNumber(((DDP.TotalEx / ISNULL(DM.ROE,1)) - (DDP.Discount / DM.ROE) )) as [<prevtotalexdisc>],
                ISNULL(DS.CoRegNo,'') as [<compreg>],
                ISNULL(DS.VatRegNo,'') as [<vatno>],
                isnull(DS.ContactDetails,'')as [<companycontact>],
                isnull(DS.Emails,'')as [<companymail>],
                isnull(DS.Telephone     ,'')as [<companytel>],
                isnull(DS.Faxno,'')as [<companyfax>],
                ISNULL(DM.memo,'') as [<notes>],
                ISNULL(DS.Terms,'') as [<terms>],
                ISNULL(DS.Banking,'') as [<banking>],
                ISNULL(DS.Footer,'') as [<footer>],
                ISNULL(Case when isnull(DM.UseEC,0) = 0 then 
                                (SELECT Top 1 isnull(firstname,'') + ' ' + isnull(surname,'') from EntityContact where entitycontactid = (SELECT Top 1 agnetID FROM EntityContact where entitycontactID = E.InvoiceTo))
                ELSE
                                (SELECT Top 1 isnull(firstname,'') + ' ' + isnull(surname,'') from EntityContact where entitycontactid = Ec.agnetID)
                END,'') as [<agent>],
                isnull(DR.RuleName, 'Standard') as [<documentrule>],
                --ISNULL(DV.Division,'') as [<division>],
                ISNULL(DV.Division,'') as [<division>],
                ISNULL(Att.Phone1,'') as [<phone>],
                ISNULL(LPT.value,'') as [<paymentterms>],
                ISNULL(MDS.Serialno,'') as [<serial>],
                ISNULL(MDS.Licenceno,'')   as [<Licence>],
                ISNULL(MDS.CDNo,'') as [<CDNO>],
                ISNULL(MDS.CostCentre,'') as [<cost>],
                ISNULL(MDS.Valuesettings,'') as [<value>], 
                ISNULL(MDS.TownDie,'') as [<Towndie>],
                ISNULL(LJ.VAlue,'') as [<model>],
                isnull(DS.URL,'') as [<URL>],
                isnull(DS.URL,'') as [<web>],
                convert(varchar,getdate(),106) as [<todays>],
                CASE (DD.TotalIncl  - (DD.TotalEx - DD.Discount  + isnull(DD.Handling,0)))  / isnull(DM.ROE,1) WHEN 0
                THEN '0.00 @ 0%'
                ELSE DM.Currency + ' ' + dbo.fnFormatNumber((DD.TotalIncl  - (DD.TotalEx - DD.Discount  + isnull(DD.Handling,0)))  / isnull(DM.ROE,1) ) + ' @ ' + dbo.fnFormatNumber(DM.Tax)
                END as [<vatsummary>],
                ISNULL(DMP.DocType + ' ' + isnull(DS.Prefix,'') + ' '  + isnull(PPOP.DocPrefix,'') + convert(varchar,DMP.DocNo),'') as [<prevdocno>],
                convert(varchar,getdate(),103) as [<todaydate>],
                ISNULL(DM.Currency,'R') as [<currency>],
                'n/a' as [<deliverydate>],
                ISNULL(Att.Email,'') as [<email>],
                ISNULL(DMP.docno,'') as [<prevdocno2>],
                isnull(DR.RuleName,'Standard') as [<docrule>],
                isnull(DR.ReduceByPerc,100) as [<drp>],
                ISNULL(DA.Address1,'') AS [<coaddr1>],
                ISNULL(DA.Address2,'') AS [<coaddr2>],
		ISNULL(DA.Address3,'') AS [<coaddr3>],
                ISNULL(DA.Code,'') as [<coaddrcode>],
                ISNULL(DA.City,'') as [<coaddrregion>],
                ISNULL(E.VendorNumber,'') As [<vendornumber>],
                ISNULL(LOther1.Value,'') As [<other1>],
                ISNULL(LOther2.Value,'') As [<other2>],
                ISNULL(LOther3.Value,'') As [<other3>],
                ISNULL(DM.other4,'') As [<other4>],
                ISNULL(DM.other5,'') As [<other5>],
                ISNULL(DM.other6,'') As [<other6>],
                LP.Value as [<pmttype>],
                DM.DocID
                ,DS.ProductImage as [Logo]
FROM DEBTOR_MASTER DM
LEFT JOIN ( SELECT Sum(PriceEx * qty) as [TotalEx], SUM(QTY)  as [TotalQty],
            sum(PriceEx * Qty * ((isnull(discperc,0))/100)) as [Discount], 
            sum(PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * (isnull(HandlingFeePerc,0)/100) ) as [Handling], 
            Sum(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (TAX /100 + 1)) as [TotalIncl],
            DocID
            FROM DEBTOR_DETAIL
            WHERE isnull(ComponentOfLineID,0) = 0 
            Group By DocID) DD
    ON DM.DocID = DD.DocID            
LEFT JOIN ( SELECT Sum(PriceEx * qty) as [TotalEx], SUM(QTY)  as [TotalQty],
            sum(PriceEx * Qty * ((isnull(discperc,0))/100)) as [Discount], 
            sum(PriceEx * Qty * ((100 - isnull(discperc,0)) /100) * (isnull(HandlingFeePerc,0)/100) ) as [Handling], 
            Sum(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100)  * (TAX /100 + 1)) as [TotalIncl],
            DocID
            FROM DEBTOR_DETAIL
            WHERE isnull(ComponentOfLineID,0) = 0 
            Group By DocID) DDP
    ON DM.PreviousDocID = DDP.DocID   
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [Attention], Accountnum, AgnetID, phone1, cell, Email, Fax FROM EntityContact) Att
                ON DM.AttentionOf = Att.EntityContactID 
LEFT JOIN (SELECT EntityID, Company, LegalName, VATNum, AccountNum, InvoiceTo, CompRegNum, AlternateCompanyID, PaymentTerms, Switchboard, Fax, VendorNumber,RefNo,taxtypeid From Entity) E
                ON DM.Entityid = E.EntityID and isnull(DM.UseEC,0) = 0
LEFT JOIN Lookup LPT 
                ON E.PaymentTerms = LPT.LookupID
LEFT JOIN ( SELECT EntityID, Company, LegalName, VATNum, AccountNum, InvoiceTo, CompRegNum, AlternateCompanyID From Entity) EH
                ON E.AlternateCompanyID = EH.EntityID and isnull(DM.UseEC,0) = 0
LEFT JOIN ( Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [Contact], Accountnum, AgnetID, Phone1, Fax, Email FROM EntityContact) EC
                ON DM.Entityid = Ec.EntityContactID and isnull(DM.UseEC,0) = 1
LEFT JOIN ( Select Entitycontactid, isnull(firstname,'') + ' ' + isnull(surname,'') as [AccountContact], Accountnum, phone1 FROM EntityContact) AEC
                ON isnull(EH.InvoiceTo,E.InvoiceTo) = AEc.EntityContactID 
LEFT JOIN (SELECT ProjectID, EntityContactID, ProjectName, ProjectNum, JobDepartmentID FROM Projects) P
                ON DM.ProjectID = P.ProjectID
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LBU
				ON P.JobDepartmentID = LBU.LookupID
LEFT JOIN (Select Entitycontactid, isnull(firstname,'') +  ' '+ isnull(surname,'') as [ProjContact] FROM EntityContact) ECP
                ON P.EntityContactID  = ECP.EntityContactID 
LEFT JOIN (SELECT U.UserID, isnull(u.firstname,'')+ ' ' + isnull(u.surname,'') as [Consultant], 
                                                u.StaffID, isnull(s.Tel,'') as [StaffTel], Isnull(s.Fax,'') as [stafffax], 
                                                Isnull(s.Email,'') as [staffmail], isnull(s.cell,'') as [staffcell], isnull(s.Ext,'') as [staffext]
                                                From users u
                                                Left Join Staff s
                                                on u.StaffID = s.StaffID
                                                ) u
                ON DM.SalesRepID = u.userid
LEFT JOIN (SELECT * FROM AccDocumentSetup) DS
                ON DM.DivisionID = DS.DivisionID
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%') EA
                ON  E.EntityID = EA.Entityid
LEFT JOIN (SELECT * FROM AccDocRules) DR
                ON DM.RuleID = DR.DocRulesID
LEFT JOIN (SELECT lookupID,Value as Division FROM Lookup) DV 
                ON DV.LookupID = DM.DivisionID
Left Join ( SELECT * FROM DivisionAddress) DA 
                ON DM.DivisionID = DA.DivisionID   
Left Join Machinedetails MDS 
                on MDS.EntityID = E.EntityID
Left Join LinkLookup LJ  
                on MDS.ModelTypeID= LJ.LinkLookupID
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%' AND IsDefault = 1) EAPo
    ON E.Entityid = EAPo.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%' AND IsDefault = 1) EACA
    ON E.Entityid = EACA.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%physical%') EAC
    ON E.Entityid = EAC.Entityid
LEFT JOIN ( SELECT * FROM EntityAddress where addresstype like '%postal%') EAPoNo
                ON E.Entityid = EAPoNo.Entityid    
Left Join (select * from Entityaddress where Addresstype like '%Delivery Address%')EAP 
                ON E.EntityID = EAP.Entityid
LEFT JOIN (SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER) DMP
                ON DM.PreviousDocID = DMP.DocID
Left Join AccTaxType ACT 
                on ACT.TaxTypeID=DM.TaxTypeID
LEFT JOIN (SELECT * FROM AccPrintoutPrefix) POP
                ON  CASE WHEN DM.DocType = 'Invoice' and DM.DocStatus <> 'Completed' THEN 'Proforma Invoice' ELSE DM.DocType END = Pop.DocType
LEFT JOIN (SELECT * FROM AccPrintoutPrefix) PPOP
                ON DMP.DocType = PPOP.Doctype
LEFT JOIN (SELECT LookupID, Value FROM Lookup)LOther1 
                ON LOther1.LookupID = DM.other1
LEFT JOIN (SELECT LookupID, Value FROM Lookup)LOther2 
                ON LOther2.LookupID = DM.other2
LEFT JOIN (SELECT LookupID, Value FROM Lookup)LOther3 
                ON LOther3.LookupID = DM.other3
LEFT JOIN (SELECT LookupID, Value FROM Lookup) LP
                ON DM.PaymentTypeID =  LP.LookupID
Left join AccTaxType ET on ET.TaxTypeID=E.TaxTypeID
WHERE DM.DocID = @DocID--{docid}
) P on P.DocID=T.DocID


DROP TABLE #Temp
SET NoCount OFF




--
GO