SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_API_RPT_Stock]

(

@UserID bigint, @DateFrom datetime, @DateTo datetime,

@FilterDivsionIDs varchar(8000) = '',

@FilterReportHeading varchar(8000) = '',

@FilterStockCode varchar(8000) ='',

@FilterStockDescription varchar(8000) ='',

@FilterStockType varchar(8000) ='',

@FilterStockSubType varchar(8000) ='',

@FilterContainerIDs varchar(8000)  = '',

@FilterBinIDs varchar(8000)  = '',

@GLFrom bigint = 0,

@GLTo bigint = 0,

@FilterLocationIDs varchar(MAX),

@IsHidden BIT = NULL,

@IsHideZero BIT = 0

)

AS

/*

DECLARE @UserID as int = 1

DECLARE @DateFrom as datetime = '2019/06/01'

DECLARE @DateTo as datetime = '2020/10/25'

DECLARE @FilterDivsionIDs as varchar(8000) = ''

DECLARE @FilterContainerIDs as  varchar(8000)  = ''

DECLARE @FilterReportHeading as  varchar(8000) = ''

DECLARE @FilterStockCode as varchar(8000) ='nap'

DECLARE @FilterStockDescription as  varchar(8000) =''

DECLARE @FilterStockType as varchar(8000) =''

DECLARE @FilterStockSubType as varchar(8000) =''

*/



--Created by : Hal Fynn

--Created date : 2019/08/25 21:24

--Last modified by : Johan Beukes

--Last modified : 2025/08/19

--comment: Changed CAST in where clause to float



DECLARE @Value AS BIGINT 

IF @IsHideZero = 1

	BEGIN

		SET @Value = 0

	END

ELSE

	BEGIN

		SET @Value = -999999999999999

	END


SELECT * FROM (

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

sum(isnull([Prior Qty],0)) as [Prior Qty],

sum([Qty In]) as [Qty In],

sum([Qty Out]) as [Qty Out],

sum([Closing Qty]) as [Closing Qty],

sum([Qty]) as [Qty],

sum([Qty Used Per Month]) / 3.00 as [Qty Used Per Month],

sum([Prior Value]) as [Prior Value],

sum([Value In]) as [Value In],

sum([Value Out]) as [Value Out],

sum([Closing Value]) as [Closing Value],

[Bin]

FROM

(

SELECT

'0#' + convert(varchar,SC.DocID) + '#' + SC.DocType as [ID],

SC.DivisionID,

LD.Value as [Division],

Convert(varchar,SC.AdjustDate,111 ) as [Date],

SC.DocType as [Doc. Type],

left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(SC.DocID,0)))) ) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(SC.DocID,0)) ))  as [Doc. No.],

convert(varchar,(SC.AdjustDate),111) + ' - ' + SC.DocType + ' ' + left('00000000', 8- len((ISNULL(DM.DocNo, ISNULL(SC.DocID,0)) ))) + convert(varchar,(ISNULL(DM.DocNo, ISNULL(SC.DocID,0)) ))  as [Doc. Full Description],

isnull(GC.ReportHeading,'OTHER') as [GL Report Heading],

isnull(convert(varchar,GC.GLCode), 'Not Set') as [GL Code],

isnull(STK.JournalID,0) as [GLCategoryID],

isnull(LGL.Value , 'NOT SET') as [GL Name],

STK.StockID,

isnull(STK.StockCode,'') as [Stock Code],

isnull(STK.StockDescription,'') as [Stock Description],

isnull(LST.Value, 'Not Set') as [Stock Type],

isnull(LSST.Value, 'Not Set') as [Stock Sub Type],

isnull(LLC.Value, 'Not Set') as [Container],

isnull(SB.BatchNumber,'') as [Batch No.],

isnull(LLocation.Value,'Not Set') as [Location],

rtrim(isnull(SC.SerialNumber,'')) as [Serial No.],

CASE STK.StockValuationMethod WHEN 1 THEN 'FIFO' WHEN 2 THEN 'LIFO' WHEN 3 THEN 'Average' ELSE 'Not Set' END as [Valuation Method],

isnull(LUOM.Value,'Each') as [U.O.M.],

CASE WHEN SCV.AdjustDate < @DateFrom THEN isnull(SCV.AdjustQty,0) ELSE 0 END as [Prior Qty],

CASE WHEN SCV.AdjustDate >= @DateFrom AND SC.Qty > 0 THEN isnull(SC.Qty,0) ELSE 0 END * SC.Ratio  as [Qty In],

CASE WHEN SCV.AdjustDate >= @DateFrom AND SC.Qty < 0 THEN  isnull(SC.Qty,0) ELSE 0 END * SC.Ratio  as [Qty Out],

isnull(SC.Qty,0)* SC.Ratio  as [Closing Qty],

isnull(SC.Qty,0)* SC.Ratio  as [Qty],

CASE WHEN SCV.AdjustDate >= DateAdd(month,-3, @DateTo) AND SCV.AdjustQty < 0 THEN - isnull(SCV.AdjustQty,0) ELSE 0 END as [Qty Used Per Month],

CASE WHEN SCV.AdjustDate < @DateFrom THEN isnull(CASE WHEN SCV.AdjustQty> 0 THEN SCV.LastUnitPrice * SCV.AdjustQty ELSE - SCV.CalculatedCost END,0) ELSE 0 END as [Prior Value],

CASE WHEN SCV.AdjustDate >= @DateFrom AND SCV.AdjustQty > 0 THEN isnull(CASE WHEN SCV.AdjustQty> 0 THEN SCV.LastUnitPrice * SCV.AdjustQty ELSE - SCV.CalculatedCost END,0) ELSE 0 END as [Value In],

CASE WHEN SCV.AdjustDate >= @DateFrom AND SCV.AdjustQty < 0 THEN - isnull(CASE WHEN SCV.AdjustQty> 0 THEN SCV.LastUnitPrice * SCV.AdjustQty ELSE   SCV.CalculatedCost END,0) ELSE 0 END as [Value Out],

isnull(CASE WHEN SCV.AdjustQty> 0 THEN SCV.LastUnitPrice * SCV.AdjustQty ELSE - SCV.CalculatedCost END,0) as [Closing Value],

isnull(LLB.Value, '') AS [Bin]

FROM AccStockControl SC

LEFT JOIN AccStockControlValuation SCV ON SCV.StockControlID = SC.StockControlID

LEFT JOIN AccStockControlBin AS SCB ON SCB.StockControlID = SC.StockControlID

LEFT JOIN ( SELECT DocID, DocNo, DocType FROM DEBTOR_MASTER

UNION ALL

SELECT DocID, DocNo, DocType FROM CREDITOR_MASTER

UNION ALL

SELECT DocID, DocNo, DocType FROM EXPENDITURE_MASTER

UNION ALL

   SELECT DocID, DocNo, DocType FROM ASSEMBLY_MASTER

) DM ON SCV.DocID = DM.DocID and SCV.DocType  = DM.DocType

LEFT JOIN (SELECT StockID, StockCode, StockDescription, JournalID, StockType, SubTypeID, SoldBy, IsSplittable, SplitType, StockValuationMethod, IsHidden FROM AccStock) STK

ON SC.Stockid = STK.Stockid

LEFT JOIN (SELECT LookupID, Value FROM Lookup) LUOM

ON STK.SoldBy = LUOM.LookupID

LEFT JOIN (SELECT LookupID, Value FROM Lookup) LST

ON STK.StockType = LST.LookupID

LEFT JOIN (SELECT LinkLookupID, Value FROM LinkLookup) LSST

ON STK.SubTypeID = LSST.LinkLookupID

LEFT JOIN (SELECT LinkLookupID, Value, LocationID, LinkedTo FROM LinkLookup) LLC

ON SC.ContainerID = LLC.LinkLookupID

LEFT JOIN (SELECT LinkLookupID, Value, LocationID, LinkedTo FROM LinkLookup) AS LLB

ON SCB.BinId = LLB.LinkLookupID

LEFT JOIN (SELECT * FROM AccGLCode WHERE GLType = 'ASSET') GC

ON (SCV.DivisionID = GC.Divisionid OR GC.Divisionid = 0) and STK.JournalID = GC.GLCategoryid

LEFT JOIN ( SELECT LookupID, upper(Value) as [Value] FROM Lookup

UNION ALL

SELECT -4, 'INVENTORY') LGL

ON STK.JournalID = LGL.LookupID

LEFT JOIN (SELECT ProjectID, ProjectName, ProjectNum FROM Projects )P

ON SC.ProjectID = P.ProjectID

LEFT JOIN [Lookup] LD

ON SC.DivisionID = LD.LookupID

LEFT JOIN (SELECT * FROM AccStockBatch ) SB

ON SC.StockBatchID = SB.StockBatchID

LEFT JOIN (SELECT LookupID, upper(Value) as [Value] FROM Lookup) LLocation

  ON LLocation.LookupID = LLC.LocationID  and SCV.ContainerID = LLC.LinkLookupID

WHERE

SC.AdjustDate  BETWEEN @DateFrom AND @DateTo

AND isnull(STK.IsHidden,0) IN (0, @IsHidden)

AND((@FilterLocationIDs='') OR Charindex( ',' + convert(varchar,isnull(LLC.LocationID,0)) +',' , ',' + @FilterLocationIDs + ','  ) > 0)

AND(( IsNull(@GLFrom,0)=0 OR IsNull(@GLTo,0)=0) OR (GC.GLCode BETWEEN IsNull(@GLFrom,0) AND IsNull(@GLTo,0)))

AND Charindex( ',' + convert(varchar,isnull(SC.DivisionID,0)) +',' , ',' + @FilterDivsionIDs + ','  ) > 0 --Uncomment by Arvind

AND LLC.LinkedTo IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID)

AND (Charindex( ',' + convert(varchar,isnull(SCV.ContainerID ,0)) +',' , ',' + @FilterContainerIDs  + ','  ) > 0 OR isnull(@FilterContainerIDs,'') = '' )

AND (Charindex(@FilterReportHeading, isnull(GC.ReportHeading,'') ) > 0 OR isnull(@FilterReportHeading,'') = '' )

AND (Charindex(@FilterStockCode ,isnull(STK.StockCode,'')) > 0 OR isnull(@FilterStockCode,'') = '' )

AND (Charindex(@FilterStockDescription, STK.StockDescription ) > 0 OR isnull(@FilterStockDescription,'') = '' )

AND (Charindex( ',' + convert(varchar,STK.StockType) +',' , ',' + @FilterStockType + ',') > 0 OR isnull(@FilterStockType,'') = '' )

AND (Charindex( ',' + convert(varchar,STK.SubTypeID) +',' , ',' + @FilterStockSubType + ',') > 0 OR isnull(@FilterStockSubType,'') = '' )

AND (Charindex(isnull(CAST(LLB.LinkLookupID AS VARCHAR(max)),''), @FilterBinIDs) > 0 OR isnull(@FilterBinIDs,'') = '')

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

HAVING  abs(sum([Closing Qty])) + abs(sum([Closing Value])) + abs(sum([Qty In])) + abs(sum([Qty Out])) <> 0

) t WHERE (@value=0 AND isnull(CAST([Qty] AS FLOAT),0)<>0) OR (@Value <> 0 AND  isnull(CAST([Qty] AS FLOAT),0) NOT IN (@Value))

ORDER BY [Date], [ID]
GO