SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ATTACH_QUOTE]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@EntityID as int,
@DocID bigint
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2024/05/20	
--Modified by : 
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

DECLARE @QuoteCompletedStatus varchar(50) = (select (CASE WHEN SettingValue = '' THEN 'Completed' ELSE SettingValue END) from SystemSetting where SettingName = 'QUOTE_COMPLETE_STATUS')

IF OBJECT_ID(N'tempdb..#QuoteList', 'U') IS NOT NULL BEGIN DROP TABLE #QuoteList END
CREATE TABLE #QuoteList
(
ID int Identity(1,1),
DocID bigint,
DocDate datetime,
TotalIncl decimal(18,2)
)

INSERT INTO #QuoteList
SElect DISTINCT
qtmaster.DocID,
qtmaster.DateCreated,
SUM(ISNULL(qtitem.PriceEx,0) * ISNULL(qtitem.Qty,0) * ((100 - (ISNULL(qtitem.DiscPerc,0))) / 100)* ((CASE WHEN qtitem.TaxTypeID IS NULL THEN ISNULL(TT.TaxPercentage,ISNULL(TTT.TaxPercentage,0)) ELSE ISNULL(qtitem.Tax,0) END) / 100 + 1)) as TotalIncl
From COST_ESTIMATE_MASTER qtmaster
join  Entity ent
on qtmaster.EntityID = ent.EntityID
left join COST_ESTIMATE_DETAIL qtitem
on qtmaster.DocID = qtitem.DocID
LEFT JOIN AccTaxType TT 
	ON ent.TaxTypeID = TT.TaxTypeID 
LEFT JOIN AccTaxType TTT 
	ON  TTT.IsDefault = 1 
where qtmaster.EntityID = @EntityID AND qtmaster.DocStatus = @QuoteCompletedStatus AND qtmaster.DocID != @DocID
group by qtmaster.DocID,qtmaster.DateCreated


select * from #QuoteList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir = 'asc'
THEN DocID END ASC,
  CASE WHEN @SortColumn = 0 AND @SortDir = 'desc'
THEN DocID END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN DocID END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN DocID END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN DocDate END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN DocDate END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN TotalIncl END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN TotalIncl END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #QuoteList

END
GO