SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GET_EXCEPTION_REPORT]
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@StockDesc as varchar(5000),
@Warehouse as Nvarchar(max),
@CustDesc as varchar(5000),
@SOStartDate as datetime,
@SOEndDate as datetime,
@RecStartDate as datetime,
@RecEndDate as datetime,
@ExceptionIDs as Nvarchar(max)
as

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-02-03
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020-04-08
Comments          :     Added the linked quotes column in the list

***************************************************************************/

if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ExceptionID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ExceptionID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Cust END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Cust END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.CustDesc END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.CustDesc END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.StockCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.StockCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.StockDescription END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.StockDescription END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.CustPO END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.CustPO END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.WarehouseName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.WarehouseName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.SO END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.SO END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.SOL END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.SOL END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.SODate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.SODate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ShipQuantity END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ShipQuantity END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.BOQ END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.BOQ END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.UOM END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.UOM END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.S END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.S END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.HM END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.HM END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.CustHM END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.CustHM END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.Swop END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.Swop END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.RecDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.RecDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.Container END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.Container END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.Comment END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.Comment END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.IsLinkedQuotes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.IsLinkedQuotes END desc
--DateCreated
) AS [Key],*
FROM 
( 
select 
h.ExceptionID,
h.StockID,
stk.StockCode,
stk.StockDescription,
h.Cust,
h.WarehouseID,
sc.Value as WarehouseName,
h.CustDesc,
h.CustPO,
h.SO,
h.SOL,
h.SODate,
h.ShipQuantity,
h.BOQ,
h.UOM,
h.S,
h.HM,
h.CustHM,
h.Swop,
h.RecDate,
h.Container,
h.Comment,
(CASE WHEN (select COUNT(*) from COST_ESTIMATE_DETAIL join Hume_QuoteReportMapping on LineID = QuoteLineID where ReportLineID = h.ExceptionID AND ReportType = 2) > 0 THEN CONVERT(bit,1) ELSE CONVERT(bit,0)  END) as IsLinkedQuotes
from Hume_Exception h
left join AccStock stk on h.StockID = stk.StockID
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') sc
on h.WarehouseID = sc.LinkLookupID 
where
(@CustDesc IS NULL OR h.Cust LIKE '%'+@CustDesc+'%' OR h.CustDesc LIKE '%'+@CustDesc+'%') AND
(@StockDesc IS NULL OR stk.StockCode LIKE '%'+@StockDesc+'%' OR stk.StockDescription LIKE '%'+@StockDesc+'%') AND
(@Warehouse = '0' OR CharIndex(','+convert(varchar,h.WarehouseID)+',',','+@Warehouse+',')>0) AND
(@ExceptionIDs = '0' OR CharIndex(','+convert(varchar,h.ExceptionID)+',',','+@ExceptionIDs+',')>0) AND
((@SOStartDate IS NULL AND @SOEndDate IS NULL) OR (CAST(h.SODate as DATE) >= CAST(@SOStartDate as DATE) AND CAST(h.SODate as DATE) <= CAST(@SOEndDate as DATE))) AND
((@RecStartDate IS NULL AND @RecEndDate IS NULL) OR (CAST(h.RecDate as DATE) >= CAST(@RecStartDate as DATE) AND CAST(h.RecDate as DATE) <= CAST(@RecEndDate as DATE)))
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
GO