SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TASK_BILLING_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as  Varchar(8000),
@RoleID AS INT,
@UserID AS INT,
@CompanyName AS  Varchar(8000),
@FromDate AS  DATETIME,
@ToDate AS DATETIME,
@BillingItem AS  Varchar(8000),
@StatusList AS  nvarchar(max),
@CreatedBy AS  nvarchar(max),
@TaskBillingIDs AS  nvarchar(max),
@Period AS  nvarchar(max)
)
AS

--created by : Bhavesh Dabhi
--created date : 2020/10/26
--Modified by : Bhavesh Dabhi
--Last modified : 2020/10/29
--Comments : Added Business unit, division and project in list

IF @Length = -1 Set @Length = 2147483647

SELECT * INTO #TSDetailsAll
FROM
(
select
T.TaskBillingID,
NULL as [Total],
T.CreatedBy,
u.FirstName +' '+ u.Surname as CreatedByName,
s.StaffPicture as CreatedByImage,
T.DateCreated,
T.EntityID,
T.EntityContactID,
e.Company as CompanyName,
ec.FirstName + ' ' +ec.Surname as ContactName,
T.StatusID,
l.Value as StatusName,
T.StockID,
stk.StockCode + ' - ' + stk.StockDescription as BillingItem,
T.Qty,
T.UnitCost,
(Case when T.Tax > 0 then (T.UnitCost * ((100 + T.Tax) / 100)) * T.Qty
else T.UnitCost * T.Qty end) TotalCost,
T.Description,
bu.Value as BusinessUnit,
[Division] = JSON_VALUE(
								REPLACE(
									(Select _ = CAST(dl.Value AS VARCHAR(max)) From EntityDivision ed Left Join Lookup dl ON ed.DivisionID = dl.LookupID Where ed.EntityID = e.EntityID FOR JSON PATH)
									,'"},{"_":"',', '),'$[0]._'),
p.ProjectNum + ' - ' +p.ProjectName as ProjectName,
T.IsCompleted,
T.IsRejected,
T.BillingDate,
T.Currency,
[ManagerWithImages] = JSON_VALUE(
								REPLACE(
									(Select _ = CAST(s.Firstname +' '+ s.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) From ProjectManagers pm Left Join Staff S ON pm.StaffID = S.StaffID Where pm.ProjectID = p.ProjectID FOR JSON PATH)
									,'"},{"_":"',', '),'$[0]._')
from TASK_BILLING_MASTER T
JOIN Users u on T.CreatedBy = u.UserID
LEFT JOIN Staff s on u.StaffID = s.StaffID
LEFT JOIN Entity e on T.EntityID = e.EntityID
LEFT JOIN EntityContact ec on T.EntityContactID = ec.EntityContactID
LEFT JOIN Lookup l on T.StatusID = l.LookupID
LEFT JOIN Lookup bu on T.BusinessUnitID = bu.LookupID
LEFT JOIN Projects p on T.ProjectID = p.ProjectID
LEFT JOIN AccStock stk on T.StockID = stk.StockID
WHERE 
(@CompanyName IS NULL OR isnull(e.Company,'') like  '%' +isnull(@CompanyName,'')  + '%')
AND (@BillingItem IS NULL OR isnull(stk.StockCode,'') like  '%' +isnull(@BillingItem,'')  + '%' OR isnull(stk.StockDescription,'') like  '%' + isnull(@BillingItem,'')  + '%')
AND (@Period IS NULL OR CHARINDEX( ','+ convert(varchar,isnull(T.BillingPeriodID,0)) + ',' , ',' + isnull(@Period,'') + ',',0)  > 0)
AND (@TaskBillingIDs IS NULL OR CHARINDEX( ','+ convert(varchar,isnull(T.TaskBillingID,0)) + ',' , ',' + isnull(@TaskBillingIDs,'') + ',',0)  > 0)
AND (@CreatedBy IS NULL OR CHARINDEX( ','+ convert(varchar,isnull(T.CreatedBy,0)) + ',' , ',' + isnull(@CreatedBy,'') + ',',0)  > 0)
AND (@FromDate IS NULL OR CAST(T.DateCreated as DATE) >= CAST(@FromDate as DATE))
AND (@ToDate IS NULL OR CAST(T.DateCreated as DATE) <= CAST(@ToDate as DATE))
)A

SELECT * INTO #TSDetails
FROM #TSDetailsAll
WHERE (@StatusList IS NULL OR CHARINDEX( ','+ convert(varchar,isnull(StatusID,0)) + ',' , ',' + isnull(@StatusList,'') + ',',0)  > 0)
/******************************************************************************************
Get the timesheet details:
******************************************************************************************/
SELECT
*,
(SELECT count(TaskBillingID) FROM #TSDetails) as [RowCount]
FROM #TSDetails
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN CompanyName  END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN CompanyName END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN ContactName END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN ContactName END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN BillingItem END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN BillingItem END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN Qty END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN Qty END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN TotalCost END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN TotalCost END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN StatusName END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN StatusName END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN DateCreated  END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN CreatedByName END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN CreatedByName END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN Description END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN Description END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN BusinessUnit END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN BusinessUnit END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN Division END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN Division END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN ProjectName END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN ProjectName END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN DateCreated END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN DateCreated END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
            THEN BillingDate END ASC,
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
            THEN BillingDate END DESC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'
            THEN DateCreated END ASC,
      CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'
            THEN DateCreated END DESC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'
            THEN Currency END ASC,
      CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'
            THEN Currency END DESC,
CASE WHEN @SortBy = 0  
            THEN DateCreated END DESC
OFFSET     @Start ROWS          --< No. of rows to skip
FETCH NEXT @Length ROWS ONLY    --< No. of rows to return

/******************************************************************************************
Get the timesheet totals:
******************************************************************************************/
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
LEFT JOIN ( SELECT T.StatusID, Sum(isnull(T.TotalCost,0)) as [Value], T.[StatusName] , Count(T.StatusID) as [RecCount]
FROM #TSDetailsAll T
GROUP BY T.StatusID, T.[StatusName]
) T
ON L.LookupID = T.StatusID
WHERE L.[Class] = 'TaskBillingStatus'

--Get Total time
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])
SELECT 0, Sum(isnull(T.TotalCost,0)) as [Value], 'Total' , Count(T.StatusID) as [RecCount]
FROM #TSDetailsAll T

Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='TaskBillingStatus' and isListStatus=1 AND ISNULL(isHidden,0)<>1
 
Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='TaskBillingStatus' and isListStatus=1 AND ISNULL(isHidden,0)<>1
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

/******************************************************************************************
Clean up:
******************************************************************************************/
DROP TABLE #TSDetails
DROP TABLE #TSDetailsAll
GO