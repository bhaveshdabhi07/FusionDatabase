SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CLAIM_RESTRICTION_CONFIG]
(@Start AS BIGINT,
@Length AS BIGINT,
@SortColumn as int ,
@SortDir as Nvarchar(max)
)
AS
BEGIN
--Created by : BHAVESH DABHI
--Created date : 2023/10/10	
--Modified by : 	
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 9223372036854775807 

Declare @Count int=0

 IF OBJECT_ID(N'tempdb..#ClaimRestrictList', 'U') IS NOT NULL BEGIN DROP TABLE #ClaimRestrictList END
CREATE TABLE #ClaimRestrictList
(
ID int Identity(1,1),
ClaimRestrictionID int,
StockID bigint,
Description varchar(5000),
UserName varchar(5000),
MaxValue money
)

INSERT INTO #ClaimRestrictList(ClaimRestrictionID,StockID,Description,UserName,MaxValue)
SElect DISTINCT
CRC.ClaimRestrictionID,
CRC.StockID,
e.StockCode + ' | ' + e.StockDescription,
STUFF((SELECT ', ' + CAST(ISNULL(pc.Firstname,'')+' '+ISNULL(pc.Surname,'') AS VARCHAR(max)) [text()]
         FROM Users pc
         WHERE CharIndex(',' + convert(varchar,pc.UserID) +',' ,  ',' + CRC.UserList + ',') > 0
         FOR XML PATH(''), TYPE) 
        .value('.','NVARCHAR(MAX)'),1,2,' ') as UserName,
CRC.MaxValue
From ClaimRestrictionConfig CRC
left join AccStock e on CRC.StockID = e.StockID

select * from #ClaimRestrictList q
order by
CASE WHEN @SortColumn = 0 AND @SortDir is null
THEN ClaimRestrictionID END DESC,
CASE WHEN @SortColumn = 1 AND @SortDir = 'asc'
THEN Description END ASC,
  CASE WHEN @SortColumn = 1 AND @SortDir = 'desc'
THEN Description END DESC,
CASE WHEN @SortColumn = 2 AND @SortDir = 'asc'
THEN MaxValue END ASC,
  CASE WHEN @SortColumn = 2 AND @SortDir = 'desc'
THEN MaxValue END DESC,
CASE WHEN @SortColumn = 3 AND @SortDir = 'asc'
THEN UserName END ASC,
  CASE WHEN @SortColumn = 3 AND @SortDir = 'desc'
THEN UserName END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

select COUNT(*) from #ClaimRestrictList

END
GO