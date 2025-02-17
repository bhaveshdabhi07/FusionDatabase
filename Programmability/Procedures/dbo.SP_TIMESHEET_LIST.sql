SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TIMESHEET_LIST]
(@Start AS INT,
@Length AS INT,        
@SortBy as int ,        
@SortOrder as  Varchar(8000),        
@RoleID AS INT,        
@UserID AS INT,        
@StaffID AS INT,        
@IsAdmin AS bit,        
@IsClient AS bit,        
@EntityID AS INT,        
@IsRestrict AS bit,        
@FromDate AS DATETime,        
@ToDate AS DATETime,        
@CompanyName AS  Varchar(8000),        
@ProjectName AS  Varchar(8000),        
@ProjectID AS  int,        
@ModuleName AS  Varchar(8000),        
@UserName AS  Varchar(8000),        
@ReferenceNo AS  Varchar(8000),        
@Statuses AS  Varchar(8000),        
@BillingStatusIDs AS  Varchar(8000),        
@Tasks AS  Varchar(8000),        
@SubTasks AS  Varchar(8000),    
@UserIDArray  AS  Varchar(8000),
@PageType nvarchar(max)=null,
@BillPeriodStart AS DATETime,        
@BillPeriodEnd AS DATETime,
@Divisions AS  Varchar(8000) = null,
@ProjectManagerIds AS  Varchar(8000) = null,
@SystemID as  Varchar(8000),
@SalesRegionIDs AS  Varchar(8000) 
)        
AS        

--Re-created by : Hal Fynn        
--Re-created date : 2020/03/09 16:51        
--Modified by : Bhavesh Dabhi
--Last modified : 10-08-2021
--Comments    : Added filter for status selected for user  

--DECLARE @Start AS INT = 0        
--DECLARE @Length AS INT =1000000        
--DECLARE @SortBy as int =10        
--DECLARE @SortOrder as  Varchar(8000) = 'DESC'        
--DECLARE @RoleID AS INT =16       
--DECLARE @UserID AS INT =352 --< the user running the report        
--DECLARE @StaffID AS INT      = 351   
--DECLARE @IsAdmin AS bit  =0        
--DECLARE @IsClient AS bit    = 0     
--DECLARE @EntityID AS INT       =0   
--DECLARE @IsRestrict AS bit        = 0
--DECLARE @FromDate AS DATEtime  ='2020-01-14'      
--DECLARE @ToDate AS DATEtime ='2020-09-20'       
--DECLARE @CompanyName AS  Varchar(8000)        
--DECLARE @ProjectName AS  Varchar(8000)        
--DECLARE @ModuleName AS  Varchar(8000)        
--DECLARE @UserName AS  Varchar(8000)        
--DECLARE @ReferenceNo AS  Varchar(8000)        
--DECLARE @Statuses AS  Varchar(8000)         = ''
--DECLARE @BillingStatusIDs AS  Varchar(8000)    = ''    
--DECLARE @Tasks AS  Varchar(8000)        
--DECLARE @SubTasks AS  Varchar(8000)  
--DECLARE @UserIDArray as varchar(max) = '3713,3631,3670,178,570,3728,3559,3699,192,194,3102,3434,198,3561,3669,3208,231,235,3322,265,3569,3705,3665,2037,3421,964,3405,3288,3740,3498,3305,3535,3435,3596,352,1992,3694,3299,3514,378,3422,955,3327,3650,388,3676,3633,3521,3324,3190,3510,3479,416,581,3779,3767,2018,3536,3432,3588,3552,871,3090,456,3344,3547,3376,461,763,3297,3560,3638,3528'
--DECLARE @ProjectID AS  int = 0

IF @Length = -1 Set @Length = 2147483647        
        
      
DECLARE @TimesheetStatus  TABLE
(
	StatusID int
)

insert into @TimesheetStatus
select LookupID from ClientUserConfig where Type = 'TimesheetStatusFilter' AND UserID = @UserID 
   
SELECT ud.DivisionID INTO #UserDivisions FROM UserDivisions ud
join Lookup lk ON ud.DivisionID=lk.LookupID
WHERE lk. Class = 'Divisions' and ud.UserID=@UserID
Declare @UserDivisionCount int=(select count(1) from #UserDivisions)
        
/******************************************************************************************        
Get the timesheet details:        
******************************************************************************************/        
SET @FromDate = convert(varchar,@FromDate ,111) + ' 00:00:00'        
SET @ToDate = DATEADD(day,1,@ToDate)       
   
Declare @PostedID int=(select top 1 LookupID from Lookup where Class='DevApptStatus' and Value='Posted')
SELECT TimesheetID DevApptID,userid,Date into #PostedTimesheet
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY TimesheetID ORDER BY Date DESC) AS rn
    FROM TimesheetStatusLog where StatusID=@PostedID
) t
WHERE rn = 1;

Declare @AuthID int=(select top 1 LookupID from Lookup where Class='DevApptStatus' and Value='Authorised')
Declare @DecID int=(select top 1 LookupID from Lookup where Class='DevApptStatus' and Value='Declined')
SELECT TimesheetID DevApptID,userid,Date,OnlineApprover into #AuthTimesheet
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY TimesheetID ORDER BY Date DESC) AS rn
    FROM TimesheetStatusLog where StatusID=@AuthID or StatusID=@DecID
) t
WHERE rn = 1;

SELECT * INTO #TSDetails        
FROM        
(        
select        
NULL as [TotalHours],        
T.EntityID,        
T.DevApptID,        
T.OutOfSpec,        
T.NeedInvoice,        
T.TimesheetDate,        
T.DeveloperID,        
T.ProjectID,        
T.ModuleID,     
T.ProjectStatus  as [ProjectStatus],        
T.HoursDone,        
T.ProjectTypeID,        
T.EntityContactID,        
T.InvoiceID,        
T.JobTaskID,        
T.JobTaskname,        
T.Jobname,        
T.Approved,        
T.Billed,        
T.InvoiceNo,        
T.CapturedDate,        
T.Declined,        
T.UniqueGroupID,        
T.TimesheetID,        
T.ProjectName,        
T.ModuleName,          
ISNULL(T.Firstname + ' ', '') + ISNULL(T.Surname, '') as [UserName],        
T.Company as [EntityName],        
ISNULL(T.ClientActivityListID,0) as [ClientActivityListID],        
ISNULL(T.ClientActivityListItemID,0) as [ClientActivityListItemID],        
T.ClientActivityName as [ClientActivityName],        
T.ClientActivityItemName as [ClientActivityItemName],        
T.Description as [Description],        
T.ReferenceNo  as [ReferenceNo],        
T.Status as [Status],    
T.ProjectNum,        
T.ProjectType as [ProjectType],        
T.ProjectManagers as [ProjectManagers],        
T.ProjectManagerIDs as [ProjectManagerIDs],   
T.ManagerWithImages,
T.StaffPosition,        
T.BillingStatusName as [BillingStatus],  
ISNULL((select ISNULL(Color,'#000000') from StatusAttribute where ForeignID = T.BillingStatusID),'#000000') as BillingStatusColor,
T.StaffPicture as [StaffImage],        
T.StaffNum as [EmployeeNo],        
isnull(T.DevApptStatus,0) as [DevApptStatusID],        
(select top 1 IPAddress + ' | ' + (ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')) + ' | ' + Convert(varchar,Date,120) from TimesheetStatusLog left join EntityContact ec on OnlineApprover = ec.EntityContactID where TimesheetID = T.DevApptID order by date desc) as OnlineAuthorize,        
T.Location,
(select COUNT(*) from EntityDocument where TimesheetID = T.TimesheetID) as TSDocument,
(select TOP 1 Date from TimesheetStatusLog where TimesheetID = T.DevApptID order by Date desc) as DateChanged,
ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserId AND StatusID = T.DevApptStatus AND isListStatus = 1 AND ClassType = 'DevApptStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = T.DevApptStatus AND isListStatus = 1 AND ClassType = 'DevApptStatus'),'#000000')) as StatusColor,
T.StartTime,
T.EndTime,
T.HRLocationName,
isnull(OU.FirstName,'')+' '+isnull(OU.Surname,'') PostedByName,
OS.StaffPicture PostedByImage,
OT.Date PostedByDate,
IIF(PU.UserID is null,isnull(EC.FirstName,'')+' '+isnull(EC.Surname,''),isnull(PU.FirstName,'')+' '+isnull(PU.Surname,'')) ReviewedByName,
PS.StaffPicture ReviewedByImage,
PT.Date ReviewedByDate
from V_TIMESHEET_LIST T
left join #UserDivisions UD on T.DivisionID=UD.DivisionID
left join #PostedTimesheet OT on t.DevApptID=OT.DevApptID
left join Users OU on OU.UserID=OT.userid
left join Staff OS on OU.StaffID=OS.StaffID
left join #AuthTimesheet PT on t.DevApptID=PT.DevApptID
left join Users PU on PU.UserID=PT.userid
left join Staff PS on PU.StaffID=PS.StaffID
left join EntityContact EC on EC.EntityContactID=PT.OnlineApprover
WHERE (T.TimesheetDate BETWEEN @FromDate AND @ToDate OR (@FromDate IS NULL AND @ToDate IS Null))   
AND (@UserDivisionCount=0 OR UD.DivisionID is not null)
AND (@BillPeriodStart IS NULL OR CAST(T.TimesheetDate as date) >= CAST(@BillPeriodStart as date))
AND (@BillPeriodEnd IS NULL OR CAST(T.TimesheetDate as date) <= CAST(@BillPeriodEnd as date))
AND (@EntityID IS NULL OR isnull(@EntityID,0) IN ( 0, T.EntityID))    
AND (@CompanyName IS NULL OR (isnull(T.Company,'') like  '%' +isnull(@CompanyName,'')  + '%'))        
AND (@ProjectName IS NULL OR (isnull(T.ProjectName,'') like  '%' +isnull(@ProjectName,'')  + '%' OR isnull(T.ProjectNum,'') like  '%' +isnull(@ProjectName,'')  + '%'))       
AND (ISNULL(@ProjectID,0) = 0 OR T.ProjectID = @ProjectID)        
AND (@ModuleName IS NULL OR isnull(T.ModuleName,'') like  '%' +isnull(@ModuleName,'')  + '%')        
AND (@UserName IS NULL OR ISNULL(T.Firstname + ' ', '') + ISNULL(T.Surname, '') like   '%' +isnull(@UserName,'')  + '%')
AND (@ReferenceNo IS NULL OR isnull(T.ReferenceNo,'') like  '%' +isnull(@ReferenceNo,'')  + '%')        
AND (@Statuses IS NULL OR isnull(T.Status,'') like  '%' +isnull(@Statuses,'')  + '%')
AND (CHARINDEX( ','+ convert(varchar,isnull(T.NeedInvoice,0)) + ',' , ',' + isnull(@BillingStatusIDs,'') + ',',0)  > 0 OR  isnull(@BillingStatusIDs,'') = '')        
AND (CHARINDEX( ','+ convert(varchar,isnull(T.DivisionID,0)) + ',' , ',' + isnull(@Divisions,'') + ',',0)  > 0 OR  isnull(@Divisions,'') = '')        
AND (CHARINDEX( ','+ convert(varchar,isnull(T.ClientActivityName,0)) + ',' , ',' + isnull(@Tasks,'') + ',',0)  > 0 OR  isnull(@Tasks,'') = '')        
AND (CHARINDEX( ','+ convert(varchar,isnull(T.ClientActivityItemName,0)) + ',' , ',' + isnull(@SubTasks,'') + ',',0)  > 0 OR  isnull(@SubTasks,'') = '')      
AND (CHARINDEX( ','+ convert(varchar,isnull(T.foruserid,0)) + ',' , ',' + isnull(@UserIDArray,'') + ',',0)  > 0 OR  isnull(@UserIDArray,'') = '') 
AND (CHARINDEX( ','+ convert(varchar,isnull(T.HRLocation,0)) + ',' , ',' + isnull(@SalesRegionIDs,'') + ',',0)  > 0 OR  isnull(@SalesRegionIDs,'') = '')  
AND (isnull(@SystemID,'')='' OR CAST(T.TimesheetID as varchar(50)) like  '%' +isnull(@SystemID,'')  + '%') 
--AND ((select COUNT(*) from @TimesheetStatus) = 0 OR T.DevApptStatus IN (select StatusID from @TimesheetStatus))
AND (
    ISNULL(@ProjectManagerIds, '') = ''
    OR EXISTS (
        SELECT 1
        FROM SplitString(@ProjectManagerIds, ',') AS pmid
        WHERE ',' + T.ProjectManagerIDs + ',' LIKE '%,' + pmid.Item + ',%'
    )
)
AND CASE WHEN @IsAdmin = 1 THEN 1 ELSE --< Admin user, so show all timesheets        
--CASE WHEN ThisPM.StaffID is not null THEN 1 ELSE  --< Project Manager, so show all timesheets for this PM's projects        
CASE WHEN @IsClient = 1 AND isnull(@EntityID,0) = isnull(T.EntityID,0) THEN 1 ELSE --< Client user, so show all timesheets for that client only        
CASE WHEN @IsRestrict = 1 AND  (@UserID = isnull(T.DeveloperID,0)        
or T.ProjectID in (select ProjectID from ProjectManagers where StaffID=@StaffID)) THEN 1 ELSE --< Timehseet approver, so show all timesheets approvable by this user        
CASE WHEN t.DeveloperID IN (select UserID from OnlineTimesheetApproval where ForUserID = @UserID) or @UserID = isnull(T.DeveloperID,0) THEN 1 --< No special permissions, so just show this user's timesheets only        
END        
END        
END        
--END        
  END = 1        
)A                                  
        
/******************************************************************************************        
Get the timesheet details:        
******************************************************************************************/        
SELECT        
*,        
(SELECT count(DevApptID) FROM #TSDetails) as [RowCount]        
FROM #TSDetails        
order by        
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'        
            THEN EntityName  END ASC,        
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'        
            THEN EntityName END DESC,        
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'        
            THEN ProjectName END ASC,        
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'        
            THEN ProjectName END DESC,        
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'        
            THEN ModuleName END ASC,        
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'        
            THEN ModuleName END DESC,        
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'        
            THEN ClientActivityName END ASC,        
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'        
            THEN ClientActivityName END DESC,        
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'        
            THEN ClientActivityItemName END ASC,        
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'        
            THEN ClientActivityItemName END DESC,        
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'        
            THEN ReferenceNo END ASC,        
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'        
            THEN ReferenceNo END DESC,        
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'        
            THEN BillingStatus  END ASC,        
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'        
            THEN BillingStatus END DESC,        
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'        
            THEN Status END ASC,        
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'        
            THEN Status END DESC,        
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'        
            THEN TimesheetDate END ASC,        
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'        
            THEN TimesheetDate END DESC,        
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'        
        THEN UserName  END ASC,        
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'        
            THEN UserName  END DESC,        
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'        
            THEN HoursDone END ASC,        
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'        
            THEN HoursDone END DESC,        
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'        
            THEN ProjectType END ASC,        
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'        
            THEN ProjectType END DESC,        
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'        
            THEN ProjectManagers END ASC,        
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'        
            THEN ProjectManagers END DESC,        
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'        
            THEN StaffPosition END ASC,        
CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'        
            THEN StaffPosition END DESC, 
CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'        
            THEN EmployeeNo  END ASC,        
CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'        
            THEN EmployeeNo END DESC,               
CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'        
            THEN ProjectNum  END ASC,        
CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'        
            THEN ProjectNum END DESC, 
CASE WHEN @SortBy = 22 AND @SortOrder = 'ASC'        
            THEN  CapturedDate END ASC,        
      CASE WHEN @SortBy = 22 AND @SortOrder = 'DESC'        
            THEN CapturedDate END DESC, 
CASE WHEN @SortBy = 25 AND @SortOrder = 'ASC'        
            THEN TimesheetID  END ASC,        
      CASE WHEN @SortBy = 25 AND @SortOrder = 'DESC'        
            THEN TimesheetID END DESC, 
CASE WHEN @SortBy = 0          
            THEN CapturedDate END DESC        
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
LEFT JOIN ( SELECT T.DevApptStatusID, Sum(isnull(T.HoursDone,0)) as [Value], T.[Status] , Count(T.DevApptStatusID) as [RecCount]        
FROM #TSDetails T        
GROUP BY T.DevApptStatusID, T.[Status]        
) T        
ON L.LookupID = T.DevApptStatusID        
WHERE L.[Class] = 'DevApptStatus'  
AND ((select COUNT(*) from @TimesheetStatus) = 0 OR L.LookupID IN (select StatusID from @TimesheetStatus))
        
--Get Total time        
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])        
SELECT 0, Sum(isnull(T.HoursDone,0)) as [Value], 'Total Time' , Count(T.NeedInvoice) as [RecCount]        
FROM #TSDetails T        
        
        
--Get Ovetime:        
DECLARE @TSStats as TABLE        
(        
ID varchar(50),        
StaffID int,        
UserID int,        
BU varchar(2000),        
StaffMember varchar(2000),        
StartDate date,        
Teminated date,        
minHrs float,        
BillHrs float,        
NonBillHrs float,        
TOHrs float,        
TravelHrs float,        
TotalHrs float,        
Variance float,        
OTHrs float,        
OTAvg float,        
Util float,        
Ratio float        
)        
INSERT INTO @TSStats        
EXEC [SP_API_RPT_TimesheetUtilization] @UserID, @FromDate, @ToDate,'','','','','','',0        
DELETE FROM @TSStats WHERE USERID not in (SELECT DeveloperID FROM #TSDetails)        
        
        
        
--Get Overtime hours        
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])        
SELECT -1, Sum(isnull(T.OTHrs,0)) as [Value], 'Total Overtime Hours' ,0 as [RecCount]        
FROM @TSStats T        
        
        
--Get Standard hours        
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])        
SELECT -2, Sum(isnull(T.TotalHrs,0) - isnull(T.OTHrs,0) - isnull(T.TOHrs,0) -isnull(T.TravelHrs,0)) as [Value], 'Total Standard Hours' ,0 as [RecCount]        
FROM @TSStats T        
        
--Get Travel hours        
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])        
SELECT -3, Sum(isnull(T.TravelHrs,0)) as [Value], 'Total Travel Hours' ,0 as [RecCount]        
FROM @TSStats T        
        
Declare @StatusViewColumn Table        
(        
StatusID int,        
Color nvarchar(max),        
Position int        
)        
        
insert into @StatusViewColumn        
select StatusID,StatusColor,Position from StatusViewColumn        
where UserID=@UserID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0)<>1        
         
Declare @UserCount int=0        
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)        
if @UserCount = 0        
BEGIN        
insert into @StatusViewColumn        
select StatusID,StatusColor,Position from StatusViewColumn        
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0)<>1        
END        
        
--Set colours and positions:        
UPDATE @StatusTotals SET        
Position = isnull(SVC.Position,-10 ),        
Color = isnull(SVC.Color ,'#000000')        
FROM @StatusTotals ST        
LEFT JOIN @StatusViewColumn SVC        
ON ST.StatusID = SVC.StatusID        
        
DELETE FROM @StatusTotals where Position = -10        
SELECT 
StatusID,        
isnull(Value,0) Value,        
Status,        
isnull(Count,0) Count,        
Color,        
Position
FROM @StatusTotals ORDER BY Position        
        
        
        
/******************************************************************************************        
Get the timesheet graph totals:        
******************************************************************************************/        
SELECT        
StaffMember as [Username],        
CAST(Sum(isnull(T.TotalHrs,0) - isnull(T.OTHrs,0) - isnull(T.TOHrs,0)  -isnull(T.TravelHrs,0)) AS Decimal(18,2)) as [StandardHours],        
CAST(Sum(isnull(T.OTHrs,0)) AS Decimal(18,2))  as [OvertimeHours]        
--,Sum(isnull(T.TravelHrs,0) )  as [TravelHours]        
--,Sum(isnull(T.TOHrs,0) )  as [TimeOffHours]        
FROM   @TSStats T        
GROUP BY [StaffMember]        
        
/******************************************************************************************        
Clean up:        
******************************************************************************************/        
DROP TABLE #TSDetails
GO