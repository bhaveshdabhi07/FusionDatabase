SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TICKET_LIST](
@Start AS INT,  
@Length AS INT,  
@SortBy as int ,  
@SortOrder as Nvarchar(max),  
@RoleID AS INT,  
@UserID AS INT,  
@IsAdmin as bit,  
@IsClientUser as BIT,  
@IsTicketManager as BIT,  
@DefaultCustomer as INT,  
@ShowCompleted as BIT,  
@ShowCancelled as BIT,  
@TicketStatusList nvarchar(max),  
@TicketID AS INT,  
@TicketTypeList nvarchar(max),  
@FilterStatus nvarchar(max),  
@DivisionList nvarchar(max),  
@TypeList nvarchar(max),  
@TicketSource nvarchar(max),  
@SubTypeList nvarchar(max),  
@ProblemTypeListItems nvarchar(max),  
@SerialNo nvarchar(max),  
@Subject nvarchar(max) = null,  
@Make nvarchar(max),  
@EmployeeList nvarchar(max),  
@ModifiedByList nvarchar(max),  
@CompanyName nvarchar(max),  
@MachineID as int,  
@DateCaptured_StartDate DateTime,  
@DateCaptured_EndDate DateTime,  
@DateCompleted_StartDate DateTime = null,  
@DateCompleted_EndDate DateTime = null, 
@DueDate_StartDate DateTime,  
@DueDate_EndDate DateTime,  
@NotifyUsers nvarchar(max),  
@search VARCHAR(1000),  
@PriorityList nvarchar(max) = '',
@EntityID int=null,
@PageType nvarchar(max) = null,
@ResolutionTypeList nvarchar(max) = NULL
)  
  
AS  
  
/***************************************************************************  
Created by        :     Bhavesh Dabhi  
Created date      :     2020/03/25  
Last modified by  :     Bhavesh Dabhi 
Last modified     :     2021/06/16  
Comments		  :		Optimized sub queries for speed issue 
***************************************************************************/  
  
--DECLARE @Start int =0  
--DECLARE @Length int =10  
--DECLARE @UserID int =1017  
--DECLARE @RoleID int =14  
--DECLARE @IsAdmin bit =0  
--DECLARE @IsClientUser bit =0  
--DECLARE @DefaultCustomer nvarchar(max)=NULL  
--DECLARE @ShowCompleted bit =0  
--DECLARE @ShowCancelled bit =0  
--DECLARE @TicketStatusList nvarchar(max) =''  
--DECLARE @TicketID int =NULL  
--DECLARE @TicketTypeList nvarchar(max) =''  
--DECLARE @FilterStatus nvarchar(max)=NULL  
--DECLARE @DivisionList nvarchar(max) =''  
--DECLARE @TypeList nvarchar(max) =''  
--DECLARE @TicketSource nvarchar(max) =''  
--DECLARE @SubTypeList nvarchar(max) =''  
--DECLARE @ProblemTypeListItems nvarchar(max) =''  
--DECLARE @SerialNo nvarchar(max) =NULL  
--DECLARE @Make nvarchar(max) =NULL  
--DECLARE @EmployeeList nvarchar(max) =''  
--DECLARE @NotifyUsers nvarchar(max) =''  
--DECLARE @CompanyName nvarchar(max) =NULL  
--DECLARE @MachineID int =NULL  
--DECLARE @DateCaptured_StartDate DateTime =NULL  
--DECLARE @DateCaptured_EndDate DateTime =NULL  
--DECLARE @DueDate_StartDate DateTime =NULL  
--DECLARE @DueDate_EndDate DateTime =NULL  
--DECLARE @SortBy int =0  
--DECLARE @SortOrder Nvarchar(max) =NULL  
--DECLARE @IsTicketManager as BIT = 1  
--DECLARE @PriorityList nvarchar(max) = ''  
--DECLARE @ModifiedByList nvarchar(max) = ''  
--DECLARE @search VARCHAR(1000) = ''  
--DECLARE @Subject nvarchar(max) = null  
  
  
IF OBJECT_ID('tempdb.dbo.#TicketList', 'U') IS NOT NULL  
  DROP TABLE #TicketList;  
CREATE TABLE #TicketList (  
[RowNumber] INT,  
[RowCount] INT,  
TicketID int,  
EntityID int,  
AssigneeID int,  
EntityTypeID int,  
IsMiTask bit,  
EntitySubTypeID int,  
EntityContactID int,  
UserID int,  
LogByID int,  
ResolutionType int,  
DivID int,  
Division nvarchar(max),  
tStatus int,
StatusID int,  
Subject nvarchar(max),  
Reference nvarchar(max),  
tResults nvarchar(max),  
BillingStatus int,  
IsComplete bit,  
TicketSourceID int,  
TicketSourceName nvarchar(max),  
ModifiedBy int,  
ModifiedUser nvarchar(max),  
ModifiedByPicture nvarchar(max),  
TicketDuration int,  
BillingStatusName nvarchar(max),  
TotalHours decimal(18,2),  
LastModifiedDate datetime,  
DateC datetime,  
LoggedBy nvarchar(max),  
LoggedByPicture nvarchar(max),  
AssignTo nvarchar(max),  
AssigntoNames nvarchar(max),  
AssigntoNamesWithImage nvarchar(max),  
Company nvarchar(max),  
Contact nvarchar(max),  
CompanyAccountNo nvarchar(max),  
ContactEmail nvarchar(max),  
ContactTel nvarchar(max),  
EmployeeNumber nvarchar(max),  
TicketType nvarchar(max),  
TicketTypeColor nvarchar(max),  
TicketTypeID int,  
CurrentStatus nvarchar(max),  
ProblemType nvarchar(max),  
ProblemSubType nvarchar(max),  
ProblemSubTypeName nvarchar(max),  
ProblemTypeName nvarchar(max),  
Client nvarchar(max),  
SubClient nvarchar(max),  
DateR datetime,  
Machine nvarchar(max),  
MachineID int,  
MachineDescription nvarchar(max),  
MachineNumber nvarchar(max),  
SerialNo nvarchar(max),  
StockDescription nvarchar(max),  
[Hours] decimal(18,2),  
[ProblemDetails] nvarchar(max),  
Severity nvarchar(max),  
SeverityColor nvarchar(max),  
PercentageComplete int,  
SeverityID int,  
AccountAddress nvarchar(max),  
TicketIDLink int,  
AssignUser nvarchar(max),  
AssignUserImage nvarchar(max),  
DateCompleted datetime,  
IsResolutionEnable bit,  
PriorityID int,  
[Priority] nvarchar(max),
PriorityColor nvarchar(max),
isTimeCaptured bit,
isLinkedEmails bit, 
IsReply bit,  
isNoteCaptured bit,
isChecklistCaptured bit,
DateChange datetime
)  
  
Declare @RowCount int  
  
DECLARE @IsTechnician bit  
DECLARE @StaffID int  
  
select @StaffID = s.StaffID, @IsTechnician = s.isTechnician from Users u join Staff s on u.StaffID = s.StaffID where u.UserID = @UserID  
  
Declare @ExistingTicketIDs Table  
(  
  TicketID int  
)  
  
Declare @TicketIDs Table  
(  
  TicketID int  
)  
  
Declare @DivEntityIDs Table  
(  
  EntityID int  
)  
  
Declare @tblTicketTypes Table  
(  
  TicketTypeID int  
)  
  
Declare @tblTicketStatus Table  
(  
  TicketStatusID int  
)  
  
if(@IsAdmin != 1)  
Begin  
       Insert into @tblTicketTypes  
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'TicketType'  
  
    Insert into @tblTicketStatus  
       select LookupID from ClientUserConfig where UserID = @UserID AND Type = 'TicketStatus'  
End  
  
IF(@Length = -1)  
BEGIN  
SET @Length = 999999  
END  
  
if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 0 AND ISNULL(@IsTicketManager,0) = 0)  
Begin  
       Insert into @DivEntityIDs  
       select ed.EntityID from UserDivisions ud join EntityDivision ed on ud.DivisionID = ed.DivisionID  
   where ud.UserID = @UserID  
End  
  
if(@IsAdmin != 1 AND ISNULL(@IsClientUser,0) = 1)  
Begin  
       Insert into @DivEntityIDs  
       select @DefaultCustomer  
End  
  
if(@NotifyUsers IS NOT NULL AND @NotifyUsers != '')  
Begin  
       Insert into @TicketIDs  
       select TicketID from TicketReportAssignee  
   where CharIndex(',' + convert(varchar,AssigneeID) +',' ,  ',' + @NotifyUsers + ',') > 0  
End  
  
Insert into @ExistingTicketIDs  
select ticketIDLink from Tickets jt where jt.ticketIDLink IS NOT NULL  
  
Insert Into #TicketList  
select 
NULL,NULL,
a.ticketID as TicketID ,  
a.EntityID as EntityID,  
a.userID as [AssigneeID],  
a.EntityTypeID,  
a.IsMiTask,  
a.EntitySubtypeID,  
tc.EntityContactID as EntityContactID,  
stf.StaffID as UserID,  
a.LogByID as LogByID,  
a.ResolutionType,  
a.DivID as DivID,  
div.Value as Division,
a.tStatus as tStatus,
a.tStatus as StatusID,  
a.tSubj as Subject,  
a.Reference as Reference,  
a.tResults as tResults,  
a.BillingStatus,  
a.isComplete,  
a.TicketSourceID,  
ticksour.Value TicketSourceName,  
a.LastModifiedBy as ModifiedBy,  
U.FirstName + ' ' + U.Surname AS [ModifiedUser],  
mb.StaffPicture as ModifiedByPicture,  
(CASE WHEN  
ISNULL(a.isComplete,0) = 1   
THEN   
DATEDIFF(d,a.DateCaptured,a.DateCompleted)  
ELSE  
DATEDIFF(d,a.DateCaptured,GETDATE())  
END) as TicketDuration,  
CASE WHEN a.BillingStatus = 0  
THEN 'Billable'  
WHEN a.BillingStatus = 1  
THEN 'Non-Billable'  
ELSE  
billstat.Value  
end as BillingStatusName,  
ISNULL(TIM.Hours,0) as TotalHours,
a.LastModifiedDate as LastModifiedDate,  
  a.DateCaptured as DateC,  
(usr.FirstName + ' ' + usr.Surname) as LoggedBy,  
ls.StaffPicture as LoggedByPicture,  
STUFF((SELECT ',' + cast(t1.AssigneeID as varchar(200))  
FROM TicketReportAssignee t1  
join Staff t2  
on t1.AssigneeID =t2.StaffID  
where t1.TicketID = a.ticketID  
order by t2.Firstname,t2.Surname  
FOR XML PATH ('')), 1, 1, '') as Assignto,  
STUFF((SELECT ',' + (t2.Firstname+' '+t2.Surname)  
FROM TicketReportAssignee t1  
join Staff t2  
on t1.AssigneeID =t2.StaffID  
where t1.TicketID = a.ticketID  
order by t2.Firstname,t2.Surname  
FOR XML PATH ('')), 1, 1, '') as AssigntoNames,  
STUFF((SELECT ',' + (t2.Firstname+' '+t2.Surname + '~'+ISNULL(t2.StaffPicture,''))  
FROM TicketReportAssignee t1  
join Staff t2  
on t1.AssigneeID =t2.StaffID  
where t1.TicketID = a.ticketID  
order by t2.Firstname,t2.Surname  
FOR XML PATH ('')), 1, 1, '') as AssigntoNamesWithImage,  
  ent.Company as Company,  
  (ec.FirstName + ' ' + ec.Surname) as Contact,  
  ent.accountnum as CompanyAccountNo,  
  ec.Email as ContactEmail,  
  ec.Phone1 as ContactTel,  
  ec.Additional2 as EmployeeNumber,  
  tt.Value as TicketType,  
  ISNULL(tt.Colour,'#000000') as TicketTypeColor,
  tt.LookupID as TicketTypeID,  
  ts.Value as CurrentStatus,  
  a.ProbType as ProblemType,  
  a.ProbSubType as ProblemSubType,  
  link.Value as ProblemSubTypeName,  
  ISNULL(pt.Value,a.ProbType) as ProblemTypeName,  
  t.Value  as Client,  
  st.Value as SubClient,  
  a.ReminderDateTime as DateR,  
  (ISNULL(md.MachineNumber,'') + ISNULL((' - ' + md.MachineDescription),'')) as Machine,  
  md.MachineConfigID as MachineID,  
  md.MachineDescription as MachineDescription,  
  md.MachineNumber as MachineNumber,  
  md.Serialno as Serialno,  
  sd.StockDescription as StockDescription,  
  ISNULL(TIM.Hours,0) as Hours,
a.tMessage as ProblemDetails,  
sev.Value as Severity,  
ISNULL(sev.Colour,'#000000') as SeverityColor,
a.percentageComplete,  
a.SeverityID,  
(select top 1 ISNULL(Address1,'') + ISNULL(Address2,'') + ISNULL(Address3,'') from EntityAddress where EntityID = a.EntityID) as AccountAddress,  
a.ticketIDLink,  
stf.FirstName + ' ' + stf.Surname as assignUser,  
stf.StaffPicture as assignUserImage, 
a.DateCompleted,  
(CASE WHEN a.ResolutionType IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsResolutionEnable,  
a.PriorityID,  
pr.Value as [Priority],
ISNULL(pr.Colour,'#000000') as PriorityColor,
(CASE WHEN ISNULL(TIM.Hours,0) > 0 THEN 1 ELSE 0 END) as isTimeCaptured,
(CASE WHEN aaa.mailcount > 0 THEN 1 ELSE 0 END) as isLinkedEmails,  
(select TOP 1 ISNULL(ReplySent,0) from TicketEmailMap where TicketID = a.TicketID order by TicketMapID desc) as IsReply,
(CASE WHEN n.notescount > 0 THEN 1 ELSE 0 END) as isNoteCaptured,
(CASE WHEN jc.checklistcount > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as isChecklistCaptured,
(select TOP 1 Date from ticketStatus_log where TicketID = a.TicketID order by Date desc) as DateChange
from Tickets a  
left join TicketMachine tm  
   on a.ticketID = tm.TicketID  
left join MachineDetails md  
on tm.MachineID = md.MachineConfigID  
left join AccStock sd  
on md.StockID = sd.StockID  
Left Join (Select SUM(ISNULL(T.HoursDone,0)) as [Hours], DA.GeneralDescription From Timesheet T Left Join DevAppointment DA ON T.DevApptID = DA.DevApptID Where DA.GeneralDescription IS NOT NULL Group By DA.GeneralDescription) TIM
ON ISNULL(a.Reference,CONVERT(varchar(max),a.TicketID)) = TIM.GeneralDescription
LEFT join (select COUNT(NoteID) as notescount,TicketID from Notes group by TicketID) n on n.TicketID = a.ticketID
LEFT join (select COUNT(JobChecklistID) as checklistcount,TicketID from JobChecklist group by TicketID) jc on jc.TicketID = a.ticketID
LEFT join (select COUNT(aa.id) as mailcount,aa.TicketID  FROM  
(select EntityDocumentID as id,ED.TicketID from EntityDocument ED WHERE (ED.Name LIKE '%.eml%')  
UNION ALL select EmailSentLogID as id,esl.DocID from EmailSentLog esl where ModuleName = 'Ticket')aa group by aa.TicketID) aaa on aaa.TicketID = a.ticketID
left join Users usr  
on a.LogByID = usr.UserID  
left join Staff ls  
on usr.StaffID = ls.StaffID  
left join Users assn  
on a.userID = assn.UserID  
left join Staff stf  
on assn.StaffID = stf.StaffID  
left join Entity ent  
on a.EntityID = ent.EntityID  
left join TicketContacts tc  
on a.ticketID = tc.TicketID  
left join EntityContact ec  
on tc.EntityContactID = ec.EntityContactID  
left join  Lookup tt  
on a.TicketType = tt.LookupID  
left join Lookup ts  
on a.tStatus = ts.LookupID  
left join  Lookup t  
on a.EntityTypeID = t.LookupID  
left join LinkLookup st  
on a.EntitySubtypeID = st.LinkLookupID  
left join Lookup sev  
on a.SeverityID = sev.LookupID  
left join Lookup pt  
on (CASE ISNUMERIC(a.ProbType) WHEN 1 THEN Convert(int,a.ProbType) ELSE 0 END) = pt.LookupID  
left join Lookup div  
on a.DivID = div.LookupID  
left join LinkLookup link  
on a.ProbSubType = link.LinkLookupID  
left join Lookup billstat  
on a.BillingStatus = billstat.LookupID  
Left Join USers U  
ON A.LastModifiedBy = U.UserID  
left join Staff mb  
on U.StaffID = mb.StaffID  
left join Lookup ticksour  
on a.TicketSourceID = ticksour.LookupID  
left join Lookup pr  
on a.PriorityID = pr.LookupID  
Where  
(@IsAdmin = 1 OR  
--(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 1  AND (a.UserID = @StaffID OR a.LogByID = U.Firstname + ' ' + U.Surname )) OR -- commented by hashir  
(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 1  AND (a.UserID = @UserID  )) OR  
(@IsAdmin = 0 AND ISNULL(@IsTicketManager,0) = 1) OR  
(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 0 AND ISNULL(@IsTicketManager,0) = 0 AND ent.EntityID IN (select DISTINCT EntityID from @DivEntityIDs))  
)  
  
AND (ISNULL(@search,'') = '' OR (CHARINDEX(@Search,ent.Company + ' ' + CAST(a.TicketID AS VARCHAR) + ' ' + a.userID) > 0) )  
  
AND a.TicketID NOT IN (select DISTINCT TicketID from @ExistingTicketIDs)  
  
AND ISNULL(a.IsMiTask,0) = 0  
  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketTypes) = 0 OR tt.LookupID IN (select TicketTypeID from @tblTicketTypes))  
  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketStatus) = 0 OR a.tStatus IN (select TicketStatusID from @tblTicketStatus))  
  
AND ((@ShowCompleted = 1 AND ((a.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%'))  
  
OR (@ShowCancelled = 1 AND ISNULL(ts.Value,'') LIKE '%cancel%')  
  
OR (@ShowCancelled = 0 AND @ShowCompleted = 0 AND (@TicketStatusList IS NULL OR @TicketStatusList = '') AND ISNULL(a.isComplete,0) = 0 AND ISNULL(ts.Value,'') NOT LIKE '%complete%' AND ISNULL(ts.Value,'') NOT LIKE '%close%'  AND ISNULL(ts.Value,'') NOT LIKE '%cancel%')  
  
OR (@TicketStatusList is not null AND @TicketStatusList != '' AND CharIndex(',' + convert(varchar,ts.Value) +',' ,  ',' + @TicketStatusList + ',') > 0))  
  
and (@TicketID IS NULL OR a.TicketID = @TicketID)  
  
and (@TicketTypeList is null or @TicketTypeList = '' OR CharIndex(',' + convert(varchar,tt.LookupID) +',' ,  ',' + @TicketTypeList + ',') > 0)  
  
and (@PriorityList is null or @PriorityList = '' OR CharIndex(',' + convert(varchar,a.PriorityID) +',' ,  ',' + @PriorityList + ',') > 0)  
  
and (@DivisionList is null or @DivisionList = '' OR CharIndex(',' + convert(varchar,a.DivID ) +',' ,  ',' + @DivisionList + ',') > 0)  
  
and (@EmployeeList is null or @EmployeeList = '' OR CharIndex(',' + convert(varchar,stf.StaffID ) +',' ,  ',' + @EmployeeList + ',') > 0)  
  
and (@ModifiedByList is null or @ModifiedByList = '' OR CharIndex(',' + convert(varchar,a.LastModifiedBy ) +',' ,  ',' + @ModifiedByList + ',') > 0)  
  
and (@NotifyUsers is null or @NotifyUsers = '' OR a.TicketID IN (select TicketID from @TicketIDs))  
  
and (@TypeList is null or @TypeList = '' OR CharIndex(',' + convert(varchar,a.EntityTypeID ) +',' ,  ',' + @TypeList + ',') > 0)  
  
and (@TicketSource is null or @TicketSource = '' OR CharIndex(',' + convert(varchar,a.TicketSourceID ) +',' ,  ',' + @TicketSource + ',') > 0)  
  
and (@SubTypeList is null or @SubTypeList = '' OR CharIndex(',' + convert(varchar,a.EntitySubtypeID ) +',' ,  ',' + @SubTypeList + ',') > 0)  
  
and (@FilterStatus is null or @FilterStatus = '' OR LOWER(ts.Value) LIKE '%' + LOWER(@FilterStatus) + '%')  
  
and (@ProblemTypeListItems is null or @ProblemTypeListItems = '' OR CharIndex(',' + convert(varchar,a.ProbType ) +',' ,  ',' + @ProblemTypeListItems + ',') > 0)  
  
and (@DateCaptured_StartDate is null or @DateCaptured_StartDate = '' OR CAST(a.DateCaptured as Date) >= CAST(@DateCaptured_StartDate as Date))  
  
and (@DateCaptured_EndDate is null or @DateCaptured_EndDate = '' OR CAST(a.DateCaptured as Date) <= CAST(@DateCaptured_EndDate as Date))  

and (@DateCompleted_StartDate is null or @DateCompleted_StartDate = '' OR (CAST(a.DateCompleted as Date) >= CAST(@DateCompleted_StartDate as Date) AND ((a.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%')))  
  
and (@DateCompleted_EndDate is null or @DateCompleted_EndDate = '' OR (CAST(a.DateCompleted as Date) <= CAST(@DateCompleted_EndDate as Date) AND ((a.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%'))) 
  
and (@DueDate_StartDate is null or @DueDate_StartDate = '' OR CAST(a.DateCaptured as Date) >= CAST(@DueDate_StartDate as Date))  
  
and (@DueDate_EndDate is null or @DueDate_EndDate = '' OR CAST(a.DateCaptured as Date) <= CAST(@DueDate_EndDate as Date))  
  
and (@SerialNo is Null OR @SerialNo = '' OR md.Serialno LIKE '%'+@SerialNo+'%')  
  
and (@Subject is Null OR @Subject = '' OR a.tSubj LIKE '%'+@Subject+'%')  
  
and (@Make is Null OR @Make = '' OR md.MachineNumber LIKE '%'+@Make+'%' OR md.MachineDescription LIKE '%'+@Make+'%' OR md.MachineNumber LIKE '%'+@Make+'%' OR sd.StockDescription LIKE '%'+@Make+'%')  
  
and (@CompanyName is Null OR @CompanyName = '' OR ent.Company LIKE '%'+@CompanyName+'%')  
  
and (@MachineID is Null OR @MachineID = '' OR md.MachineConfigID = @MachineID)  
and (@EntityID is Null OR ent.EntityID = @EntityID)   

and (@ResolutionTypeList is null or @ResolutionTypeList = '' OR CharIndex(',' + convert(varchar,a.ResolutionType) +',' ,  ',' + @ResolutionTypeList + ',') > 0) 
  

SET @RowCount = (SELECT count(*) FROM #TicketList)  
  
UPDATE #TicketList Set [Rowcount] = @RowCount  
  
DECLARE @DynamicSQL AS NVARCHAR (1000)  
DECLARE @Colname AS VARCHAR(100)  
  
SET @Colname =  
CASE ISNULL(@SortBy,0)  
                     WHEN 1 THEN 'TicketID'  
                     WHEN 2 THEN 'DateC'  
                     WHEN 3 THEN 'AssigntoNames'  
                     WHEN 4 THEN 'Company'  
                     WHEN 5 THEN 'Contact'  
                     WHEN 6 THEN 'TicketType'  
                     WHEN 7 THEN 'CurrentStatus'  
                     WHEN 8 THEN 'ProblemType'  
                     WHEN 9 THEN 'Hours'  
                     WHEN 10 THEN 'Client'  
           WHEN 11 THEN 'SubClient'  
                     WHEN 12 THEN 'DateR'  
                     WHEN 13 THEN 'Machine'  
                     WHEN 14 THEN 'Reference'  
WHEN 15 THEN 'ProblemSubType'  
                     WHEN 16 THEN 'Division'  
WHEN 17 THEN 'TicketID'  
WHEN 18 THEN 'TicketDuration'  
WHEN 19 THEN 'TicketID'  
WHEN 20 THEN 'Serialno'  
                     WHEN 21 THEN 'MachineNumber'  
                     WHEN 22 THEN 'MachineDescription'  
                     WHEN 23 THEN 'Severity'  
                     WHEN 24 THEN 'Description'  
WHEN 25 THEN 'CreatedBy'  
WHEN 26 THEN 'LoggedBy'  
WHEN 27 THEN 'EmployeeNumber'  
WHEN 28 THEN 'LastModifiedDate'  
WHEN 29 THEN 'ModifiedUser'  
WHEN 30 THEN 'TicketID'  
WHEN 31 THEN 'TicketID'  
WHEN 32 THEN 'TicketID'  
WHEN 33 THEN 'TicketID'  
WHEN 34 THEN 'TicketID'  
WHEN 35 THEN 'LinkedTicket'  
WHEN 36 THEN 'assignUser'  
                     WHEN 0 THEN 'TicketID' END  
  
SET @DynamicSQL = 'UPDATE #TicketList SET [RowNumber] = R FROM(SELECT TICKETID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortOrder,'desc') + ') AS R FROM #TicketList) AS A WHERE A.TicketID = #TicketList.TicketID'  
  
EXEC sp_executesql @DynamicSQL  
  
SELECT a.*,
(select top 1 [Date] from ticketStatus_log ts
where ts.TicketID = a.TicketID
order by [Date] desc) as StatusDate
FROM #TicketList a 
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))  
ORDER BY [RowNumber]  
  
  
  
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
LEFT JOIN ( SELECT T.StatusID, 0 as [Value], T.CurrentStatus , Count(T.StatusID) as [RecCount]  
FROM #TicketList T  
GROUP BY T.StatusID, T.CurrentStatus  
) T  
ON L.LookupID = T.StatusID  
WHERE L.[Class] = 'TicketStatus'  
  
--Get Total time  
INSERT INTO @StatusTotals ([StatusID], [Value], [Status], [Count])  
SELECT 0, 0 as [Value], 'TOTAL TICKETS' , Count(T.StatusID) as [RecCount]  
FROM #TicketList T  
  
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
SELECT * FROM @StatusTotals ORDER BY Position  
  
DROP TABLE #TicketList
GO