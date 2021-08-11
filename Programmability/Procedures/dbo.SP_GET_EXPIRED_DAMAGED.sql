SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GET_EXPIRED_DAMAGED]
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@StockDesc as varchar(5000),
@Warehouse as Nvarchar(max),
@WarehouseFrom as Nvarchar(max),
@Supplier as varchar(5000),
@LotNumber as varchar(5000),
@ReportType as Nvarchar(max),
@ExpiredAndDamagedIDs as Nvarchar(max)
as

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-01-27
Last modified by  :     BHAVESH DABHI
Last modified     :     2020-09-29
Comments          :     Added Pallet Price and Box price in list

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
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ExpiredDamageID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ExpiredDamageID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.StockCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.StockCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.StockDescription END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.StockDescription END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Lot END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Lot END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.WarehouseName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.WarehouseName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.WarehouseFromName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.WarehouseFromName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.SupplierName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.SupplierName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.DateCreated END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.DateCreated END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.Available END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.Available END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.OnHand END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.OnHand END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ActualCost END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ActualCost END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.QuantityReserved END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.QuantityReserved END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.ExpiryDate END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.ExpiryDate END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.ShipQuantity END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.ShipQuantity END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.Comment END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.Comment END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.ExpiredDamageID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.ExpiredDamageID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.ReportTypeName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.ReportTypeName END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.IsLinkedQuotes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.IsLinkedQuotes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.OnOffer END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.OnOffer END desc
--DateCreated
) AS [Key],*
FROM 
( 
select 
h.ExpiredDamageID,
h.StockID,
stk.StockCode,
stk.StockDescription,
h.Lot,
h.Warehouse,
sc.Value as WarehouseName,
h.WarehouseFrom,
scf.Value as WarehouseFromName,
h.Supplier,
e.Company as SupplierName,
h.DateCreated,
h.Available,
h.OnOffer,
h.OnHand,
ISNULL(h.ActualCost,'0') as ActualCost,
ISNULL(h.PalPrice,'0') as PalPrice,
ISNULL(h.BoxPrice,'0') as BoxPrice,
h.QuantityReserved,
h.ExpiryDate,
h.ShipQuantity,
h.Comment,
h.StockImage,
ISNULL(l.Value,'') as ReportTypeName,
(CASE WHEN (select COUNT(*) from COST_ESTIMATE_DETAIL join Hume_QuoteReportMapping on LineID = QuoteLineID where ReportLineID = h.ExpiredDamageID AND ReportType = 1) > 0 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END) as IsLinkedQuotes
from Hume_ExpiredDamaged h
left join AccStock stk on h.StockID = stk.StockID
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') sc
on h.Warehouse = sc.LinkLookupID 
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') scf
on h.WarehouseFrom = scf.LinkLookupID 
left join Entity e
on h.Supplier = e.EntityID 
left join Lookup l
on h.ReportType = l.LookupID 
where
(@StockDesc IS NULL OR stk.StockCode LIKE '%'+@StockDesc+'%' OR stk.StockDescription LIKE '%'+@StockDesc+'%') AND
(@LotNumber IS NULL OR h.Lot LIKE '%'+@LotNumber+'%') AND
(@Warehouse = '0' OR CharIndex(','+convert(varchar,h.Warehouse)+',',','+@Warehouse+',')>0)	AND
(@WarehouseFrom = '0' OR CharIndex(','+convert(varchar,h.WarehouseFrom)+',',','+@WarehouseFrom+',')>0)	AND
(@Supplier IS NULL OR e.Company LIKE '%'+@Supplier+'%') AND
(@ReportType = '0' OR CharIndex(','+convert(varchar,h.ReportType)+',',','+@ReportType+',')>0) AND
(@ExpiredAndDamagedIDs = '0' OR CharIndex(','+convert(varchar,h.ExpiredDamageID)+',',','+@ExpiredAndDamagedIDs+',')>0)
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
GO