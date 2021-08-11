SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE procedure [dbo].[SP_Unsold_Report]
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@DestinationId as Nvarchar(max),
@BrandId as Nvarchar(max),
@HalaalId as Nvarchar(max),
@CountryId as Nvarchar(max),
@IMNumber as  Nvarchar(max),
@ContainerNo as  Nvarchar(max),
@ETAStartDate as Datetime,
@ETAEndDate as Datetime,
@UnsoldReportIDs as  Nvarchar(max),
@CustomerName as  Nvarchar(max),
@StockCode as  Nvarchar(max)
as

/***************************************************************************
Created by        :     MUBIN SAIYAD
Created date      :     2020-02-03
Last modified by  :     BHAVESH DABHI
Last modified     :     2020-06-16
Comments          :     Added filter for Stock code and description

***************************************************************************/

Begin


if @Start IS NULL Set @Start = 0

if @Length IS NULL Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.UnsoldReportID END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.UnsoldReportID END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.IMNumber END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.IMNumber END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.Destinationname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.Destinationname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.Brandname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.Brandname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.PackagingSize END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.PackagingSize END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Halaalname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Halaalname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Countryname END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Countryname END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.SellingPrice END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.SellingPrice END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.SOQuantity END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.SOQuantity END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 10 THEN B.ContainerNo END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 10 THEN B.ContainerNo END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 11 THEN B.ETA END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 11 THEN B.ETA END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 12 THEN B.StockCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 12 THEN B.StockCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 13 THEN B.StockDescription END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 13 THEN B.StockDescription END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 14 THEN B.IsLinkedQuotes END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 14 THEN B.IsLinkedQuotes END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 15 THEN B.Available END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 15 THEN B.Available END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 16 THEN B.OnOffer END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 16 THEN B.OnOffer END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 17 THEN B.SellingPrice END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 17 THEN B.SellingPrice END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 18 THEN B.Delivered END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 18 THEN B.Delivered END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 19 THEN B.ExStore END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 19 THEN B.ExStore END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 20 THEN B.Transferred END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 20 THEN B.Transferred END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 21 THEN B.CustomerCode END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 21 THEN B.CustomerCode END desc,
CASE WHEN @SortDir = 'asc' AND @SortColumn = 22 THEN B.CustomerName END,
CASE WHEN @SortDir = 'desc' AND @SortColumn = 22 THEN B.CustomerName END desc
--DateCreated
) AS [Key],*
FROM 
( 
select ur.UnsoldReportID,IMNumber,ur.Description,dt.Value Destinationname,ur.Destination,
bd.Value Brandname,ur.Brand,ur.PackagingSize,
hl.Value Halaalname,ur.Halaal,ur.OriginCountry,ct.Value Countryname,
CASE WHEN LTRIM(RTRIM(ISNULL(ur.SellingPrice,'0'))) = '' THEN '0' ELSE LTRIM(RTRIM(ISNULL(ur.SellingPrice,'0'))) END as SellingPrice
,ur.SOQuantity,ur.ContainerNo,ur.ETA,ur.StockID,stk.StockCode,
stk.StockDescription,ur.Available,ur.OnOffer,ISNULL(ur.Delivered,0) as Delivered,ISNULL(ur.ExStore,0) as ExStore,ISNULL(ur.Transferred,0) as Transferred,
(CASE WHEN (select COUNT(*) from COST_ESTIMATE_DETAIL join Hume_QuoteReportMapping on LineID = QuoteLineID where ReportLineID = ur.UnsoldReportID AND ReportType = 4) > 0 THEN CONVERT(bit,1) ELSE CONVERT(bit,0) END) as IsLinkedQuotes,
ur.CustomerCode,ur.CustomerName
from UnsoldReport ur
left join AccStock stk on ur.StockID = stk.StockID
left join (select LookupID,Value from Lookup where Class='City') dt
on ur.Destination = dt.LookupID 
left join (select LookupID,Value from Lookup where Class='Brand') bd
on ur.Brand = bd.LookupID 
left join (select LookupID,Value from Lookup where Class='Halaal') hl
on ur.Halaal = hl.LookupID 
left join (select LookupID,Value from Lookup where Class='Country') ct
on ur.OriginCountry = ct.LookupID 
where
(@DestinationId = '0' OR CharIndex(','+convert(varchar,ur.Destination)+',',','+@DestinationId+',')>0) AND
(@BrandId = '0' OR CharIndex(','+convert(varchar,ur.Brand)+',',','+@BrandId+',')>0) AND
(@HalaalId = '0' OR CharIndex(','+convert(varchar,ur.Halaal)+',',','+@HalaalId+',')>0) AND
(@CountryId = '0' OR CharIndex(','+convert(varchar,ur.OriginCountry)+',',','+@CountryId+',')>0) AND
(@UnsoldReportIDs = '0' OR CharIndex(','+convert(varchar,ur.UnsoldReportID)+',',','+@UnsoldReportIDs+',')>0) AND
(@IMNumber IS NULL OR ur.IMNumber like '%'+@IMNumber+'%')
and (@ContainerNo IS NULL OR ur.ContainerNo like '%'+@ContainerNo+'%')
and (@ETAStartDate IS NULL OR Cast(ur.ETA as Date)>=Cast(@ETAStartDate as Date))
and (@ETAEndDate IS NULL OR Cast(ur.ETA as Date)<=Cast(@ETAEndDate as Date))
AND (@CustomerName IS NULL OR ur.CustomerCode LIKE '%'+@CustomerName+'%' OR ur.CustomerName LIKE '%'+@CustomerName+'%')
AND (@StockCode IS NULL OR stk.StockCode LIKE '%'+@StockCode+'%' OR stk.StockDescription LIKE '%'+@StockCode+'%')
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
End
GO