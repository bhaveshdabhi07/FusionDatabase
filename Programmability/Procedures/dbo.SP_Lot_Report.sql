SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE procedure [dbo].[SP_Lot_Report]
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortColumnMulti DropdownList READONLY,
@SortDir as Nvarchar(max),
@BrandId as Nvarchar(max),
@HalaalId as Nvarchar(max),
@CountryId as Nvarchar(max),
@RegionID as Nvarchar(max),
@WarehouseIDs as Nvarchar(max),
@LotNo as  Nvarchar(max),
@StockDesc as  Nvarchar(max),
@IM as  Nvarchar(max),
@LotExpiryStartDate as Datetime,
@LotExpiryEndDate as Datetime,
@LotReportIDs as  Nvarchar(max),
@ClearedBond as  Nvarchar(50),
@CustomerName nvarchar(max),
@VetReleaseStartDate as Datetime,
@VetReleaseEndDate as Datetime,
@VetReleased nvarchar(max)
as

/***************************************************************************
Created by        :     MUBIN SAIYAD
Created date      :     2020-02-03
Last modified by  :     Dylan auton
Last modified     :     2021-01-06
Comments          :     Added region filter
***************************************************************************/

Begin

Declare @RowCount int
if @Start IS NULL Set @Start = 0

if (@Length IS NULL OR @Length = -1) Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'asc'

if @SortColumn IS NULL Set @SortColumn = 0

IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;


--temp table to store pre filtered data
CREATE TABLE #TEMP
(    
       [RowNumber] INT,
       [ROW_COUNT] INT,
       LotReportId INT,
       SO nvarchar(50),
       Cust nvarchar(50),
       CustDesc nvarchar(max),
       SP VARCHAR(100),
       StockId int,
       Price varchar(50),
       WarehouseId int,
       REG int,
   Region nvarchar(100),
       LOT nvarchar(50),
   IM nvarchar(50),
       Brand int,
       PackagingSize NVARCHAR(500),
       OriginCountry int,
       Terms VARCHAR(5000),
       Halaal int,
       LotExpiryDate Datetime,
       GRNDate datetime,
       WKSStore int,
       VETReleaseDate Datetime,
       Currrency VARCHAR(50),
       ForPrice VARCHAR(50),
       ExRate VARCHAR(50),
   QtyRecieved VARCHAR(50),
   OnHand VARCHAR(50),
   Reserved VARCHAR(50),
   Ship VARCHAR(50),
   Available VARCHAR(50),
   OnOffer VARCHAR(50),
   ClearedBond VARCHAR(50),
   Category varchar(500),
   SPname varchar(100),
   Stock varchar(100),
   StockDesc varchar(1000),
   StockType varchar(100),
   wh varchar(100),
   whdesc varchar(5000),
   Brandname varchar(500),
   Countryname varchar(100),
   Halaalname varchar(500),
   ExpiryColor varchar(100),
   IsLinkedQuotes bit,
   Transferred VARCHAR(50),
   VatReleased bit
)

INSERT INTO #TEMP
select 
	null,
	null, 
	lr.LotReportId,
	lr.SO,
	lr.Cust,
	lr.CustDesc,
	lr.SP,
	lr.StockId,
	ISNULL(lr.Price,0) as Price,
	lr.WarehouseId,
	lr.REG,reg.Value as Region,
	lr.LOT,
	lr.IM,
	lr.Brand,
	lr.PackageSize as PackagingSize,
	lr.OriginCountry,
	lr.Terms,lr.Halaal,
	lr.LotExpiryDate,
	lr.GRNDate,
	lr.WKSStore,
	lr.VETReleaseDate,
	lr.Currrency,
	ISNULL(lr.ForPrice,0) as ForPrice,
	ISNULL(lr.ExRate,0) as ExRate,
	lr.QtyRecieved,
	lr.OnHand,
	lr.Reserved,
	lr.Ship,
	lr.Available,
	lr.OnOffer,
	lr.ClearedBond,
	lr.Category,
	us.FirstName+' '+us.Surname SPname,
	st.StockCode Stock,
	st.StockDescription StockDesc,
	st.StockType,
	sc.Value wh,
	sc.Comments whdesc,
	bd.Value Brandname,
	ct.Value Countryname,
	hl.Value Halaalname,
	ISNULL((select Color from LotExpiryConfig
	where CEILING(DATEDIFF(DAY, GETDATE(), lr.LotExpiryDate) / 29.436875E) = ExpiryNo),'') as ExpiryColor,
	(CASE WHEN (select COUNT(*) from COST_ESTIMATE_DETAIL join Hume_QuoteReportMapping on LineID = QuoteLineID where ReportLineID = lr.LotReportId AND ReportType = 3) > 0 THEN 1 ELSE 0 END) as IsLinkedQuotes,
	ISNULL(lr.Transferred,0) as Transferred,
	(CASE WHEN lr.VETReleaseDate IS NULL THEN 0 ELSE 1 END) as VetReleased
from LotReport lr
left join Users us
	on lr.SP=us.UserID
left join AccStock st
	on lr.StockId=st.StockID
left join (select LinkLookupID,Value,Comments from LinkLookup where  class='stockcontainer') sc
	on lr.WarehouseId=sc.LinkLookupID
left join (select LookupID,Value from Lookup where Class='Brand') bd
	on lr.Brand=bd.LookupID
left join (select LookupID,Value from Lookup where Class='Country') ct
	on lr.OriginCountry=ct.LookupID
left join (select LookupID,Value from Lookup where Class='regions') reg
	on lr.REG=reg.LookupID
left join (select LookupID,Value from Lookup where Class='Halaal') hl
	on lr.Halaal=hl.LookupID
where
((lr.cust = '' AND Available <> '0') OR (lr.cust <> '')) AND
(@BrandId = '0' OR CharIndex(','+convert(varchar,lr.Brand)+',',','+@BrandId+',')>0) AND
(@HalaalId = '0' OR CharIndex(','+convert(varchar,lr.Halaal)+',',','+@HalaalId+',')>0) AND
(@CountryId = '0' OR CharIndex(','+convert(varchar,lr.OriginCountry)+',',','+@CountryId+',')>0) AND
(@WarehouseIDs = '0' OR CharIndex(','+convert(varchar,lr.WarehouseId)+',',','+@WarehouseIDs+',')>0) AND
(@LotReportIDs = '0' OR CharIndex(','+convert(varchar,lr.LotReportId)+',',','+@LotReportIDs+',')>0) AND
(@LotNo IS NULL OR lr.LOT like '%'+@LotNo+'%') AND
(@IM IS NULL OR lr.IM like '%'+@IM+'%') AND
(@ClearedBond IS NULL OR lr.ClearedBond like '%'+@ClearedBond+'%')
and (@StockDesc IS NULL OR st.StockCode like '%'+@StockDesc+'%' OR st.StockDescription like '%'+@StockDesc+'%')
and (@LotExpiryStartDate IS NULL OR Cast(lr.LotExpiryDate as Date)>=Cast(@LotExpiryStartDate as Date))
and (@LotExpiryEndDate IS NULL OR Cast(lr.LotExpiryDate as Date)<=Cast(@LotExpiryEndDate as Date))
and (@VetReleaseStartDate IS NULL OR Cast(lr.VETReleaseDate as Date)>=Cast(@VetReleaseStartDate as Date))
and (@VetReleaseEndDate IS NULL OR Cast(lr.VETReleaseDate as Date)<=Cast(@VetReleaseEndDate as Date))
and (@CustomerName IS NULL OR lr.Cust like '%'+@CustomerName+'%' OR lr.CustDesc like '%'+@CustomerName+'%')
and (@VetReleased IS NULL OR
(@VetReleased IS NOT NULL AND @VetReleased = 'Yes' AND lr.VETReleaseDate IS NOT NULL) OR
(@VetReleased IS NOT NULL AND @VetReleased = 'No' AND lr.VETReleaseDate IS NULL))

SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [ROW_COUNT] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
DECLARE @Colname AS NVARCHAR(max)

IF((select COUNT(*) from @SortColumnMulti) = 0)
BEGIN
SET @Colname =
(CASE ISNULL(@SortColumn,0)
                     WHEN 1 THEN 'SO'
                     WHEN 2 THEN 'Cust'
                     WHEN 3 THEN 'CustDesc'
                     WHEN 4 THEN 'SP'
                     WHEN 5 THEN 'StockDesc'
                     WHEN 6 THEN 'Category'
                     WHEN 7 THEN 'Price'
                     WHEN 8 THEN 'wh'
                     WHEN 9 THEN 'whdesc'
                     WHEN 10 THEN 'Region'
                     WHEN 11 THEN 'LOT'
                     WHEN 12 THEN 'IM'
                     WHEN 13 THEN 'Brandname'
                     WHEN 14 THEN 'PackageSize'
WHEN 15 THEN 'OriginCountry'
                     WHEN 16 THEN 'Terms'
WHEN 17 THEN 'Halaalname'
WHEN 18 THEN 'LotExpiryDate'
WHEN 19 THEN 'GRNDate'
WHEN 20 THEN 'WKSStore'
                     WHEN 21 THEN 'VETReleaseDate'
                     WHEN 22 THEN 'Currrency'
                     WHEN 23 THEN 'ForPrice'
                     WHEN 24 THEN 'ExRate'
WHEN 25 THEN 'QtyRecieved'
WHEN 26 THEN 'OnHand'
WHEN 27 THEN 'Reserved'
WHEN 28 THEN 'Ship'
WHEN 29 THEN 'Available'
WHEN 30 THEN 'ClearedBond'
WHEN 31 THEN 'OnOffer'
WHEN 32 THEN 'IsLinkedQuotes'
WHEN 33 THEN 'Transferred'
WHEN 34 THEN 'LotReportId'
WHEN 35 THEN 'VatReleased'
                     WHEN 0 THEN 'Cust' ELSE 'Cust' END)
END
ELSE
BEGIN

DECLARE @ID int
DECLARE @Name varchar(1000)
DECLARE sortcol CURSOR
STATIC FOR
SELECT l.ID,l.[Name] FROM @SortColumnMulti l;
OPEN sortcol

IF @@CURSOR_ROWS > 0
BEGIN
FETCH NEXT FROM sortcol INTO @ID,@Name
WHILE @@Fetch_status = 0
BEGIN

print @Colname

SET @Colname = ISNULL(@Colname,'') +
(CASE WHEN @ID = 0 THEN 'Cust ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 1 THEN 'SO ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 2 THEN 'Cust ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 3 THEN 'CustDesc ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 4 THEN 'SP ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 5 THEN 'StockDesc ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 6 THEN 'Category ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 7 THEN 'Price ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 8 THEN 'wh ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 9 THEN 'whdesc ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 10 THEN 'REG ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 11 THEN 'LOT ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 12 THEN 'IM ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 13 THEN 'Brandname ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 14 THEN 'PackageSize ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 15 THEN 'OriginCountry ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 16 THEN 'Terms ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 17 THEN 'Halaalname ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 18 THEN 'LotExpiryDate ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 19 THEN 'GRNDate ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 20 THEN 'WKSStore ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 21 THEN 'VETReleaseDate ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 22 THEN 'Currrency ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 23 THEN 'ForPrice ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 24 THEN 'ExRate ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 25 THEN 'QtyRecieved ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 26 THEN 'OnHand ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 27 THEN 'Reserved ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 28 THEN 'Ship ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 29 THEN 'Available ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 30 THEN 'ClearedBond ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 31 THEN 'OnOffer ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 32 THEN 'IsLinkedQuotes ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 33 THEN 'Transferred ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 34 THEN 'LotReportId ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
WHEN @ID = 35 THEN 'VatReleased ' + (CASE WHEN @Name = 'desc' THEN 'desc' ELSE '' END) + ','
ELSE ''
END)

FETCH NEXT FROM sortcol INTO @ID,@Name
END
END
CLOSE sortcol
DEALLOCATE sortcol
SET NOCOUNT OFF

set @Colname = (SELECT
REVERSE(
STUFF(
REVERSE(LTRIM(RTRIM(@Colname))),
1,
CASE WHEN SUBSTRING((REVERSE(LTRIM(RTRIM(@Colname)))), 1, 1) = ',' THEN 1 ELSE 0 END,
''
)
))
END

print @Colname


SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT LotReportId, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + (CASE WHEN (select COUNT(*) from @SortColumnMulti) = 0 THEN ISNULL(@SortDir,'desc') ELSE '' END) + ') AS R FROM #TEMP) AS A WHERE A.LotReportId = #TEMP.LotReportId'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
ORDER BY [RowNumber]

DROP TABLE #TEMP
END
GO