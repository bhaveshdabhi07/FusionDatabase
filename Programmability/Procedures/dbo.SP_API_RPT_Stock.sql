SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_Stock]
(
	@UserID bigint, 
	@DateFrom datetime, 
	@DateTo datetime,
	@FilterDivsionIDs varchar(8000) = '',
	@FilterReportHeading varchar(8000) = '',
	@FilterStockCode varchar(8000) = '',
	@FilterStockDescription varchar(8000) = '',
	@FilterStockType varchar(8000) = '',
	@FilterStockSubType varchar(8000) = '',
	@FilterContainerIDs varchar(8000)  = '',
	@FilterBinIDs varchar(8000)  = '',
	@GLFrom bigint = 0,
	@GLTo bigint = 0,
	@FilterLocationIDs varchar(MAX),
	@IsHidden BIT = NULL,
	@IsHideZero BIT = 0
)
AS

--Created by : Hal Fynn
--Created date : 2019/08/25 21:24
--Last modified by : Freddy Schlechter
--Last modified : 2021/02/17

-- Test Params
/*
DECLARE 
	@UserID bigint = 1, 
	@DateFrom datetime = '2020-05-13 14:06:08.787',
	@DateTo datetime = '2025-05-13 14:06:08.787',
	@FilterDivsionIDs varchar(8000) =  '23039,23040,23486,24678,48537,48538,',
	@FilterReportHeading varchar(8000) = '',
	@FilterStockCode varchar(8000) = '',
	@FilterStockDescription varchar(8000) ='',
	@FilterStockType varchar(8000) ='',
	@FilterStockSubType varchar(8000) ='',
	@FilterContainerIDs varchar(8000)  = '',
	@FilterBinIDs varchar(8000)  = '',
	@GLFrom bigint = 0,
	@GLTo bigint = 0,
	@FilterLocationIDs varchar(MAX) = '',
	@IsHideZero bit = 0,
	@IsHidden bit = 0
*/
---------------


DECLARE @Value AS BIGINT 
IF @IsHideZero = 1
	BEGIN
		SET @Value = 0
	END
ELSE
	BEGIN
		SET @Value = -999999999999999
	END

SELECT 
	* 
FROM 
(
	SELECT
		[ID],
		[DivisionID],
		[Division],
		[Date],
		[Doc. Type],
		[Doc. No.],
		[Doc. Full Description],
		[GL Report Heading],
		[GL Code],
		[GLCategoryID],
		[GL Name],
		[StockID],
		[Stock Code],
		[Stock Description],
		[Stock Type],
		[Stock Sub Type],
		[Container],
		[Location],
		[Batch No.],
		[Serial No.],
		[Valuation Method],
		[U.O.M.],
		SUM(ISNULL([Prior Qty], 0)) as [Prior Qty],
		SUM([Qty In]) as [Qty In],
		SUM([Qty Out]) as [Qty Out],
		SUM([Closing Qty]) as [Closing Qty],
		SUM([Qty]) as [Qty],
		SUM([Qty Used Per Month]) / 3.00 as [Qty Used Per Month],
		SUM([Prior Value]) as [Prior Value],
		SUM([Value In]) as [Value In],
		SUM([Value Out]) as [Value Out],
		SUM([Closing Value]) as [Closing Value],
		[Bin]
	FROM
	(
		SELECT
			'0#' + convert(varchar, SC.DocID) + '#' + SC.DocType as [ID],
			SC.DivisionID,
			LD.[Value] AS [Division],
			CONVERT(varchar, SC.AdjustDate, 111) AS [Date],
			SC.DocType AS [Doc. Type],
			LEFT('00000000', 8- LEN((ISNULL(DM.DocNo, ISNULL(SC.DocID,0))))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(SC.DocID,0)) )) AS [Doc. No.],
			CONVERT(varchar, (SC.AdjustDate), 111)
				+ ' - ' 
				+ SC.DocType 
				+ ' ' 
				+ LEFT('00000000', 8- LEN((ISNULL(DM.DocNo, ISNULL(SC.DocID,0))))) 
				+ CONVERT(varchar, (ISNULL(DM.DocNo, ISNULL(SC.DocID, 0))))  
			AS [Doc. Full Description],
			ISNULL(GC.ReportHeading, 'OTHER') AS [GL Report Heading],
			ISNULL(CONVERT(varchar, GC.GLCode), 'Not Set') AS [GL Code],
			ISNULL(STK.JournalID, 0) AS [GLCategoryID],
			ISNULL(LGL.[Value] , 'NOT SET') AS [GL Name],
			STK.StockID,
			ISNULL(STK.StockCode, '') AS [Stock Code],
			ISNULL(STK.StockDescription, '') AS [Stock Description],
			ISNULL(LST.[Value], 'Not Set') AS [Stock Type],
			ISNULL(LSST.[Value], 'Not Set') AS [Stock Sub Type],
			ISNULL(LLC.[Value], 'Not Set') AS [Container],
			ISNULL(SB.BatchNumber, '') AS [Batch No.],
			ISNULL(LLocation.[Value], 'Not Set') AS [Location],
			rtrim(ISNULL(SC.SerialNumber, '')) AS [Serial No.],
			CASE STK.StockValuationMethod 
				WHEN 1 
				THEN 'FIFO' 
				WHEN 2 
				THEN 'LIFO' 
				WHEN 3 
				THEN 'Average' 
				ELSE 'Not Set' 
			END AS [Valuation Method],
			ISNULL(LUOM.[Value], 'Each') AS [U.O.M.],
			CASE 
				WHEN SCV.AdjustDate < @DateFrom 
				THEN ISNULL(SCV.AdjustQty,0) 
				ELSE 0 
			END AS [Prior Qty],
			CASE 
				WHEN SCV.AdjustDate BETWEEN @DateFrom AND @DateTo AND SC.Qty > 0
				THEN ISNULL(SC.Qty,0) 
				ELSE 0 
			END * SC.Ratio AS [Qty In],
			CASE 
				WHEN SCV.AdjustDate BETWEEN @DateFrom AND @DateTo AND SC.Qty < 0
				THEN ISNULL(SC.Qty,0) 
				ELSE 0 
				END * SC.Ratio 
			AS [Qty Out],
			ISNULL(SC.Qty,0)* SC.Ratio AS [Closing Qty],
			ISNULL(SC.Qty,0)* SC.Ratio AS [Qty],
			CASE 
				WHEN SCV.AdjustDate >= DATEADD(month,-3, @DateTo) AND SCV.AdjustQty < 0 
				THEN - ISNULL(SCV.AdjustQty,0) 
				ELSE 0 
			END AS [Qty Used Per Month],
			CASE 
				WHEN SCV.AdjustDate < @DateFrom 
				THEN 
					ISNULL
					(
						CASE 
							WHEN SCV.AdjustQty > 0 
							THEN SCV.LAStUnitPrice * SCV.AdjustQty 
							ELSE - SCV.CalculatedCost 
						END
						,0
					) 
				ELSE 0
			END	AS [Prior Value],
			CASE 
				WHEN SCV.AdjustDate >= @DateFrom AND SCV.AdjustQty > 0 
				THEN 
					ISNULL
					(
						CASE 
							WHEN SCV.AdjustQty > 0 
							THEN SCV.LAStUnitPrice * SCV.AdjustQty 
							ELSE - SCV.CalculatedCost		
						END
						,0
					)
				ELSE 0 
			END AS [Value In],
			CASE 
				WHEN SCV.AdjustDate >= @DateFrom 
				AND SCV.AdjustQty < 0 
				THEN 
					- ISNULL
					(
						CASE 
							WHEN SCV.AdjustQty> 0 
							THEN SCV.LAStUnitPrice * SCV.AdjustQty 
							ELSE SCV.CalculatedCost 
						END, 0
					) 
				ELSE 0 
				END AS [Value Out],
			ISNULL
			(
				CASE 
					WHEN SCV.AdjustQty> 0 
					THEN SCV.LAStUnitPrice * SCV.AdjustQty 
					ELSE - SCV.CalculatedCost 
				END
				,0
			) AS [Closing Value],
			ISNULL(LLB.[Value], '') AS [Bin]
FROM AccStockControl SC
LEFT JOIN AccStockControlValuation SCV 
	ON SCV.StockControlID = SC.StockControlID
LEFT JOIN AccStockControlBin AS SCB 
	ON SCB.StockControlID = SC.StockControlID
LEFT JOIN 
(
	SELECT 
		DocID, 
		DocNo, 
		DocType 
	FROM DEBTOR_MASTER
	UNION ALL
	SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER
	UNION ALL
	SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER
	UNION ALL
	SELECT 
		DocID, 
		DocNo, 
		DocType 
	FROM ASSEMBLY_MASTER
) DM 
	ON SCV.DocID = DM.DocID 
	AND SCV.DocType = DM.DocType
LEFT JOIN 
(
	SELECT
		StockID, 
		StockCode, 
		StockDescription, 
		JournalID, 
		StockType, 
		SubTypeID, 
		SoldBy, 
		IsSplittable, 
		SplitType, 
		StockValuationMethod, 
		IsHidden 
	FROM AccStock
) STK
	ON SC.Stockid = STK.Stockid
LEFT JOIN 
(
	SELECT 
		LookupID, 
		[Value] 
	FROM Lookup
) LUOM
	ON STK.SoldBy = LUOM.LookupID
LEFT JOIN 
(
	SELECT 
		LookupID, 
		[Value] 
	FROM Lookup
) LST
	ON STK.StockType = LST.LookupID
LEFT JOIN 
(
	SELECT 
		LinkLookupID, 
		[Value] 
	FROM LinkLookup
) LSST
	ON STK.SubTypeID = LSST.LinkLookupID
LEFT JOIN 
(
	SELECT 
		LinkLookupID, 
		[Value], 
		LocationID, 
		LinkedTo 
	FROM LinkLookup
) LLC
	ON SC.ContainerID = LLC.LinkLookupID
LEFT JOIN 
(
	SELECT 
		LinkLookupID, 
		[Value], 
		LocationID, 
		LinkedTo
	FROM LinkLookup
) AS LLB
	ON SCB.BinId = LLB.LinkLookupID
LEFT JOIN 
(
	SELECT 
		* 
	FROM AccGLCode 
	WHERE GLType = 'ASSET'
) GC
	ON (SCV.DivisionID = GC.Divisionid OR GC.Divisionid = 0) 
	AND STK.JournalID = GC.GLCategoryid
LEFT JOIN 
(
	SELECT 
		LookupID, 
		UPPER([Value]) AS [Value] 
	FROM Lookup

	UNION ALL

	SELECT -4, 'INVENTORY'
) LGL
	ON STK.JournalID = LGL.LookupID
LEFT JOIN 
(
	SELECT 
		ProjectID, 
		ProjectName, 
		ProjectNum 
	FROM Projects
)P
	ON SC.ProjectID = P.ProjectID
LEFT JOIN [Lookup] LD
	ON SC.DivisionID = LD.LookupID
LEFT JOIN AccStockBatch SB
	ON SC.StockBatchID = SB.StockBatchID
LEFT JOIN
(
	SELECT 
		LookupID, 
		UPPER([Value]) AS [Value] 
	FROM Lookup
) LLocation
  ON LLocation.LookupID = LLC.LocationID
  AND SCV.ContainerID = LLC.LinkLookupID
WHERE
	SC.AdjustDate <= @DateTo
AND ISNULL(STK.IsHidden,0) IN (0, @IsHidden)
AND	(
		(@FilterLocationIDs = '') 
		OR CHARINDEX( ',' + CONVERT(varchar,ISNULL(LLC.LocationID,0)) + ',' , ',' + @FilterLocationIDs + ',') > 0
	)
AND (
		(
			ISNULL(@GLFrom, 0) = 0 
			OR ISNULL(@GLTo, 0) = 0
		) 
		OR 
		(
			GC.GLCode BETWEEN ISNULL(@GLFrom, 0) AND ISNULL(@GLTo, 0)
		)
	)
AND CHARINDEX( ',' + CONVERT(varchar,ISNULL(SC.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0 --Uncomment by Arvind
AND LLC.LinkedTo IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)
AND (CHARINDEX( ',' + CONVERT(varchar,ISNULL(SCV.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR ISNULL(@FilterContainerIDs,'') = '' )
AND (CHARINDEX(@FilterReportHeading, ISNULL(GC.ReportHeading,'') ) > 0 OR ISNULL(@FilterReportHeading,'') = '' )
AND (CHARINDEX(@FilterStockCode ,ISNULL(STK.StockCode,'')) > 0 OR ISNULL(@FilterStockCode,'') = '' )
AND (CHARINDEX(@FilterStockDescription, STK.StockDescription ) > 0 OR ISNULL(@FilterStockDescription,'') = '' )
AND (CHARINDEX( ',' + CONVERT(varchar,STK.StockType) +',' , ',' + @FilterStockType + ',') > 0 OR ISNULL(@FilterStockType,'') = '' )
AND (CHARINDEX( ',' + CONVERT(varchar,STK.SubTypeID) +',' , ',' + @FilterStockSubType + ',') > 0 OR ISNULL(@FilterStockSubType,'') = '' )
AND (CHARINDEX(ISNULL(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR ISNULL(@FilterBinIDs,'') = '')
) A
GROUP BY
	[ID],
	[DivisionID],
	[Division],
	[Date],
	[Doc. Type],
	[Doc. No.],
	[Doc. Full Description],
	[GL Report Heading],
	[GL Code],
	[GLCategoryID],
	[GL Name],
	[StockID],
	[Stock Code],
	[Stock Description],
	[Stock Type],
	[Stock Sub Type],
	[Container],
	[Batch No.],
	[Serial No.],
	[Valuation Method],
	[U.O.M.],
	[Bin],
	[Location]
HAVING  
	abs(sum([Closing Qty])) + abs(sum([Closing Value])) + abs(sum([Qty In])) + abs(sum([Qty Out])) <> 0

) t 
WHERE (@value=0 AND isnull(CAST([Qty] AS BIGINT),0)<>0) OR (@Value <> 0 AND  isnull(CAST([Qty] AS BIGINT),0) NOT IN (@Value))
ORDER BY [Date], [ID]
GO