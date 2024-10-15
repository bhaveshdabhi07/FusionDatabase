SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_Purchases]
(
@UserID bigint, 
@DateFrom datetime, 
@DateTo datetime,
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
@FilterSupplier varchar(8000) = ''
)
AS


--Created by : Hal Fynn
--Created date : 2020/07/24 14:57
--Last modified by : Hal Fynn
--Last modified : 2020/07/24 14:57


SET NOCOUNT ON
SET ANSI_WARNINGS OFF



DECLARE @TempPO as Table
(
DocID bigint,
StockID bigint,
StockCode varchar(1000),
StockDescription varchar(1000),
DivisionID bigint,
ProjectID bigint,
ReportCategoryID bigint,
JobDepartmentID bigint,
QtyOnPO float,
QtyOnInv float,
QtyOnGRN float,
ValueOnPO money,
ValueOnInv money,
ValueOnGRN money
)

--Add Purchase Orders to temp table
INSERT INTO @TempPO (DocID, StockId,StockCode, StockDescription,DivisionID, ProjectID, ReportCategoryID, JobDepartmentID,  QtyOnPO, ValueOnPO  )
SELECT
CM.DocID,   CD.StockID, CD.StockCode, CD.StockDescription , isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID,
sum(CD.Qty ), SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(CD.Tax, 0) / 100 + 1)) AS [ValueOnPO]
FROM CREDITOR_MASTER CM
LEFT JOIN CREDITOR_DETAIL CD ON CM.DocID = CD.DocID
WHERE CM.DocType = 'Purchase Order'
AND CM.DocStatus = 'Completed'
AND CAST(CM.DateCompleted AS DATE) BETWEEN @DateFrom AND @DateTo 
GROUP BY CM.DocID, CM.DocNo, CM.DocType, CM.ClientPO, CD.StockID, CD.StockCode, CD.StockDescription, isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID

--Add Supplier Invocies to temp table
INSERT INTO @TempPO (DocID, StockID, StockCode, StockDescription, DivisionID, ProjectID, ReportCategoryID, JobDepartmentID,  QtyOnInv, ValueOnInv  )
SELECT CASE WHEN CMPP.DocType = 'Purchase Order' THEN CMPP.DocID WHEN CMP.DocType = 'Purchase Order' THEN CMP.DocID ELSE CM.DocID END as [PODocID] , CD.StockID, CD.StockCode, CD.StockDescription ,
isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID,
sum(CD.Qty ) as [QtyInvoiced],SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(CD.Tax, 0) / 100 + 1)) as [ValueOnInv]
FROM CREDITOR_MASTER CM
LEFT JOIN CREDITOR_DETAIL CD ON CM.DocID = CD.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocTYpe FROM CREDITOR_MASTER ) CMP ON isnull(CM.PreviousDocID,0) = CMP.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocTYpe FROM CREDITOR_MASTER ) CMPP ON isnull(CMP.PreviousDocID,0) = CMPP.DocID
WHERE CM.DocType = 'Supplier Invoice'
AND CM.DocStatus = 'Completed'
AND CAST(CM.DateCompleted AS DATE) BETWEEN @DateFrom AND @DateTo 
GROUP BY  CASE WHEN CMPP.DocType = 'Purchase Order' THEN CMPP.DocID WHEN CMP.DocType = 'Purchase Order' THEN CMP.DocID ELSE CM.DocID END, CD.StockID, CD.StockCode, CD.StockDescription, isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID

--Add Goods Received Notes to temp tables
INSERT INTO @TempPO (DocID, StockID, StockCode, StockDescription,DivisionID, ProjectID, ReportCategoryID, JobDepartmentID, QtyOnGRN , ValueOnGRN )
SELECT CASE WHEN CMPP.DocType = 'Purchase Order' THEN CMPP.DocID WHEN CMP.DocType = 'Purchase Order' THEN CMP.DocID ELSE CM.DocID END as [PODocID] , CD.StockID, CD.StockCode, CD.StockDescription ,
isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID,
sum(CD.Qty ) as [QtyInvoiced],SUM(PriceEx * Qty * ((100 - ISNULL(Discperc, 0)) / 100) * (ISNULL(CD.Tax, 0) / 100 + 1)) as [ValueONGRN]
FROM CREDITOR_MASTER CM
LEFT JOIN CREDITOR_DETAIL CD ON CM.DocID = CD.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocTYpe FROM CREDITOR_MASTER ) CMP ON isnull(CM.PreviousDocID,0) = CMP.DocID
LEFT JOIN (SELECT DocID, PreviousDocID, DocTYpe FROM CREDITOR_MASTER ) CMPP ON isnull(CMP.PreviousDocID,0) = CMPP.DocID
WHERE CM.DocType = 'Goods Received Note'
AND CM.DocStatus = 'Completed'
AND CAST(CM.DateCompleted AS DATE) BETWEEN @DateFrom AND @DateTo 
GROUP BY  CASE WHEN CMPP.DocType = 'Purchase Order' THEN CMPP.DocID WHEN CMP.DocType = 'Purchase Order' THEN CMP.DocID ELSE CM.DocID END, CD.StockID, CD.StockCode, CD.StockDescription, isnull(CD.DivisionID, CM.DivisionID), CD.ProjectID, CD.ReportCategoryID, CD.JobDepartmentID




SELECT
Convert(varchar,(0)) + '#' + Convert(Varchar,(T.DocID)) + '#' + (CM.DocType) as [ID],
LD.LookupID  as [DivisionID],
LD.value as [Division],
Convert(varchar,CM.DateCompleted ,111) as [Date],
(CM.DocType) as [Doc. Type],
left('00000000', 8- len((CM.DocNo))) + convert(varchar,(DocNo)) as [Doc. No.],
convert(varchar,(CM.DateCompleted),111) + ' - ' + CM.DocType + ' ' + left('00000000', 8- len((CM.DocNo))) + convert(varchar,(CM.DocNo))  as [Doc. Full Description],
isnull( E.accountnum,'None') as [Supplier Account],
isnull(E.Company,'None') as [Supplier],
isnull(E.accountnum + ' - ','')  + isnull(E.Company,'') as [Supplier Full Description],
isnull(CM.ClientPO,'') as [Ref],
isnull(T.StockCode, 'None') as [Code],
isnull(T.StockDescription,'None') as [Description],
T.StockCode + ' - ' + T.StockDescription as [Item Full Description],
CASE WHEN isnull(STK.IsTangible ,0) =1 then 'Yes' ELSE 'No' END as [Tangible],
isnull(P.ProjectNum,'None') as [Project No.],
isnull(P.ProjectName,'None') as [Project],
sum(isnull(T.QtyOnPO,0)) as [Qty On Puchase Order],
sum(isnull(T.QtyOnInv,0)) as [Qty Invoiced],
sum(isnull(T.QtyOnGRN ,0))as [Qty Received],
isnull(CM.Currency,'') as [Currency],
sum(isnull(T.ValueOnPO,0)) as [Value On Puchase Order],
sum(isnull(T.ValueOnInv,0)) as [Value Invoiced],
sum(isnull(T.ValueOnGRN ,0))as [Value Received]
FROM @TempPO T
LEFT JOIN CREDITOR_MASTER CM
ON T.DocID  = CM.DocID
LEFT JOIN AccSTock STK
ON T.StockID = STK.StockID
LEFT JOIN Entity E
ON CM.EntityID = E.EntityID
LEFT JOIN Lookup LD
ON T.DivisionID = LD.LookupID
LEFT JOIN (SELECT ProjectID, ProjectNum, ProjectName FROM Projects) P
ON isnull(T.ProjectID,0) = P.ProjectID
WHERE T.DocID is not null
AND Charindex( ',' + convert(varchar,isnull(LD.LookupID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0
--AND (Charindex( ',' + convert(varchar,isnull(CD.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )
AND (T.StockCode like '%' + @FilterStockCode + '%'  )
AND (T.StockDescription  like '%' + @FilterStockDescription + '%'  )
AND (Charindex( ',' + convert(varchar,isnull(stk.StockType,0 )) +',' , ',' + @FilterStockTypeIDs + ','  ) > 0 OR isnull(@FilterStockTypeIDs,'') = '' )
AND (Charindex( ',' + convert(varchar,isnull(stk.SubTypeID,0 )) +',' , ',' + @FilterStockSubTypeIDs + ','  ) > 0 OR isnull(@FilterStockSubTypeIDs,'') = '' )
AND (Charindex( ',' + convert(varchar,isnull(CM.SalesRepID ,0 )) +',' , ',' + @FilterSalesRepIDs + ','  ) > 0 OR isnull(@FilterSalesRepIDs,'') = '' )
AND (Charindex( ',' + convert(varchar,isnull(E.SalesConsID  ,0 )) +',' , ',' + @FilterSalesConsIDs + ','  ) > 0 OR isnull(@FilterSalesConsIDs,'') = '' )
--AND (Charindex( ',' + convert(varchar,isnull(CD.ReportCategoryID   ,0 )) +',' , ',' + @FilterReportCatgoryIDs + ','  ) > 0 OR isnull(@FilterReportCatgoryIDs,'') = '' )
--AND (Charindex( ',' + convert(varchar,isnull(CD.JobDepartmentID    ,0 )) +',' , ',' + @FilterBusinessUnitIDs + ','  ) > 0 OR isnull(@FilterBusinessUnitIDs,'') = '' )

AND ((IsNull(P.ProjectNum, '') like '%' + @FilterProject + '%'  ) OR (IsNull(P.ProjectName, '') like '%' + @FilterProject + '%'  ))

AND (isnull(E.accountnum,'') + ' ' + isnull(E.Company,'') like '%' + @FilterSupplier   + '%')
AND CAST(CM.DateCompleted AS DATE) BETWEEN @DateFrom AND @DateTo 

GROUP BY T.DocID, CM.DocType, CM.DocNo, T.StockCode, T.StockDescription,CM.DateCompleted,  CM.ClientPO, isnull(STK.IsTangible ,0) , E.AccountNum, E.Company,LD.LookupID, LD.Value,P.ProjectNum, P.ProjectName, CM.Currency
HAVING sum(isnull(T.QtyOnPO,0)) <> sum(isnull(T.QtyOnInv,0))
ORDER BY LD.Value, CM.DocType, CM.DocNo, T.StockCode
GO