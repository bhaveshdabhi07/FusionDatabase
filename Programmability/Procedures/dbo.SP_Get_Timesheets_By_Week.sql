SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_Timesheets_By_Week]
(@PeriodStart DateTime,
@PeriodEnd DateTime,
@EntityName varchar(8000),
@ProjectName varchar(8000),
@WorkcodeName varchar(8000),
@BatchName varchar(8000) = null,
@PositionList varchar(8000),
@UserIDArray varchar(8000),
@JobDepartmentIDArray varchar(8000),
@ApproverID int,
@Statuses AS Nvarchar(max),
@UserID int,
@Keys AS Nvarchar(max) = '0'
)
AS


--Created by :   Hal Fynn
--Created date :   2016/07/27 11:45
--Last modified by : Bhavesh Dabhi
--Last modified :   2021/08/09 15:00
--Comments : Added UserID filter for filtering statuses selected for user

/*
--Test Params
DECLARE @PeriodStart as DateTime
DECLARE @PeriodEnd as  DateTime
DECLARE @EntityName as varchar(8000)
DECLARE @ProjectName as varchar(8000)
DECLARE @WorkcodeName as varchar(8000)
DECLARE @BatchName varchar(8000)
DECLARE @PositionList as varchar(8000)
DECLARE @UserIDArray  as varchar(8000)
DECLARE @ApproverID as int
DECLARE @JobDepartmentIDArray as varchar(8000)
DECLARE @Statuses AS Nvarchar(max)
DECLARE @UserID as int
DECLARE @Keys AS Nvarchar(max)
SET @PeriodStart = '2022-02-07 00:00:00'
SET @PeriodEnd = '2022-02-13 00:00:00'
SET @EntityName = N''
SET @ProjectName = N''
SET @WorkcodeName = N''
SET @BatchName = N''
SET @PositionList = N'0'
SET @UserIDArray = N'3396,4124,607,4039,3268,713,3351,1972,3507,3352,1980,3118,2012,603,3539,750,3850,4160,3570,4032,3996,3646,3990,738,3999,794,3817,505,3314,4105,114,3311,3116,4086,726,3975,4093,4114,757,3721,2002,761,3548,4033,4118,3848,3957,4045,4095,4030,549,2005,3267,3711,3120,717,3254,4072,604,4029,819,3881,3846,3985,3357,4111,2013,2010,3266'
--SET @UserIDArray=N'0'
SET @ApproverID = 505
SET @JobDepartmentIDArray = N'0'
SET @Statuses = N'0'
SET @UserID = 505
SET @Keys = N'0'
*/


--Temporary Calendar
DECLARE @Date as DateTime
DECLARE @CalDay  TABLE
(
ID int Identity(1,1),
Calday datetime,
UserID int
)
SET @Date = @PeriodStart
WHILE @Date <= @PeriodEnd
BEGIN
INSERT INTO  @CalDay (UserID,Calday)
SELECT UserID, Convert(varchar,@Date,111) FROM Users U
WHERE  charindex( ',' + (convert(varchar,U.UserID) + ','), ',' + @UserIDArray + ',',0) > 0      

SET @Date = DateAdd(Day,1,@Date)
END

DECLARE @TimesheetStatus  TABLE
(
StatusID int
)

insert into @TimesheetStatus
select LookupID from ClientUserConfig where Type = 'TimesheetStatusFilter' AND UserID = @UserID


--Actual results
SELECT * FROM
(
	SELECT
ROW_NUMBER() OVER(order by [User Name]) as [Key],
CASE WHEN sum([AuthorisedStatusCount]) > 0 AND sum([OpenStatusCount]) =0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0
THEN 'Authorised'
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) > 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0
THEN 'Open'
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) > 0 AND sum([DeclinedStatusCount]) = 0
THEN 'Posted'
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) > 0
THEN 'Declined'
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([NotCapturedStatusCount]) = 0 AND sum([NonWorkingDay]) > 0
THEN 'No Work Days'
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0
THEN 'Not Captured'
ELSE CASE WHEN sum([AuthorisedStatusCount]) > 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) > 0  AND sum([DeclinedStatusCount]) = 0
THEN 'Posted'
ELSE 'Incomplete' END END END END END END END as ProjectStatus,
[User Name] as UserName,
AA.StaffPicture,
AA.StaffNum as EmployeeNo,
AA.Position,
AA.[UserID],
[Employee Type] as EmployeesStatus,
[Period Start] as StartDate,
[Period End] as EndDate,
convert(varchar,day([Period Start])) + '-' + CASE Month([Period Start]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec' END
+ ' to ' +
convert(varchar,day([Period End])) + '-' + CASE Month([Period End]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN 11 THEN 'Nov' WHEN 12 THEN 'Dec' END as Period,
sum([Total Time]) as HoursDone,
sum([Billable]) as BillableHrs,
sum([Non-Billable]) as NonBillableHrs,
sum([Annual Leave]) as Annual,
sum([Sick Leave]) as Sick,
sum([Public Holiday Leave]) as PublicHolidayLeave,
sum([Other Leave]) as OtherLeaves,
null as ClientHours,
replace(rtrim(
isnull(CASE WHEN sum([AuthorisedStatusCount]) > 0 THEN 'Authorised ' END,'')  +  
isnull(CASE WHEN sum([OpenStatusCount]) > 0 THEN 'Open ' END, '') +
isnull(CASE  WHEN sum([PostedStatusCount]) > 0 THEN 'Posted ' END,'') +
isnull(CASE  WHEN sum([DeclinedStatusCount]) > 0 THEN 'Declined ' END,'')), ' ' ,',') as [StatusArray],
SUM(AA.DocCount) as [TSDocument],
AA.BatchName
FROM (
                                SELECT distinct
                                T.TimesheetID,
                                T.DeveloperID as [UserID],
                                isnull(U.Firstname,'') + ' ' + isnull(U.Surname,'') as [User Name],
                                convert(varchar,CASE WHEN datepart(dw,TimesheetDate) = 2 THEN  TimesheetDate ELSE  CASE WHEN datepart(dw,TimesheetDate) = 1 THEN DateAdd(d,-6,TimesheetDate) ELSE DateAdd(d,2-datepart(dw,TimesheetDate),TimesheetDate)  END END,111) as [Period Start],
                                convert(varchar,CASE WHEN datepart(dw,TimesheetDate) > 1 THEN DateAdd(d,8- datepart(dw,TimesheetDate),TimesheetDate) ELSE  TimesheetDate  END,1) as [Period End],
                                CASE WHEN isnull(S.IsContractor,0) = 1 THEN 'Contractor' ELSE 'Permanent' END as [Employee Type],
                                isnull(HoursDone,0) as [Total Time],
                                CASE WHEN isnull(T.NeedInvoice,isnull(P.BillingStatusID,0)) = 0 THEN isnull(HoursDone,0) ELSE 0 END as [Billable],
                                CASE WHEN isnull(T.NeedInvoice,isnull(P.BillingStatusID,0)) <> 0 THEN isnull(HoursDone,0) ELSE 0 END as [Non-Billable],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%Ann%' THEN isnull(HoursDone,0) ELSE 0 END as [Annual Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%Sick%' THEN isnull(HoursDone,0) ELSE 0 END as [Sick Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName like '%holiday%' THEN isnull(HoursDone,0) ELSE 0 END as [Public Holiday Leave],
                                CASE WHEN LTRC.Value like '%Leave%' AND M.ModuleName not like '%Ann%' AND  M.ModuleName not like '%Sick%'  AND  M.ModuleName not like '%Holiday%'  THEN isnull(HoursDone,0) ELSE 0 END as [Other Leave],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Open%' THEN 1 ELSE 0 END as [OpenStatusCount],
                                CASE WHEN isnull(DAS.Value,'Open') Like '%Authorise%' THEN 1 ELSE 0 END as [AuthorisedStatusCount],
                                CASE WHEN (isnull(DAS.Value,'Open') Like '%Post%' OR
(isnull(DAS.Value,'Open') NOT Like '%Open%' AND
isnull(DAS.Value,'Open') NOT Like '%Authorise%' AND
isnull(DAS.Value,'Open') NOT Like '%Decl%')) THEN 1 ELSE 0 END as [PostedStatusCount],
CASE WHEN isnull(DAS.Value,'Open') Like '%Decl%' THEN 1 ELSE 0 END as [DeclinedStatusCount],
                                0 as [NotCapturedStatusCount],
                                0 as [NonWorkingDay],
S.StaffPicture,
S.StaffNum,
po.Value as Position,
(select COUNT(*) from EntityDocument where IsTimesheet = 1 AND TimesheetID = T.TimesheetID) as DocCount,
tb.BatchName
                                FROM Timesheet T
                                LEFT JOIN (SELECT ProjectID, BillingStatusID, ProjectNum,ProjectName FROM Projects) P
                                                ON T.ProjectID = P.ProjectID
                                LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E
                                                ON T.EntityID = E.EntityID
                                LEFT JOIN (SELECT UserID, FirstName, Surname,StaffID From Users) U
                                                ON T.DeveloperID = U.UserID
                                LEFT JOIN (SELECT StaffID, IsActive, IsContractor, JobDepartment,StaffPicture,StaffNum,position FROM Staff) S
                                                ON U.StaffID = S.StaffID
                                LEFT JOIN (SELECT ModuleID, ModuleName,TimesheetReportCatID FROM Modules) M
                                                ON T.ModuleID = M.ModuleID
                                LEFT JOIN (SELECT * FROM Lookup where class like 'TimesheetReportCat') LTRC
                                                ON M.TimesheetReportCatID = LTRC.LookupID
                                LEFT JOIN (SELECT DevApptID, DevApptStatus FROM DevAppointment) DA
                                                ON T.DevApptID = DA.DevApptID
                                LEFT JOIN (SELECT * FROM lookup where class like 'DevApptStatus') DAS
                                                ON DA.DevApptStatus = DAS.LookupID
                                LEFT JOIN (SELECT distinct UserID , ForUserID as [ApproverID]   FROM OnlineTimesheetApproval) OTA
                                             ON T.DeveloperID = OTA.UserID
LEFT JOIN Lookup po
                                                ON S.position = po.LookupID
LEFT JOIN BatchTimesheet bt
                                                ON T.UniqueGroupID = bt.UniqueGroupID
LEFT JOIN TimesheetBatch tb
ON bt.BatchID = tb.BatchID
                                WHERE
(T.TimesheetDate between convert(varchar,@PeriodStart,111) + ' 00:00:00' and convert(varchar,@PeriodEnd ,111) + ' 23:59:59')
                                AND
                                (@PositionList = '0' OR  charindex( ',' + (convert(varchar, S.position) + ','), ',' + @PositionList + ',',0) > 0)
                                AND
                                (@EntityName = '' OR E.Company LIKE '%'+@EntityName+'%')
AND
                                (@ProjectName = '' OR P.ProjectNum LIKE '%'+@ProjectName+'%' OR P.ProjectName LIKE '%'+@ProjectName+'%')
AND
                                (@BatchName = '' OR tb.BatchName LIKE '%'+@BatchName+'%')
AND
                                (@WorkcodeName = '' OR M.ModuleName LIKE '%'+@WorkcodeName+'%')
                                AND
                                (OTA.ApproverID = @ApproverID OR @ApproverID = 0)
                                AND
                                (@JobDepartmentIDArray = '0' OR  charindex( ',' + (convert(varchar, S.JobDepartment) + ','), ',' + @JobDepartmentIDArray + ',',0) > 0)
                                AND
                                (@UserIDArray = '0' OR charindex( ',' + (convert(varchar,T.DeveloperID) + ','), ',' + @UserIDArray + ',',0) > 0)
AND
((select COUNT(*) from @TimesheetStatus) = 0 OR DAS.LookupID IN (select StatusID from @TimesheetStatus))
                                    
--                                UNION ALL
                                
        --                        SELECT  null as [TimesheetID],
        --                        CD.[UserID],
        --                        isnull(U.Firstname,'') + ' ' + isnull(U.Surname,'') as [User Name],
        --                        convert(varchar,CASE WHEN datepart(dw,CalDay) = 2 THEN  CalDay ELSE  CASE WHEN datepart(dw,CalDay) = 1 THEN DateAdd(d,-6,CalDay) ELSE DateAdd(d,2-datepart(dw,CalDay),CalDay)  END END,111) as [Period Start],
        --                        convert(varchar,CASE WHEN datepart(dw,CalDay) > 1 THEN DateAdd(d,8- datepart(dw,CalDay),CalDay) ELSE  CalDay  END,1) as [Period End],
        --                        CASE WHEN isnull(S.IsContractor,0) = 1 THEN 'Contractor' ELSE 'Permanent' END as [Employee Type],
        --                        0 as [Total Time],
        --                        0 as [Billable],
        --                        0 as [Non-Billable],
        --                        0 as [Annual Leave],
        --                        0 as [Sick Leave],
        --                        0 as [Public Holiday Leave],
        --                        0 as [Other Leave],
        --                        0 as [OpenStatusCount],
        --                        0 as [AuthorisedStatusCount],
        --                        0 as [PostedStatusCount],
								--0 as [DeclinedStatusCount],
        --                        CASE WHEN datepart(dw,CalDay) NOT IN (1,7) THEN 1 ELSE 0 END as [NotCapturedStatusCount],
        --                        CASE WHEN datepart(dw,CalDay) IN (1,7) THEN 1 ELSE 0 END as [NonWorkingDay],
								--S.StaffPicture,
								--S.StaffNum,
								--po.Value as Position,
								--0 as DocCount,
								--'' as BatchName
        --                        FROM @CalDay CD
        --                        LEFT JOIN (SELECT UserID, FirstName, Surname,StaffID From Users) U
        --                                        ON CD.UserID = U.UserID
        --                        LEFT JOIN (SELECT StaffID, IsActive, IsContractor, JobDepartment,StaffPicture,StaffNum,position FROM Staff) S
        --                                        ON U.StaffID = S.StaffID
								--LEFT JOIN Lookup po
        --                                        ON S.position = po.LookupID
        --                        WHERE                                                                                                                
        --                        (@JobDepartmentIDArray = '0' OR  charindex( ',' + (convert(varchar, S.JobDepartment) + ','), ',' + @JobDepartmentIDArray + ',',0) > 0)
        --                        AND
        --                        (@UserIDArray = '0' OR charindex( ',' + (convert(varchar,CD.UserID) + ','), ',' + @UserIDArray + ',',0) > 0)
								--AND
        --                        (@PositionList = '0' OR  charindex( ',' + (convert(varchar, S.position) + ','), ',' + @PositionList + ',',0) > 0)
                              
                          
) AA
GROUP BY [User Name],AA.[UserID],[Employee Type], [Period Start], [Period End], [StaffPicture],[StaffNum],[Position],[BatchName]) TMLST
Where (@Statuses = '0' or @Statuses = '' OR CharIndex(',' + convert(varchar,ProjectStatus ) +',' ,  ',' + @Statuses + ',') > 0)
AND (@Keys = '0' or @Keys = '' OR CharIndex(',' + convert(varchar,[Key] ) +',' ,  ',' + @Keys + ',') > 0)
ORDER BY UserName,StartDate
GO