SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_Sales_Gross] 
(
@UserID bigint, @DateFrom datetime, @DateTo datetime, 
@FilterDivsionIDs varchar(8000) = '',
@FilterContainerIDs varchar(8000)  = '',
@FilterStockCode varchar(8000) ='',
@FilterStockDescription varchar(8000) ='',
@FilterStockTypeIDs varchar(8000) ='',
@FilterStockSubTypeIDs varchar(8000) ='',
@FilterSalesRepIDs varchar(8000) ='',
@FilterSalesConsIDs varchar(8000) ='',
@FilterReportCatgoryIDs varchar(8000) ='', 
@FilterBusinessUnitIDs varchar(8000) = '', 
@FilterPriceCategoryIDs varchar (8000) = '',
@FilterProject varchar(8000) = '',
@FilterClient varchar(8000) = '',
@GrossSalesValue VARCHAR(1) = '',
@AccountNum VARCHAR(8000) = '',
@PriceListID VARCHAR(8000) = '',
@EntityTypeID VARCHAR(8000) = '',
@ClientType VARCHAR(8000) = '',
@ClientSubType VARCHAR(8000) = '',
@ClientCategory VARCHAR(8000) = '',
@ClientPhysicalAddress VARCHAR(8000) = ''
)
AS


--Created by		:	Hal Fynn
--Created date		:	2019/07/24 17:12
--Last modified by	:	FRED
--Last modified		:	2022/01/31 09:59
--Comments			:	Matched SP to Normal Sales SP, just keeping Gross Calc different.
 

SET NOCOUNT ON 
SET ANSI_WARNINGS OFF

IF OBJECT_ID('tempdb..#TempSales') IS NOT NULL
DROP TABLE #TempSales

CREATE TABLE #TempSales 
(
DocID Bigint,
LineID Bigint, 
EntityID Int,
SupplierID Int,
Ref varchar(255),
DocType varchar(1000),
DocNo int,
DateCompleted datetime,
DivisionID bigint,
StockID bigint,
StockCode varchar (4000),
StockDescription varchar(4000),
IsTangible bit,
Currency varchar(10),
ROE float,
Qty money,
EstCost money,
ActualCost money,
Discount money,
Handling money, 
TotalExVat money,
TotalVat money, 
TotalInclVat money,
JournalID int,
ProjectID int,
ReportCategoryID bigint, 
JobDepartmentID bigint, 
AssetID bigint,
SalesRepID int,
SalesConsID int,
StockTypeID int,
StockSubTypeID int,
PriceCategoryID int
)

INSERT INTO #TempSales 
SELECT * FROM (
		--Income and Revenue:
		SELECT 
		DD.DocID,
		DD.LineID,
		DM.Entityid,
		DD.SupplierID,
		DM.ClientPO as [Ref], 
		DM.DocType,
		DM.DocNo,
		DM.DateCompleted,
		CASE WHEN isnull(DD.DivisionID,0) = 0 THEN DM.DivisionID ELSE DD.DivisionID END as [DivisionID], 
		DD.StockID,
		ISNULL(STK.StockCode,GL.GLCode) as [StockCode],
		ISNULL(STK.StockDescription,GLV.Value) as [StockDescription],
		STK.IsTangible ,
		DM.Currency, DM.ROE,
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * DD.Qty as [Qty],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (ISNULL(CostPriceEx, 0) * qty) AS [EstCost],
		0 as [AcutalCost],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (- PriceEx * Qty * (( isnull(discperc,0))/100)) as [Discount],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(DiscPerc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100)) AS [Handling],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1))  as [TotalExVAT],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100)) AS [TotalVAT],
		CASE WHEN DocType = 'Credit Note' THEN -1 ELSE 1 END * (PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(HandlingFeePerc, 0) / 100 + 1) * (ISNULL(DD.Tax, 0) / 100 + 1)) AS [TotalInclVAT],
		STK.JournalID, 
		isnull(DD.ProjectID,DM.ProjectID) as [ProjectID], 
		DD.ReportCategoryID,
		DD.JobDepartmentID, 
		DD.AssetID,
		DM.SalesRepID,
		E.SalesConsID,
		STK.StockType,
		STK.SubTypeID,
		DD.PriceCategoryID 
		FROM DEBTOR_DETAIL DD
		LEFT JOIN (SELECT DocID,DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,ClientPO,Memo, Currency, ProjectID,SalesRepID FROM DEBTOR_MASTER) DM
		ON DD.DocID = DM.DocID
		LEFT JOIN (SELECT StockID, JournalID,IsTangible,BalanceSheetOnly,StockType, SubTypeID, SoldBy, StockCode, StockDescription  FROM AccStock) STK
		ON DD.Stockid = STK.StockID
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON DD.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT EntityID, SalesConsID, Company, accountnum, PriceListID, EntityTypeID, EntityCategoryID, entitysubtypeid  FROM entity) E
		ON DM.EntityID = E.EntityID 
		LEFT JOIN (SELECT UserID, StaffID FROM USers) USR
		ON DM.SalesRepID = USR.UserID 
		Left Join AccGLCode GL
		ON DD.StockCode = CONVERT(varchar,GL.GLCode)
		Left Join Lookup GLV
		ON GL.GLCategoryID = GLV.LookupID
		LEFT JOIN (SELECT EntityID,   max(isnull(Address1, '')) + ',' + max(isnull(Address2, '')) + ',' + max(isnull(Address3, '')) + ',' + max(isnull(Address4, '')) + ',' + max(isnull(City, '')) + ',' +  max(isnull(Region,''))  + ',' +  max(isnull(Country, '')) AS PhysicalAddress FROM EntityAddress GROUP BY EntityID) PA ON PA.EntityID = E.EntityID 
		LEFT JOIN (SELECT distinct l.lookupid, Value FROM Lookup l WHERE class like 'type') AS [tt] ON [tt].lookupid = E.EntityTypeID
		LEFT JOIN linklookup AS llup ON llup.linkedto = [tt].lookupid  AND E.entitysubtypeid = llup.Linkedto
		LEFT JOIN (SELECT distinct l.lookupid , Value FROM Lookup l WHERE class like 'category') AS [cat]  ON [cat].lookupid = E.EntityCategoryID
		WHERE DM.DocType in ('Invoice', 'Credit Note') AND DocStatus in ('Completed','Accepted')
		AND isnull(DD.ComponentOfLineID,0) = 0
		AND isnull(DD.StockID,0) <> 0
		AND Charindex( ',' + convert(varchar,isnull(DD.DivisionID,DM.DivisionID )) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
		AND (Charindex( ',' + convert(varchar,isnull(DD.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )
		AND (DD.StockCode like '%' + @FilterStockCode + '%'  )
		AND (DD.StockDescription  like '%' + @FilterStockDescription + '%'  )
		AND (Charindex( ',' + convert(varchar,isnull(stk.StockType,0 )) +',' , ',' + @FilterStockTypeIDs + ','  ) > 0 OR isnull(@FilterStockTypeIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(stk.SubTypeID,0 )) +',' , ',' + @FilterStockSubTypeIDs + ','  ) > 0 OR isnull(@FilterStockSubTypeIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(USR.StaffID ,0 )) +',' , ',' + @FilterSalesRepIDs + ','  ) > 0 OR isnull(@FilterSalesRepIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(E.SalesConsID  ,0 )) +',' , ',' + @FilterSalesConsIDs + ','  ) > 0 OR isnull(@FilterSalesConsIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(DD.ReportCategoryID   ,0 )) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 OR isnull(@FilterReportCatgoryIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(DD.JobDepartmentID    ,0 )) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR isnull(@FilterBusinessUnitIDs,'') = '' )
		AND (isnull(E.accountnum,'') + ' ' + isnull(E.Company,'') like '%' + @FilterClient   + '%')
		AND (Charindex( ',' + convert(varchar,isnull(e.accountnum   ,0 )) +',' , ',' + @AccountNum + ','  ) > 0 OR isnull(@AccountNum,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(e.PriceListID   ,0 )) +',' , ',' + @PriceListID + ','  ) > 0 OR isnull(@PriceListID,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(e.EntityTypeID   ,0 )) +',' , ',' + @EntityTypeID + ','  ) > 0 OR isnull(@EntityTypeID,'') = '' )
		AND Charindex(',' + @ClientPhysicalAddress, ',' + Isnull(PA.PhysicalAddress, '') + ',') > 0
		AND Charindex(',' + @ClientType, ',' + convert(varchar,Isnull([tt].lookupid, '')) + ',') > 0
		AND Charindex(',' + @ClientSubType, ',' + convert(varchar,Isnull(llup.Linklookupid, '')) + ',') > 0
		AND Charindex(',' + @ClientCategory, ',' + convert(varchar,Isnull([cat].lookupid, '')) + ',') > 0


  		UNION ALL

		--Actual Cost Of Sales
		SELECT 
		isnull(DMPrev3.DocID, isnull(DMPrev2.DocID, isnull(DMPrev1.DocID, SC.DocID))) as [DocID],
		SC.LineID,
		DM.Entityid,
		DD.SupplierID,
	    isnull(DMPrev3.ClientPO, isnull(DMPrev2.ClientPO, isnull(DMPrev1.ClientPO, DM.ClientPO))) as [Ref], 
		isnull(DMPrev3.DocType, isnull(DMPrev2.DocType, isnull(DMPrev1.DocType, DM.DocType))) ,
		isnull(DMPrev3.docno, isnull(DMPrev2.DocNo, isnull(DMPrev1.DocNo, DM.DocNo)))  AS [DocNo],
		isnull(DMPrev3.DateCompleted, isnull(DMPrev2.DateCompleted, isnull(DMPrev1.DateCompleted, DM.DateCompleted))) as[Datecompleted],
		SC.DivisionID ,
		SC.StockID,
		STK.StockCode,
		STK.StockDescription,
		1 as [IsTangible],
		DM.Currency, 
		DM.ROE,
		0 as [Qty],
		0 AS [EstCost],
		CASE WHEN Qty > 0 THEN
			-LastUnitPrice * qty
		ELSE
			SCV.CalculatedCost 
		END as [AcutalCost],
		0 as [Discount],
		0 AS [Handling],
		0  as [TotalExVAT],
		0 AS [TotalVAT],
		0 AS [TotalInclVAT],
		STK.JournalID, 
		SC.ProjectID, 
		SC.ReportCategoryID,
		SC.JobDepartmentID, 
		DD.AssetID,
		DM.SalesRepID,
		E.SalesConsID,
		STK.StockType,
		STK.SubTypeID,
		DD.PriceCategoryID
		FROM AccStockControl SC
		LEFT JOIN (SELECT * FROM AccStockControlValuation) SCV
		ON SC.StockControlID = SCV.StockControlID
		LEFT JOIN (SELECT DocID, DocNo, DocType, DocStatus, DateCompleted, UseEC,Entityid,DivisionID,ROE,clientpo, Memo, Currency,SalesRepID, PreviousDocID  FROM DEBTOR_MASTER) DM
		ON SC.DocID = DM.DocID AND SC.DocType = DM.DocType 
		LEFT JOIN (SELECT DocID, PreviousDocID, DocNo, DocType, ClientPO, DateCompleted FROM DEBTOR_MASTER  WHERE docType = 'Invoice' ) DMPrev1
		ON (isnull(DM.PreviousDocID,0) = isnull(DMPrev1.docid,-1)) 
		LEFT JOIN (SELECT  DocID, PreviousDocID, DocNo, DocType, ClientPO, DateCompleted FROM DEBTOR_MASTER  WHERE docType = 'Invoice'  AND isnull(PreviousDocID,0) <> 0) DMPrev2
		ON DM.DocID = DMPrev2.PreviousDocID
		LEFT JOIN (SELECT  DocID, PreviousDocID, DocNo, DocType, ClientPO, DateCompleted FROM DEBTOR_MASTER  WHERE docType = 'Invoice' AND isnull(PreviousDocID,0) <> 0  ) DMPrev3
		ON (isnull(DM.PreviousDocID,0) = isnull(DMPrev3.PreviousDocID,-1))			
		LEFT JOIN (SELECT DocID, LineID, AssetID,SupplierID, PriceCategoryID  FROM DEBTOR_DETAIL) DD
		ON Sc.DocID = DD.DocID AND SC.LineID = DD.LineID  
		LEFT JOIN (SELECT StockID, JournalID,StockCode, StockDescription,StockType,SubTypeID FROM AccStock) STK
		ON SC.Stockid = STK.StockID
		LEFT JOIN (SELECT distinct GLCategoryID, GLType, DivisionID  FROM AccGLCode where GLType= 'COST OF SALES' ) GLCC
		ON STK.JournalID = GLCC.GLCategoryID AND (SC.DivisionID = GLCC.DivisionID OR GLCC.DivisionID = 0 )
		LEFT JOIN (SELECT * FROM Lookup WHERE Class ='GLReportCategory') RC
		ON SC.ReportCategoryID = RC.LookupID
		LEFT JOIN (SELECT EntityID, SalesConsID, Company, accountnum, PriceListID, EntityTypeID, EntityCategoryID, entitysubtypeid FROM entity) E
		ON DM.EntityID = E.EntityID 
		LEFT JOIN (SELECT UserID, StaffID FROM USers) USR
		ON DM.SalesRepID = USR.UserID 
		LEFT JOIN (SELECT EntityID,   max(isnull(Address1, '')) + ',' + max(isnull(Address2, '')) + ',' + max(isnull(Address3, '')) + ',' + max(isnull(Address4, '')) + ',' + max(isnull(City, '')) + ',' +  max(isnull(Region,''))  + ',' +  max(isnull(Country, '')) AS PhysicalAddress FROM EntityAddress GROUP BY EntityID) PA ON PA.EntityID = E.EntityID 
		LEFT JOIN (SELECT distinct l.lookupid, Value FROM Lookup l WHERE class like 'type') AS [tt] ON [tt].lookupid = E.EntityTypeID
		LEFT JOIN linklookup AS llup ON llup.linkedto = [tt].lookupid  AND E.entitysubtypeid = llup.Linkedto
		LEFT JOIN (SELECT distinct l.lookupid , Value FROM Lookup l WHERE class like 'category') AS [cat]  ON [cat].lookupid = E.EntityCategoryID
		WHERE SC.DocType in ('Dispatch Note', 'Invoice', 'Credit Note')
		AND Charindex( ',' + convert(varchar,isnull(SCV.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
		AND (Charindex( ',' + convert(varchar,isnull(SCV.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )
		AND (STK.StockCode like '%' + @FilterStockCode + '%'  )
		AND (STK.StockDescription  like '%' + @FilterStockDescription + '%'  )
		AND (Charindex( ',' + convert(varchar,isnull(stk.StockType,0 )) +',' , ',' + @FilterStockTypeIDs + ','  ) > 0 OR isnull(@FilterStockTypeIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(stk.SubTypeID,0 )) +',' , ',' + @FilterStockSubTypeIDs + ','  ) > 0 OR isnull(@FilterStockSubTypeIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(USR.StaffID ,0 )) +',' , ',' + @FilterSalesRepIDs + ','  ) > 0 OR isnull(@FilterSalesRepIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(E.SalesConsID  ,0 )) +',' , ',' + @FilterSalesConsIDs + ','  ) > 0 OR isnull(@FilterSalesConsIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(SC.ReportCategoryID   ,0 )) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 OR isnull(@FilterReportCatgoryIDs,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(SC.JobDepartmentID    ,0 )) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR isnull(@FilterBusinessUnitIDs,'') = '' )
		AND (isnull(E.accountnum,'') + ' ' + isnull(E.Company,'') like '%' + @FilterClient   + '%')
		AND (Charindex( ',' + convert(varchar,isnull(e.accountnum   ,0 )) +',' , ',' + @AccountNum + ','  ) > 0 OR isnull(@AccountNum,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(e.PriceListID   ,0 )) +',' , ',' + @PriceListID + ','  ) > 0 OR isnull(@PriceListID,'') = '' )
		AND (Charindex( ',' + convert(varchar,isnull(e.EntityTypeID   ,0 )) +',' , ',' + @EntityTypeID + ','  ) > 0 OR isnull(@EntityTypeID,'') = '' )
		AND Charindex(',' + @ClientPhysicalAddress, ',' + Isnull(PA.PhysicalAddress, '') + ',') > 0
		AND Charindex(',' + @ClientType, ',' + convert(varchar,Isnull([tt].lookupid, '')) + ',') > 0
		AND Charindex(',' + @ClientSubType, ',' + convert(varchar,Isnull(llup.Linklookupid, '')) + ',') > 0
		AND Charindex(',' + @ClientCategory, ',' + convert(varchar,Isnull([cat].lookupid, '')) + ',') > 0

	) A
WHERE A.DateCompleted BETWEEN @DateFrom AND @DateTo 
AND A.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)

 


/**********************************************************************************************************************/

	SELECT 
	Convert(varchar,(0)) + '#' + Convert(Varchar,(DocID)) + '#' + (DocType) as [ID],
	lDiv.Value as [Division],
	Convert(varchar,T.DateCompleted,111) as [Date],
	(T.DocType) as [Doc. Type],
	left('00000000', 8- len((DocNo))) + convert(varchar,(DocNo)) as [Doc. No.],
	convert(varchar,(DateCompleted),111) + ' - ' + T.DocType + ' ' + left('00000000', 8- len((DocNo))) + convert(varchar,(DocNo))  as [Doc. Full Description],
	isnull(S.AccountNum,'None') as [Supplier Account],
	isnull(S.Company,'None') as [Supplier],
	isnull(E.accountnum,'None') as [Client Account],
	isnull(E.Company,'None') as [Client],
	isnull(E.accountnum + ' - ','')  + isnull(E.Company,'') as [Client Full Description],
	isnull(U.[Sales Consultant], 'None') as [Sales Consultant],
	isnull(UR.[Sales Rep.],'None') as [Sales Rep.],
	isnull(LT.Value,'None') as [Type], 
	isnull(LST.Value, 'None') as [Sub Type],
	isnull(T.StockCode, 'None') as [Code],
	isnull(T.StockDescription,'None') as [Description],
	T.StockCode + ' - ' + T.StockDescription as [Item Full Description],
	isnull(LGL.Value,'None') as [GL Category],
	isnull(MAX(LPC.Value), 'None') as [Price Category],
	isnull(LRC.Value, 'None') as [Report Category],
	isnull(LJD.Value,'None') as [Job Department],
	isnull(P.ProjectNum,'None') as [Project No.],
	isnull(P.ProjectName,'None') as [Project],
	isnull(A.SerialNo,'None') as [Asset],
	Currency,
	AVG(ROE) as [ROE],
	sum(isnull(Qty,0)) as [Qty],
	sum(isnull(EstCost,0)) as [Est. Cost],
	sum(isnull(ActualCost,0)) as [Act. Cost],
	sum(isnull(Discount,0)) as [Discount],
	sum(isnull(Handling,0)) as [Handling],
	(sum(isnull(Handling,0)) + sum(isnull(Discount,0))) - sum(isnull(TotalExVat,0)) as [Total Ex. VAT],
	sum(isnull(TotalVat,0)) as [Total VAT],
	sum(isnull(TotalInclVat,0)) as [Toal Incl. VAT],
	sum(isnull(TotalExVat,0) - CASE WHEN T.IsTangible = 1 THEN isnull(ActualCost,0) ELSE isnull(EstCost,0) END ) as [Gross Profit],
	CAST( CASE WHEN sum(CASE WHEN T.IsTangible = 1 THEN isnull(ActualCost,0) ELSE isnull(EstCost,0) END) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(CASE WHEN T.IsTangible = 1 THEN isnull(ActualCost,0) ELSE isnull(EstCost,0) END)) / abs(sum(CASE WHEN T.IsTangible = 1 THEN isnull(ActualCost,0) ELSE isnull(EstCost,0) END))) * 100
	ELSE 0 END as money) as [Markup%],
	CAST( CASE WHEN sum(isnull(TotalExVat,0)) <> 0 THEN
		((sum(isnull(TotalExVat,0)) - sum(CASE WHEN T.IsTangible = 1 THEN isnull(ActualCost,0) ELSE isnull(EstCost,0) END)) / abs(sum(isnull(TotalExVat,0)))) *100
	ELSE 0 END as money) as [Margin%],
	T.ProjectID
	FROM #TempSales T
	LEFT JOIN Lookup LDiv 
		ON T.DivisionID = LDiv.LookupID 
	LEFT JOIN (SELECT EntityID, Company, AccountNum, SalesConsID  FROM Entity) E
		ON T.EntityID = E.Entityid 
	LEFT JOIN (SELECT EntityID, Company, AccountNum  FROM Entity) S
		ON T.SupplierID = S.Entityid 
	LEFT JOIN (SELECT StockID , StockType, SubTypeID FROM accStock) STK
		ON T.StockID = STK.StockID 
	LEFT JOIN Lookup LT
		ON STK.StockType = LT.LookupID 
	LEFT JOIN LinkLookup LST
		ON STK.SubTypeID  = LST.LinkLookupID 
	LEFT JOIN Lookup LRC
		ON T.ReportCategoryID = LRC.LookupID
	LEFT JOIN Lookup LJD
		ON T.JobDepartmentID  = LJD.LookupID 
	LEFT JOIN Lookup LGL
		ON T.JournalID = LGL.LookupID 
	LEFT JOIN (SELECT UserID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Sales Consultant]  FROM Users) U
		ON T.SalesRepID = U.UserID
	LEFT JOIN (SELECT StaffID,ISNULL(Firstname, '') + ' ' + ISNULL(Surname, '') AS [Sales Rep.]  FROM Staff) UR
		ON E.SalesConsID  = UR.StaffID
	LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName FROM Projects) P
		ON T.ProjectID = P.ProjectID
	LEFT JOIN (SELECT AssetID, SerialNo FROM AccAsset) A
		ON T.AssetID = A.AssetID 
	LEFT JOIN (SELECT LookupID, Value FROM Lookup) LPC
		ON T.PriceCategoryID = LPC.LookupID 
	GROUP BY   S.Accountnum, S.Company ,E.accountnum, E.Company , LDiv.value, 
	U.[Sales Consultant],UR.[Sales Rep.], isnull(LT.Value,'None'), isnull(LST.Value,'None'),T.StockCode, T.StockDescription,isnull(LRC.Value, 'None'), LJD.Value , T.Currency, LGL.Value,
	DocNo,DocType,
	P.ProjectName, P.ProjectNum, A.SerialNo, Convert(varchar,T.DateCompleted,111), T.DocID, T.DocType , T.ProjectID
	ORDER BY [Date], [ID] 


SET NOCOUNT OFF
SET ANSI_WARNINGS ON
GO