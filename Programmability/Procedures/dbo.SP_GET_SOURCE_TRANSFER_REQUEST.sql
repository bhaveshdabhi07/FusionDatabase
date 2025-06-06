SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_SOURCE_TRANSFER_REQUEST]
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as  Varchar(8000),
@SourceSerialNumber as varchar(5000),
@PigtailSerialNumber as varchar(5000),
@FromContainer as Nvarchar(max),
@InContainer as Nvarchar(max),
@DateRequestedStart as Datetime,
@DateRequestedEnd as Datetime,
@RequiredCompleteDateStart as Datetime,
@RequiredCompleteDateEnd as Datetime,
@UserID as int,
@RoleID AS int,
@StatusID AS int
as
BEGIN
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-04-20
Last modified by  :     Mubin Saiyed
Last modified     :     added Status box query
Comments          :     

***************************************************************************/

--if @Start IS NULL Set @Start = 0

--if @Length IS NULL Set @Length = 2147483647

--if @SortDir IS NULL Set @SortDir = 'desc'

--if @SortColumn IS NULL Set @SortColumn = 0

SELECT outtbl.* into #tmptbl
FROM (
SELECT
COUNT (*) OVER () AS ROW_COUNT,
ROW_NUMBER() OVER (ORDER BY
CASE WHEN @SortOrder = 'asc' AND @SortBy = 1 THEN B.DateRequested END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 1 THEN B.DateRequested END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 2 THEN B.RequiredCompleteDate END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 2 THEN B.RequiredCompleteDate END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 3 THEN B.SourceSerialNumber END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 3 THEN B.SourceSerialNumber END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 4 THEN B.PigtailSerialNumber END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 4 THEN B.PigtailSerialNumber END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 5 THEN B.FromContainerName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 5 THEN B.FromContainerName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 6 THEN B.InContainerName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 6 THEN B.InContainerName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 7 THEN B.SourceType END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 7 THEN B.SourceType END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 8 THEN B.Activity END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 8 THEN B.Activity END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 9 THEN B.DateOfMeasurement END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 9 THEN B.DateOfMeasurement END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 10 THEN B.ReceiptOfPigtail END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 10 THEN B.ReceiptOfPigtail END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 11 THEN B.PigtailTransferedContainerName END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 11 THEN B.PigtailTransferedContainerName END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 12 THEN B.NewSourceTagRequired END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 12 THEN B.NewSourceTagRequired END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 13 THEN B.SourceHolderTested END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 13 THEN B.SourceHolderTested END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 14 THEN B.TestedSerialNo END,
CASE WHEN @SortOrder = 'desc' AND @SortBy = 14 THEN B.TestedSerialNo END desc,
CASE WHEN @SortOrder = 'asc' AND @SortBy = 0 THEN B.SourceTransferRequestID END desc
--DateCreated
) AS [Key],*
FROM 
( 
select 
h.SourceTransferRequestID,
h.DateRequested,
h.RequiredCompleteDate,
h.SourceSerialNumber,
sn.Additional4 SourceSerialNumberName,
h.PigtailSerialNumber,
pn.Additional2 PigtailSerialNumberName,
h.FromContainer,
sc.Value as FromContainerName,
h.InContainer,
scf.Value as InContainerName,
h.SourceType,
h.Activity,
h.DateOfMeasurement,
h.ReceiptOfPigtail,
h.PigtailTransferedContainer,
pc.Value as PigtailTransferedContainerName,
h.NewSourceTagRequired,
h.SourceHolderTested,
h.TestedSerialNo,
h.SourceTransferStatus,
ts.Value SourceTransferStatusName
from SourceTransferRequest h
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') sc
on h.FromContainer = sc.LinkLookupID 
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') scf
on h.InContainer = scf.LinkLookupID 
left join (select LinkLookupID,Value from LinkLookup where Class='StockContainer') pc
on h.PigtailTransferedContainer = pc.LinkLookupID 
left join (select LineID,Additional4 from AccMANUFACTURE_MATERIALS) sn
on h.SourceSerialNumber = sn.LineID 
left join (select LineID,Additional2 from AccMANUFACTURE_MATERIALS) pn
on h.PigtailSerialNumber = pn.LineID 
left join (select LookupID,Value from Lookup where Class='SourceTransferStatus') ts
on h.SourceTransferStatus = ts.LookupID 
where
(@SourceSerialNumber IS NULL OR h.SourceSerialNumber LIKE '%'+@SourceSerialNumber+'%') AND
(@PigtailSerialNumber IS NULL OR h.PigtailSerialNumber LIKE '%'+@PigtailSerialNumber+'%') AND
(@FromContainer = '0' OR CharIndex(','+convert(varchar,h.FromContainer)+',',','+@FromContainer+',')>0) AND
(@InContainer = '0' OR CharIndex(','+convert(varchar,h.InContainer)+',',','+@InContainer+',')>0) AND
(@DateRequestedStart IS NULL OR CAST(h.DateRequested as date) >= CAST(@DateRequestedStart as date)) AND
(@DateRequestedEnd IS NULL OR CAST(h.DateRequested as date) <= CAST(@DateRequestedEnd as date)) AND
(@RequiredCompleteDateStart IS NULL OR CAST(h.RequiredCompleteDate as date) >= CAST(@RequiredCompleteDateStart as date)) AND
(@RequiredCompleteDateEnd IS NULL OR CAST(h.RequiredCompleteDate as date) <= CAST(@RequiredCompleteDateEnd as date))
) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@Length + @Start) OR @Length = -1)
AND (@StatusID IS NULL OR C.SourceTransferStatus = @StatusID)

DECLARE @StatusTotals as Table
(
[StatusID] INT,
[Value] Decimal(18,2),
[Status] varchar(8000),
[Count] int,
[Color] varchar(100),
[Position] int
)

--Get hours based on timesheet status
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])
SELECT L.LookupID,
isnull(T.Value,0) as [Value],
L.[Value] as [Status],
isnull(T.RecCount,0)
FROM [Lookup] L
LEFT JOIN ( SELECT T.SourceTransferStatus, 0 as [Value], T.SourceTransferStatusName [Status] , COUNT(T.SourceTransferRequestID) as [RecCount]
FROM #tmptbl T
GROUP BY T.SourceTransferStatus, T.SourceTransferStatusName
) T
ON L.LookupID = T.SourceTransferStatus
WHERE L.[Class] = 'SourceTransferStatus'

--Get Total time
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])
SELECT 0, 0 as [Value], 'Total' , Count(T.SourceTransferRequestID) as [RecCount]
FROM #tmptbl T


Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='SourceTransferStatus' and isListStatus=1 AND ISNULL(isHidden,0)<>1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='SourceTransferStatus' and isListStatus=1 AND ISNULL(isHidden,0)<>1
END

--Set colours and positions:
UPDATE @StatusTotals SET
Position = isnull(SVC.Position,-10 ),
Color = isnull(SVC.Color ,'#000000')
FROM @StatusTotals ST
LEFT JOIN @StatusViewColumn SVC
ON ST.StatusID = SVC.StatusID

DELETE FROM @StatusTotals where Position = -10
SELECT * FROM @StatusTotals ORDER BY Position

END
GO