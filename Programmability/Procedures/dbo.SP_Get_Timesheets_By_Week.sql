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
@Keys AS Nvarchar(max) = '0',  
@StaffID AS INT,          
@IsAdmin AS bit,          
@IsClient AS bit,          
@EntityID AS INT,          
@IsRestrict AS bit,  
@PassportNumber varchar(8000) = null,  
@IsHideNotCaptured AS bit  
)  
AS  
  
  
--Created by :   Hal Fynn  
--Created date :   2016/07/27 11:45  
--Last modified by : Hashir  
--Last modified :   2024/03/18 15:00  
--Comments : solved the date issue(checked on behalf of Hashir)  
  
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
WHERE @UserIDArray = '0' OR charindex( ',' + (convert(varchar,U.UserID) + ','), ',' + @UserIDArray + ',',0) > 0        
  
SET @Date = DateAdd(Day,1,@Date)  
END  
  
DECLARE @AuthorizeStatus varchar(5000)  
DECLARE @OpenStatus varchar(5000)  
DECLARE @DeclineStatus varchar(5000)  
  
DECLARE @TimesheetStatus  TABLE  
(  
StatusID int  
)  
  
insert into @TimesheetStatus  
select LookupID from ClientUserConfig where Type = 'TimesheetStatusFilter' AND UserID = @UserID  
  
set @AuthorizeStatus = (select l.Value from ClientUserConfig cuc join Lookup l on cuc.LookupID = l.LookupID where cuc.Type = 'TimesheetAuthoriseStatus' AND cuc.UserID = @UserID)  
set @OpenStatus = (select l.Value from ClientUserConfig cuc join Lookup l on cuc.LookupID = l.LookupID where cuc.Type = 'TimesheetOpenStatus' AND cuc.UserID = @UserID)  
set @DeclineStatus = (select l.Value from ClientUserConfig cuc join Lookup l on cuc.LookupID = l.LookupID where cuc.Type = 'TimesheetDeclineStatus' AND cuc.UserID = @UserID)  
  
  
--temp table to store pre filtered data  
DECLARE @TEMP TABLE    
(  
 TimesheetID int,  
 TimesheetDate datetime,  
 UserID int,  
 UserName varchar(500),  
 PeriodStart datetime,  
 PeriodEnd datetime,  
 EmployeeType varchar(500),  
 TotalTime decimal(18,2),  
 Billable decimal(18,2),  
 NonBillable decimal(18,2),  
 AnnualLeave decimal(18,2),  
 SickLeave decimal(18,2),  
 PublicHolidayLeave decimal(18,2),  
 OtherLeave decimal(18,2),  
 OpenStatusCount int,  
 AuthorisedStatusCount int,  
 PostedStatusCount int,  
 DeclinedStatusCount int,  
 NotCapturedStatusCount int,  
 NonWorkingDay int,  
 StaffPicture varchar(500),  
 StaffNum varchar(500),  
 Position varchar(500),  
 DocCount int,  
 BatchName varchar(500)  
)  
  
insert into @TEMP  
SELECT distinct  
                                T.TimesheetID,  
        T.TimesheetDate,  
                                T.DeveloperID as [UserID],  
                                isnull(U.Firstname,'') + ' ' + isnull(U.Surname,'') as [User Name],  
                                CASE WHEN datepart(dw,TimesheetDate) = 2 THEN  TimesheetDate ELSE  CASE WHEN datepart(dw,TimesheetDate) = 1 THEN DateAdd(d,-6,TimesheetDate) ELSE DateAdd(d,2-datepart(dw,TimesheetDate),TimesheetDate)  END END as [Period Sta
rt],  
                                CASE WHEN datepart(dw,TimesheetDate) > 1 THEN DateAdd(d,8- datepart(dw,TimesheetDate),TimesheetDate) ELSE  TimesheetDate  END as [Period End],  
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
        JOIN (SELECT UserID, FirstName, Surname,StaffID From Users) U  
                                                ON T.DeveloperID = U.UserID  
                                JOIN (SELECT StaffID, IsActive, IsContractor, JobDepartment,StaffPicture,StaffNum,position,IDNum,PassportNum,iif(TerminationDate<'1900/01/01',null,TerminationDate) TerminationDate FROM Staff) S  
                                                ON U.StaffID = S.StaffID  
                                LEFT JOIN (SELECT ProjectID, BillingStatusID, ProjectNum,ProjectName FROM Projects) P  
                                                ON T.ProjectID = P.ProjectID  
                                LEFT JOIN (SELECT EntityID, Company, Accountnum FROM Entity) E  
                                                ON T.EntityID = E.EntityID  
                                  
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
                                WHERE (ISNULL(S.isActive,0) = 1 AND (S.TerminationDate IS NULL OR (S.TerminationDate IS not NULL and YEAR(CAST(S.TerminationDate as date)) > 1899))) AND                                  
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
        (@PassportNumber = '' OR S.IDNum LIKE '%'+@PassportNumber+'%' OR S.PassportNum LIKE '%'+@PassportNumber+'%')  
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
  
AND (CASE WHEN @IsAdmin = 1 THEN 1 ELSE                
  CASE WHEN @IsClient = 1 AND isnull(@EntityID,0) = isnull(T.EntityID,0) THEN 1 ELSE        
   CASE WHEN @IsRestrict = 1 AND  (@UserID = isnull(T.DeveloperID,0) or T.ProjectID in (select ProjectID from ProjectManagers where StaffID=@StaffID)) THEN 1 ELSE  
    CASE WHEN t.DeveloperID IN (select UserID from OnlineTimesheetApproval where ForUserID = @UserID) or @UserID = isnull(T.DeveloperID,0) THEN 1 ELSE 0      
END          
END          
END          
END = 1)   
  
  
delete cd from @CalDay cd  
join @TEMP t on cd.UserID = t.UserID  
where CAST(cd.Calday as date) >= DATEADD(DAY, 2 - DATEPART(WEEKDAY, t.TimesheetDate), CAST(t.TimesheetDate AS DATE))  
AND CAST(cd.Calday as date) <= DATEADD(DAY, 8 - DATEPART(WEEKDAY, t.TimesheetDate), CAST(t.TimesheetDate AS DATE))  
  
--Actual results  
SELECT * FROM  
(  
 SELECT  
ROW_NUMBER() OVER(order by [UserName]) as [Key],  
CASE WHEN sum([AuthorisedStatusCount]) > 0 AND sum([OpenStatusCount]) =0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0  
THEN ISNULL(@AuthorizeStatus,'Authorised')  
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) > 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0  
THEN ISNULL(@OpenStatus,'Open')  
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) > 0 AND sum([DeclinedStatusCount]) = 0  
THEN 'Posted'  
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) > 0  
THEN ISNULL(@DeclineStatus,'Declined')  
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([NotCapturedStatusCount]) = 0 AND sum([NonWorkingDay]) > 0  
THEN 'No Work Days'  
ELSE CASE WHEN sum([AuthorisedStatusCount]) = 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) = 0 AND sum([DeclinedStatusCount]) = 0  
THEN 'Not Captured'  
ELSE CASE WHEN sum([AuthorisedStatusCount]) > 0 AND sum([OpenStatusCount]) = 0 AND sum([PostedStatusCount]) > 0  AND sum([DeclinedStatusCount]) = 0  
THEN 'Posted'  
ELSE 'Incomplete' END END END END END END END as ProjectStatus,  
[UserName] as UserName,  
AA.StaffPicture,  
AA.StaffNum as EmployeeNo,  
AA.Position,  
AA.[UserID],  
[EmployeeType] as EmployeesStatus,  
convert(varchar,[PeriodStart],111) as StartDate,  
convert(varchar,[PeriodEnd],1) as EndDate,  
convert(varchar,day([PeriodStart])) + '-' + CASE Month([PeriodStart]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN
 11 THEN 'Nov' WHEN 12 THEN 'Dec' END  
+ ' to ' +  
convert(varchar,day([PeriodEnd])) + '-' + CASE Month([PeriodEnd]) WHEN 1 THEN 'Jan' WHEN 2 THEN 'Feb' WHEN 3 THEN 'Mar' WHEN 4 THEN 'Apr' WHEN 5 THEN 'May' WHEN 6 THEN 'Jun' WHEN 7 THEN 'Jul' WHEN 8 THEN 'Aug' WHEN 9 THEN 'Sep' WHEN 10 THEN 'Oct' WHEN 11 
THEN 'Nov' WHEN 12 THEN 'Dec' END as Period,  
sum([TotalTime]) as HoursDone,  
sum([Billable]) as BillableHrs,  
sum([NonBillable]) as NonBillableHrs,  
sum([AnnualLeave]) as Annual,  
sum([SickLeave]) as Sick,  
sum([PublicHolidayLeave]) as PublicHolidayLeave,  
sum([OtherLeave]) as OtherLeaves,  
null as ClientHours,  
replace(rtrim(  
isnull(CASE WHEN sum([AuthorisedStatusCount]) > 0 THEN 'Authorised ' END,'')  +    
isnull(CASE WHEN sum([OpenStatusCount]) > 0 THEN 'Open ' END, '') +  
isnull(CASE  WHEN sum([PostedStatusCount]) > 0 THEN 'Posted ' END,'') +  
isnull(CASE  WHEN sum([DeclinedStatusCount]) > 0 THEN 'Declined ' END,'')), ' ' ,',') as [StatusArray],  
SUM(AA.DocCount) as [TSDocument],  
AA.BatchName  
FROM (  
                                select   
        TimesheetID,  
        UserID,  
        UserName,  
        PeriodStart,  
        PeriodEnd,  
        EmployeeType ,  
        TotalTime,  
        Billable,  
        NonBillable,  
        AnnualLeave,  
        SickLeave,  
        PublicHolidayLeave,  
        OtherLeave,  
        OpenStatusCount,  
        AuthorisedStatusCount,  
        PostedStatusCount,  
        DeclinedStatusCount,  
        NotCapturedStatusCount,  
        NonWorkingDay,  
        StaffPicture ,  
        StaffNum ,  
        Position,  
        DocCount,  
        BatchName  
        from @TEMP  
                                      
                                UNION ALL  
                                  
                                SELECT  null as [TimesheetID],  
                                CD.[UserID],  
                                isnull(U.Firstname,'') + ' ' + isnull(U.Surname,'') as [User Name],  
                                convert(varchar,CASE WHEN datepart(dw,CalDay) = 2 THEN  CalDay ELSE  CASE WHEN datepart(dw,CalDay) = 1 THEN DateAdd(d,-6,CalDay) ELSE DateAdd(d,2-datepart(dw,CalDay),CalDay)  END END,111) as [Period Start],  
                                convert(varchar,CASE WHEN datepart(dw,CalDay) > 1 THEN DateAdd(d,8- datepart(dw,CalDay),CalDay) ELSE  CalDay  END,1) as [Period End],  
                                CASE WHEN isnull(S.IsContractor,0) = 1 THEN 'Contractor' ELSE 'Permanent' END as [Employee Type],  
                                0 as [Total Time],  
                                0 as [Billable],  
                                0 as [Non-Billable],  
                                0 as [Annual Leave],  
                                0 as [Sick Leave],  
                                0 as [Public Holiday Leave],  
                                0 as [Other Leave],  
                                0 as [OpenStatusCount],  
                                0 as [AuthorisedStatusCount],  
                                0 as [PostedStatusCount],  
        0 as [DeclinedStatusCount],  
                                CASE WHEN datepart(dw,CalDay) NOT IN (1,7) THEN 1 ELSE 0 END as [NotCapturedStatusCount],  
                                CASE WHEN datepart(dw,CalDay) IN (1,7) THEN 1 ELSE 0 END as [NonWorkingDay],  
        S.StaffPicture,  
        S.StaffNum,  
        po.Value as Position,  
        0 as DocCount,  
        '' as BatchName  
                                FROM @CalDay CD  
                                LEFT JOIN (SELECT UserID, FirstName, Surname,StaffID From Users) U  
                                                ON CD.UserID = U.UserID  
                                LEFT JOIN (SELECT StaffID, IsActive, IsContractor, JobDepartment,StaffPicture,StaffNum,position,iif(TerminationDate<'1900/01/01',null,TerminationDate) TerminationDate FROM Staff) S  
                                         ON U.StaffID = S.StaffID  
        LEFT JOIN Lookup po  
                                                ON S.position = po.LookupID  
                                WHERE     (ISNULL(S.isActive,0) = 1 AND CAST(ISNULL(S.TerminationDate,GETDATE()) as date) <= CAST(GETDATE() as date)) AND                                                                                                      
       
                                (@JobDepartmentIDArray = '0' OR  charindex( ',' + (convert(varchar, S.JobDepartment) + ','), ',' + @JobDepartmentIDArray + ',',0) > 0)  
                                AND  
                                (@UserIDArray = '0' OR charindex( ',' + (convert(varchar,CD.UserID) + ','), ',' + @UserIDArray + ',',0) > 0)  
        AND  
                                (@PositionList = '0' OR  charindex( ',' + (convert(varchar, S.position) + ','), ',' + @PositionList + ',',0) > 0)  
        AND (CASE WHEN @IsAdmin = 1 THEN 1 ELSE                
  CASE WHEN @IsClient = 1 THEN 1 ELSE        
   CASE WHEN @IsRestrict = 1 AND  @UserID = isnull(CD.UserID,0) THEN 1 ELSE  
    CASE WHEN CD.UserID IN (select UserID from OnlineTimesheetApproval where ForUserID = @UserID) or @UserID = isnull(CD.UserID,0) THEN 1 ELSE 0      
END          
END          
END          
END = 1)   
                                
                            
) AA  
GROUP BY [UserName],AA.[UserID],[EmployeeType], [PeriodStart], [PeriodEnd], [StaffPicture],[StaffNum],[Position],[BatchName]) TMLST  
Where (@Statuses = '0' or @Statuses = '' OR CharIndex(',' + convert(varchar,ProjectStatus ) +',' ,  ',' + @Statuses + ',') > 0)  
AND (@Keys = '0' or @Keys = '' OR CharIndex(',' + convert(varchar,[Key] ) +',' ,  ',' + @Keys + ',') > 0)  
AND (@IsHideNotCaptured=0 or (@IsHideNotCaptured=1 and ProjectStatus != 'Not Captured' ))  
ORDER BY UserName,StartDate
GO