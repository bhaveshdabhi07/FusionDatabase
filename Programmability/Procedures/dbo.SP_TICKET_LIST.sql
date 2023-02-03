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
@ShowCompleted as BIT = 0,  
@ShowCancelled as BIT = 0, 
@TicketStatusList nvarchar(max),  
@TicketID AS INT,  
@TicketTypeList nvarchar(max),  
@FilterStatus nvarchar(max),  
@DivisionList nvarchar(max),  
@TypeList nvarchar(max),  
@TicketSource nvarchar(max),  
@TicketConfig nvarchar(max) = null,  
@TicketDepartment nvarchar(max) = null, 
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
@DateCompleted_StartDate DateTime,  
@DateCompleted_EndDate DateTime,
@DueDate_StartDate DateTime,  
@DueDate_EndDate DateTime,  
@NotifyUsers nvarchar(max),  
@search VARCHAR(1000),  
@PriorityList nvarchar(max) = '',
@EntityID int=null,
@PageType nvarchar(max),
@ResolutionTypeList nvarchar(max) = NULL,
@SelectedIDs nvarchar(max) = NULL,
@ProjectID AS INT = NULL,
@IncludeCompleted as BIT = 0,
@IncludeCancelled as BIT = 0,
@TicketSubStatusList nvarchar(max) = null,
@TicketSubSubStatusList nvarchar(max) = null,
@Text nvarchar(max) = null,
@CreatedByList nvarchar(max) = null,
@ShowStatusBlocks as BIT = 1,
@ShowArchived as BIT = 0
)  

AS 

--DECLARE @Start int =0  
--DECLARE @Length int =999
--DECLARE @UserID int =32  
--DECLARE @RoleID int =61
--DECLARE @IsAdmin bit =0  
--DECLARE @IsClientUser bit =0  
--DECLARE @DefaultCustomer nvarchar(max)=NULL  
--DECLARE @ShowCompleted bit =1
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
--DECLARE @CompanyName nvarchar(max) =''  
--DECLARE @MachineID int =NULL  
--DECLARE @DateCaptured_StartDate DateTime =NULL  
--DECLARE @DateCaptured_EndDate DateTime =NULL 
--DECLARE @DueDate_StartDate DateTime =NULL  
--DECLARE @DueDate_EndDate DateTime =NULL  
--DECLARE @SortBy int =0 
--DECLARE @SortOrder Nvarchar(max) =NULL 
--DECLARE @IsTicketManager as BIT = 0
--DECLARE @PriorityList nvarchar(max) = ''  
--DECLARE @ModifiedByList nvarchar(max) = ''  
--DECLARE @search VARCHAR(1000) = NULL
--DECLARE @Subject nvarchar(max) = null  
--DECLARE @DateCompleted_StartDate datetime=NULL
--DECLARE @DateCompleted_EndDate datetime=NULL
--DECLARE @EntityID int=null
--DECLARE @PageType nvarchar(max) = 'TicketStatus'
--DECLARE @ResolutionTypeList nvarchar(max) = ''
--DECLARE @SelectedIDs nvarchar(max) = ''


------------------------------------------------
--created by   : 
--created date :
--modified by  : Freddy
--date modified: 2022/05/20
------------------------------------------------



DECLARE @CompleteSettingValue varchar(10) = (Select Settingvalue From SystemSetting where SettingName = 'TICKET_COMPLETED_STATUS')
DECLARE @CompleteSettingName varchar(max) = (Select Value From Lookup where LookupID = @CompleteSettingValue)

DECLARE @CancelledSettingValue varchar(10) = (Select Settingvalue From SystemSetting where SettingName = 'TICKET_CANCELLED_STATUS')
DECLARE @CancelledSettingName int = (Select LookupID From Lookup where LookupID = @CancelledSettingValue)

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'TicketReport')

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
IsCancelled bit,  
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
MobileNo nvarchar(max),  
EmployeeNumber nvarchar(max),  
TicketType nvarchar(max),  
TicketTypeColor nvarchar(max),  
TicketTypeID int,  
CurrentStatus nvarchar(max),  
StatusColor nvarchar(max),
ProblemType nvarchar(max),  
ProblemSubType nvarchar(max),  
ProblemSubTypeName nvarchar(max),  
ProblemTypeName nvarchar(max),  
Client nvarchar(max),
ClientTypeID int,
SubClient nvarchar(max),  
SubClientID int,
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
CreatedBy nvarchar(max),  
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
DaysInStatus int,
ProjectID int,
ProjectName nvarchar(max),
IsToDoAdded bit,
IsArchived bit,
SubStatus nvarchar(max),
SubStatusColor nvarchar(max),
SubSubStatus nvarchar(max),
SubSubStatusColor nvarchar(max),
Department varchar(max)
)  
  
Declare @RowCount int  
  
DECLARE @IsTechnician bit  
DECLARE @StaffID int  

DECLARE @FilterTicketsUser varchar(10) = (Select Top 1 SettingValue From SystemSetting where SettingName = 'TICKETS_DEFAULT_TO_LOGGED_IN_USER')
DECLARE @FilterTicketsDivision varchar(10) = (Select Top 1 SettingValue From SystemSetting Where SettingName = 'TICKETS_DEFAULT_TO_LOGGED_IN_DIVISION')
  
select @StaffID = s.StaffID, @IsTechnician = s.isTechnician from Users u join Staff s on u.StaffID = s.StaffID where u.UserID = @UserID  

IF(@IsAdmin != 1 AND @FilterTicketsUser = 'TRUE' AND @IsTicketManager <> 1)
BEGIN
SET @EmployeeList = CONVERT(varchar,@StaffID)
END

 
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

IF(ISNULL(@TicketConfig,'') != '')
BEGIN 
	insert into @TicketIDs
	select LinkedTo from SubLinkLookup where Class = 'TicketConfig' AND (CharIndex(',' + Value +',' ,  ',' + @TicketConfig + ',') > 0)
END
  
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
select ticketIDLink from Tickets jt WITH(NOLOCK) where jt.ticketIDLink IS NOT NULL  
  

IF (ISNULL(@ShowCompleted,0) = 0 AND ISNULL(@ShowCancelled,0) = 0)
BEGIN
Insert Into #TicketList
Select 
	NULL as [RowNumber],
	NULL as [RowCount],
	T.TicketID,
	T.EntityId,
	T.UserID as [AssigneeID],
	ISNULL(T.EntityTypeID,E.EntityTypeID) as EntityTypeID,
	T.IsMiTask,
	ISNULL(T.EntitySubtypeID,E.entitysubtypeid) as EntitySubtypeID,
	TC.EntityContactID as [EntityContactID],
	S.StaffID as UserID,
	T.LogByID,
	T.ResolutionType,
	T.DivID,
	DIV.Value as [Division],
	T.tStatus,
	T.tStatus as StatusID,
	T.tSubj as [Subject],
	T.Reference as Reference,
	T.tResults as tResults,
	T.BillingStatus,
	T.isComplete,
	CASE WHEN ISNULL(@CancelledSettingName,'') != '' AND T.tStatus = CAST(@CancelledSettingName as int) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsCancelled,
	T.TicketSourceID,
	ticksour.Value TicketSourceName,
	T.LastModifiedBy as ModifiedBy,
	MODI.FirstName + ' ' + MODI.Surname AS [ModifiedUser],
	MODIS.StaffPicture as ModifiedByPicture,
	DATEDIFF(d,T.DateCaptured,ISNULL(T.DateCompleted,GETDATE())) as TicketDuration,
	CASE WHEN T.BillingStatus = 0 THEN 'Billable' WHEN T.BillingStatus = 1 THEN 'Non-Billable' ELSE billstat.Value end as BillingStatusName,
	TIM.HoursDone as TotalHours,
	T.LastModifiedDate as LastModifiedDate,
	T.DateCaptured as DateC,
	(CREA.FirstName + ' ' + CREA.Surname) as LoggedBy,
	CREAS.StaffPicture as LoggedByPicture,
	NULL as [Assignto],
	NULL as AssigntoNames,
	STUFF((
    select  ','+isnull(stf.Firstname,'')+' '+isnull(stf.Surname,'')+'~'+isnull(stf.StaffPicture,'') from TicketReportAssignee ta
left join Staff stf on ta.AssigneeID=stf.StaffID  
where TicketID=T.ticketID
    for xml path('')),1,1,'') as AssigntoNamesWithImage,
	E.Company,
	(ISNULL(EC.FirstName,'') + ' ' + ISNULL(EC.Surname,'')) as Contact,
	E.accountnum as CompanyAccountNo,  
	EC.Email as ContactEmail,  
	EC.Phone1 as ContactTel,  
	EC.Cell as MobileNo,
	EC.Additional2 as EmployeeNumber, 
	TT.Value as [TicketType],
	ISNULL(TT.Colour,'#000000') as TicketTypeColor,
	TT.LookupID as TicketTypeID,
	TS.Value as CurrentStatus,
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.tStatus AND isListStatus = 1 and ClassType = 'TicketStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = T.tStatus AND isListStatus = 1and ClassType = 'TicketStatus'),'#000000')) as StatusColor,
	T.ProbType as ProblemType,  
	T.ProbSubType as ProblemSubType,
	PST.Value as ProblemSubTypeName,
	ISNULL(PROB.Value,T.ProbType) as ProblemTypeName,
	ET.Value  as Client,
	ET.LookupID as [ClientTypeID],
	EST.Value as SubClient,
	EST.LinkLookupID as SubClientTypID,
	T.ReminderDateTime as DateR, 
	MACHDET.MacDetails as Machine, 
	MACHDET.MachineConfigID as MachineID,
	MACHDET.MachineDescription as MachineDescription,  
	MACHDET.MachineNumber as MachineNumber,  
	MACHDET.Serialno as Serialno, 
	AST.StockDescription as StockDescription, 
	TIM.HoursDone as [Hours],
	T.tMessage as ProblemDetails,
	SEV.Value as Severity,
	ISNULL(SEV.Colour,'#000000') as SeverityColor,
	T.percentageComplete,
	T.SeverityID, 
	ENTADD.[Address] as [AccountAddress],
	T.ticketIDLink,
	S.FirstName + ' ' + S.Surname as assignUser, 
	S.StaffPicture as assignUserImage,
	ISNULL(CREA.FirstName,'') + ' ' + ISNULL(CREA.Surname,'') + ISNULL('~'+CREAS.StaffPicture,'') as CreatedBy,
	T.DateCompleted,
	(CASE WHEN T.ResolutionType IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsResolutionEnable,
	T.PriorityID,  
	PR.Value as [Priority],
	ISNULL(PR.Colour,'#000000') as PriorityColor,
	CASE WHEN ISNULL(TIM.[HoursDone],0) <> 0 THEN 1 ELSE 0 END as isTimeCaptured,
	CASE WHEN ED.[Tickets] > 0 THEN 1 ELSE 0 END as isLinkedEmails,
	TEM.Reply as IsReply,
	CASE WHEN N.[Notes] > 0 THEN 1 ELSE 0 END as isNoteCaptured,
	CASE WHEN CHECKLIST.CheckList > 0 THEN 1 ELSE 0 END as isChecklistCaptured,
	(CASE WHEN T.DateCompleted IS NULL THEN DATEDIFF(d,TLD.[DateChange],GETDATE()) ELSE DATEDIFF(d,T.DateCaptured,T.DateCompleted) END) as DaysInStatus,
	T.projectID,
	P.ProjectName,
	(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = T.ticketID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded,
	T.IsArchived,
	TSS.Value as SubStatus,
	ISNULL(TSS.Colour,'#000000') as SubStatusColor,
	TSSS.Value as SubSubStatus,
	ISNULL(TSSS.Colour,'#000000') as SubSubStatusColor,
	dep.Value as Department
From Tickets T WITH(NOLOCK)
Left Join (Select MAX(EntityContactID) as EntityContactID, TicketID From TicketContacts Group By TicketID) TC
ON T.TicketID = TC.TicketID
Left Join EntityContact EC
ON TC.EntitycontactID = EC.EntityContactID
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join Lookup DIV
ON T.DivID = DIV.LookupID
left join Lookup ticksour
on T.TicketSourceID = ticksour.LookupID 
left join Lookup dep
on T.DepartmentID = dep.LookupID 
Left Join Users MODI
ON T.LastModifiedBy = MODI.UserID
Left Join Staff MODIS
ON MODI.StaffID = MODIS.StaffID
Left Join Lookup billstat  
on T.BillingStatus = billstat.LookupID 
Left Join (Select ISNULL(SUM(T.HoursDone),0) as [HoursDone], DA.GeneralDescription From DevAppointment DA Left Join Timesheet T ON DA.DevApptID = T.DevApptID Where DA.GeneralDescription IS NOT NULL AND T.TimesheetDate >= @DateCaptured_StartDate Group By DA.GeneralDescription) TIM
ON TIM.GeneralDescription = CONVERT(varchar,T.TicketID)
left join Users CREA  
on T.LogByID = CREA.UserID  
left join Staff CREAS  
on CREA.StaffID = CREAS.StaffID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Lookup TT
ON T.TicketType = TT.LookupID
Left Join Lookup TS
ON T.tStatus = TS.LookupID
Left Join LinkLookup TSS
ON T.SubStatusID = TSS.LinkLookupID
Left Join LinkLookup TSSS
ON T.SubSubStatusID = TSSS.LinkLookupID
Left Join LinkLookup PST
ON T.ProbSubType = PST.LinkLookupID
Left Join Lookup PROB
ON (CASE ISNUMERIC(T.ProbType) WHEN 1 THEN Convert(int,T.ProbType) ELSE 0 END) = PROB.LookupID
Left Join Lookup ET  
on ISNULL(T.EntityTypeID,E.EntityTypeID) = ET.LookupID  
Left Join LinkLookup EST  
on ISNULL(T.EntitySubtypeID,E.entitysubtypeid) = EST.LinkLookupID 
Left Join TicketMachine TICMACH  
on T.ticketID = TICMACH.TicketID  
Left Join (Select (ISNULL(MachineNumber,'') + ISNULL((' - ' + MachineDescription),'')) as MacDetails, * From MachineDetails) MACHDET  
on TICMACH.MachineID = MACHDET.MachineConfigID
Left Join AccStock AST 
on MACHDET.StockID = AST.StockID 
Left Join Lookup SEV  
on T.SeverityID = SEV.LookupID
Left Join (Select EntityID,MAX(ISNULL(Address1,'')) + MAX(ISNULL(Address2,'')) + MAX(ISNULL(Address3,'')) as [Address] From EntityAddress Group By EntityID) ENTADD
ON E.EntityID = ENTADD.EntityID
left join Lookup PR  
on T.PriorityID = PR.LookupID
Left Join (Select COUNT(*) as [Tickets],ED.TicketID  From EntityDocument ED Left Join Tickets T WITH(NOLOCK) ON ED.TicketID = T.TicketID where ED.TicketID IS NOT NULL AND (ED.Name LIKE '%.eml%') AND ISNULL(T.IsComplete,0) = 0 Group by ED.TicketID) ED
ON T.TicketID = ED.TicketID
Left Join (Select  CAST(MAX(CAST(ISNULL(ReplySent,0) as INT)) AS BIT) as [Reply], TicketID From TicketEmailMap Group By TicketID) TEM
ON T.TicketID = TEM.TicketID
Left Join (Select Count(*) as [Notes], TicketID From Notes Where TicketID IS NOT NULL Group By TicketID) N
ON T.TicketID = N.TicketID
Left Join (Select Count(*) as Checklist, TicketID From JobChecklist Where TicketID IS NOT NULL Group By TicketID) CHECKLIST
ON T.TicketID = CHECKLIST.TicketID
Left Join (Select MAX(Date) as [DateChange],  TL.TicketID From ticketStatus_log TL Left Join Tickets T WITH(NOLOCK) ON TL.TicketID = T.TicketID Where ISNULL(T.IsComplete,0) = 0 Group By TL.TicketID) TLD
ON T.TicketID = TLD.TicketID
Left Join @DivEntityIDs DIVENT
ON E.EntityID = DIVENT.EntityID
Left Join @ExistingTicketIDs EXTIC
ON T.TicketID = EXTIC.TicketID
Left Join Projects P
ON T.ticketID = P.TicketID
Where ISNULL(T.IsComplete,0) = 0
--AND (@IsAdmin = 1 OR  
--(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 1  AND (T.UserID = @UserID  )) OR  
--(@IsAdmin = 0 AND ISNULL(@IsTicketManager,0) = 1) OR  
--(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 0 AND ISNULL(@IsTicketManager,0) = 0 AND DIVENT.EntityID IS NOT NULL)
--)  
AND (ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(T.TicketID AS VARCHAR) + ' ' + T.userID) > 0) )  
AND EXTIC.TicketID IS NULL  
AND ISNULL(T.IsMiTask,0) = 0  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketTypes) = 0 OR TT.LookupID IN (select TicketTypeID from @tblTicketTypes))  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketStatus) = 0 OR T.tStatus IN (select TicketStatusID from @tblTicketStatus))  

AND ((@ShowCompleted = 1 AND ((T.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%'))  
OR (@ShowCancelled = 1 AND ISNULL(ts.Value,'') LIKE '%cancel%')  
OR (@ShowCancelled = 0 AND @ShowCompleted = 0 AND (@TicketStatusList IS NULL OR @TicketStatusList = '') AND 
((@IncludeCompleted = 0 AND @IncludeCancelled = 1 AND ISNULL(T.isComplete,0) = 0 AND ISNULL(ts.Value,'') NOT LIKE '%complete%' AND ISNULL(ts.Value,'') NOT LIKE '%close%')
OR (@IncludeCompleted = 1 AND @IncludeCancelled = 0 AND ISNULL(ts.Value,'') NOT LIKE '%cancel%')
OR (@IncludeCompleted = 0 AND @IncludeCancelled = 0 AND ISNULL(T.isComplete,0) = 0 AND ISNULL(ts.Value,'') NOT LIKE '%complete%' AND ISNULL(ts.Value,'') NOT LIKE '%close%'  AND ISNULL(ts.Value,'') NOT LIKE '%cancel%')
OR (@IncludeCompleted = 1 AND @IncludeCancelled = 1)))
OR (@TicketStatusList is not null AND @TicketStatusList != '' AND CharIndex(',' + convert(varchar,TS.Value) +',' ,  ',' + @TicketStatusList + ',') > 0))
and (ISNULL(@TicketSubStatusList,'') = '' OR CharIndex(',' + convert(varchar,T.SubStatusID) +',' ,  ',' + @TicketSubStatusList + ',') > 0)  
and (ISNULL(@TicketSubSubStatusList,'') = '' OR CharIndex(',' + convert(varchar,T.SubSubStatusID) +',' ,  ',' + @TicketSubSubStatusList + ',') > 0)  
and (@TicketID IS NULL OR T.TicketID = @TicketID)  
and (ISNULL(@CreatedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LogByID) +',' ,  ',' + @CreatedByList + ',') > 0)  
and (ISNULL(@TicketTypeList,'') = '' OR CharIndex(',' + convert(varchar,TT.LookupID) +',' ,  ',' + @TicketTypeList + ',') > 0)   
and (ISNULL(@PriorityList,'') = '' OR CharIndex(',' + convert(varchar,T.PriorityID) +',' ,  ',' + @PriorityList + ',') > 0)  
and (ISNULL(@DivisionList,'') = '' OR CharIndex(',' + convert(varchar,T.DivID ) +',' ,  ',' + @DivisionList + ',') > 0)  
and (ISNULL(@TicketDepartment,'') = '' OR CharIndex(',' + convert(varchar,T.DepartmentID ) +',' ,  ',' + @TicketDepartment + ',') > 0)  
and (ISNULL(@EmployeeList,'') = '' OR CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @EmployeeList + ',') > 0)  
and (ISNULL(@ModifiedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LastModifiedBy ) +',' ,  ',' + @ModifiedByList + ',') > 0)  
and (ISNULL(@NotifyUsers,'') = '' OR T.TicketID IN (select TicketID from @TicketIDs))  
and (ISNULL(@TicketConfig,'') = '' OR T.TicketID IN (select TicketID from @TicketIDs)) 
and (ISNULL(@SelectedIDs,'') = '' OR CharIndex(',' + convert(varchar,T.ticketID ) +',' ,  ',' + @SelectedIDs + ',') > 0)  
and (ISNULL(@TypeList,'') = '' OR CharIndex(',' + convert(varchar,T.EntityTypeID ) +',' ,  ',' + @TypeList + ',') > 0)  
and (ISNULL(@TicketSource,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSourceID ) +',' ,  ',' + @TicketSource + ',') > 0)  
and (ISNULL(@SubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.EntitySubtypeID ) +',' ,  ',' + @SubTypeList + ',') > 0)  
and (ISNULL(@ProblemTypeListItems,'') = '' OR CharIndex(',' + convert(varchar,T.ProbType ) +',' ,  ',' + @ProblemTypeListItems + ',') > 0)  
and (ISNULL(@DateCaptured_StartDate,'') = '' OR CAST(T.DateCaptured as Date) >= CAST(@DateCaptured_StartDate as Date))  
and (ISNULL(@DateCaptured_EndDate,'') = '' OR CAST(T.DateCaptured as Date) <= CAST(@DateCaptured_EndDate as Date))  
and (ISNULL(@DateCompleted_StartDate,'') = '' OR (CAST(T.DateCompleted as Date) >= CAST(@DateCompleted_StartDate as Date) AND ((T.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))  
and (ISNULL(@DateCompleted_EndDate,'') = '' OR (CAST(T.DateCompleted as Date) <= CAST(@DateCompleted_EndDate as Date) AND ((T.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))
and (ISNULL(@DueDate_StartDate,'') = '' OR CAST(T.DateCaptured as Date) >= CAST(@DueDate_StartDate as Date))  
and (ISNULL(@DueDate_EndDate,'') = '' OR CAST(T.DateCaptured as Date) <= CAST(@DueDate_EndDate as Date))  
and (ISNULL(@FilterStatus,'') = '' OR CharIndex(LOWER(@FilterStatus),LOWER(TS.Value)) > 0)  
and (ISNULL(@Make,'') = '' OR CharIndex(LOWER(@Make),LOWER(ISNULL(MACHDET.MachineNumber,'') + ISNULL(MACHDET.MachineDescription,'') + ISNULL(MACHDET.MachineNumber,'') + ISNULL(AST.StockDescription,''))) > 0)  
and (ISNULL(@SerialNo,'') = '' OR CharIndex(LOWER(@SerialNo),LOWER(MACHDET.Serialno)) > 0)  
and (ISNULL(@Subject,'') = '' OR CharIndex(LOWER(@Subject),LOWER(T.tSubj)) > 0)  
and (ISNULL(@CompanyName,'') = '' OR CharIndex(LOWER(@CompanyName),LOWER(E.Company)) > 0)  
and (ISNULL(@MachineID,'') = '' OR MACHDET.MachineConfigID = @MachineID)  
and (@ShowArchived = 0 OR (@ShowArchived = 1 AND ISNULL(T.IsArchived,0) = 1))
and (@EntityID is Null OR E.EntityID = @EntityID) 
and (@ProjectID is Null OR T.projectID = @ProjectID OR p.ProjectID = @ProjectID) 
and (@ResolutionTypeList is null or @ResolutionTypeList = '' OR CharIndex(',' + convert(varchar,T.ResolutionType) +',' ,  ',' + @ResolutionTypeList + ',') > 0)
AND (@FilterTicketsDivision = 'FALSE' OR T.DivID IN (Select Distinct DivisionID From UserDivisions Where UserID = @UserID))
and (ISNULL(@Text,'') = '' OR t.tSubj LIKE '%'+@Text+'%' OR E.Company LIKE '%'+@Text+'%' OR EC.FirstName LIKE '%'+@Text+'%' OR EC.Surname LIKE '%'+@Text+'%' OR t.tResults LIKE '%'+@Text+'%'
 OR t.Reference LIKE '%'+@Text+'%' OR TT.Value LIKE '%'+@Text+'%' OR TS.Value LIKE '%'+@Text+'%' OR ISNULL(PROB.Value,T.ProbType) LIKE '%'+@Text+'%' OR PST.Value LIKE '%'+@Text+'%'
  OR t.tMessage LIKE '%'+@Text+'%' OR SEV.Value LIKE '%'+@Text+'%' OR S.Firstname LIKE '%'+@Text+'%' OR S.Surname LIKE '%'+@Text+'%' OR PR.Value LIKE '%'+@Text+'%') 
END



IF (ISNULL(@ShowCompleted,0) = 1 OR ISNULL(@ShowCancelled,0) = 1)
BEGIN
Insert Into #TicketList
Select 
	NULL as [RowNumber],
	NULL as [RowCount],
	T.TicketID,
	T.EntityId,
	T.UserID as [AssigneeID],
	T.EntityTypeID,
	T.IsMiTask,
	T.EntitySubtypeID,
	TC.EntityContactID as [EntityContactID],
	S.StaffID as UserID,
	T.LogByID,
	T.ResolutionType,
	T.DivID,
	DIV.Value as [Division],
	T.tStatus,
	T.tStatus as StatusID,
	T.tSubj as [Subject],
	T.Reference as Reference,
	T.tResults as tResults,
	T.BillingStatus,
	T.isComplete,
	CASE WHEN ISNULL(@CancelledSettingName,'') != '' AND T.tStatus = CAST(@CancelledSettingName as int) THEN CAST(1 as bit) ELSE CAST(0 as bit) END as IsCancelled,
	T.TicketSourceID,
	ticksour.Value TicketSourceName,
	T.LastModifiedBy as ModifiedBy,
	MODI.FirstName + ' ' + MODI.Surname AS [ModifiedUser],
	MODIS.StaffPicture as ModifiedByPicture,
	DATEDIFF(d,T.DateCaptured,ISNULL(T.DateCompleted,GETDATE())) as TicketDuration,
	CASE WHEN T.BillingStatus = 0 THEN 'Billable' WHEN T.BillingStatus = 1 THEN 'Non-Billable' ELSE billstat.Value end as BillingStatusName,
	TIM.HoursDone as TotalHours,
	T.LastModifiedDate as LastModifiedDate,
	T.DateCaptured as DateC,
	(CREA.FirstName + ' ' + CREA.Surname) as LoggedBy,
	CREAS.StaffPicture as LoggedByPicture,
	NULL as [Assignto],
	NULL as AssigntoNames,
	S.Firstname+' '+S.Surname + '~'+ S.StaffPicture as AssigntoNamesWithImage,
	E.Company,
	(EC.FirstName + ' ' + EC.Surname) as Contact,
	E.accountnum as CompanyAccountNo,  
	EC.Email as ContactEmail,  
	EC.Phone1 as ContactTel,  
	EC.Cell as MobileNo,
	EC.Additional2 as EmployeeNumber, 
	TT.Value as [TicketType],
	ISNULL(TT.Colour,'#000000') as TicketTypeColor,
	TT.LookupID as TicketTypeID,
	TS.Value as CurrentStatus,
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = T.tStatus AND isListStatus = 1 and ClassType = 'TicketStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = T.tStatus AND isListStatus = 1and ClassType = 'TicketStatus'),'#000000')) as StatusColor,
	T.ProbType as ProblemType,  
	T.ProbSubType as ProblemSubType,
	PST.Value as ProblemSubTypeName,
	ISNULL(PROB.Value,T.ProbType) as ProblemTypeName,
	ET.Value  as Client,
	ET.LookupID as [ClientTypeID],
	EST.Value as SubClient,
	EST.LinkLookupID as SubClientTypID,
	T.ReminderDateTime as DateR, 
	MACHDET.MacDetails as Machine, 
	MACHDET.MachineConfigID as MachineID,
	MACHDET.MachineDescription as MachineDescription,  
	MACHDET.MachineNumber as MachineNumber,  
	MACHDET.Serialno as Serialno, 
	AST.StockDescription as StockDescription, 
	TIM.HoursDone as [Hours],
	T.tMessage as ProblemDetails,
	SEV.Value as Severity,
	ISNULL(SEV.Colour,'#000000') as SeverityColor,
	T.percentageComplete,
	T.SeverityID, 
	ENTADD.[Address] as [AccountAddress],
	T.ticketIDLink,
	S.FirstName + ' ' + S.Surname as assignUser, 
	S.StaffPicture as assignUserImage,
	ISNULL(CREA.FirstName,'') + ' ' + ISNULL(CREA.Surname,'') + ISNULL('~'+CREAS.StaffPicture,'') as CreatedBy,
	T.DateCompleted,
	(CASE WHEN T.ResolutionType IS NOT NULL THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsResolutionEnable,
	T.PriorityID,  
	PR.Value as [Priority],
	ISNULL(PR.Colour,'#000000') as PriorityColor,
	CASE WHEN ISNULL(TIM.[HoursDone],0) <> 0 THEN 1 ELSE 0 END as isTimeCaptured,
	CASE WHEN ED.[Tickets] > 0 THEN 1 ELSE 0 END as isLinkedEmails,
	TEM.Reply as IsReply,
	CASE WHEN N.[Notes] > 0 THEN 1 ELSE 0 END as isNoteCaptured,
	CASE WHEN CHECKLIST.CheckList > 0 THEN 1 ELSE 0 END as isChecklistCaptured,
	(CASE WHEN T.DateCompleted IS NULL THEN DATEDIFF(d,TLD.[DateChange],GETDATE()) ELSE DATEDIFF(d,T.DateCaptured,T.DateCompleted) END) as DaysInStatus,
	T.projectID,
	P.ProjectName,
	(CASE WHEN (select COUNT(*) from ToDoList where ISNULL(isComplete,0) != 1 AND UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = T.ticketID) > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded,
	T.IsArchived,
	TSS.Value as SubStatus,
	ISNULL(TSS.Colour,'#000000') as SubStatusColor,
	TSSS.Value as SubSubStatus,
	ISNULL(TSSS.Colour,'#000000') as SubSubStatusColor,
	dep.Value as Department
From Tickets T WITH(NOLOCK)
Left Join (Select MAX(EntityContactID) as EntityContactID, TicketID From TicketContacts Group By TicketID) TC
ON T.TicketID = TC.TicketID
Left Join EntityContact EC
ON TC.EntitycontactID = EC.EntityContactID
Left Join Users U
ON T.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join Lookup DIV
ON T.DivID = DIV.LookupID
left join Lookup ticksour  
on T.TicketSourceID = ticksour.LookupID 
left join Lookup dep
on T.DepartmentID = dep.LookupID 
Left Join Users MODI
ON T.LastModifiedBy = MODI.UserID
Left Join Staff MODIS
ON MODI.StaffID = MODIS.StaffID
Left Join Lookup billstat  
on T.BillingStatus = billstat.LookupID 
Left Join (Select ISNULL(SUM(T.HoursDone),0) as [HoursDone], DA.GeneralDescription From DevAppointment DA Left Join Timesheet T ON DA.DevApptID = T.DevApptID Where DA.GeneralDescription IS NOT NULL AND T.TimesheetDate >= @DateCaptured_StartDate Group By DA.GeneralDescription) TIM
ON TIM.GeneralDescription = CONVERT(varchar,T.TicketID)
left join Users CREA  
on T.LogByID = CREA.UserID  
left join Staff CREAS  
on CREA.StaffID = CREAS.StaffID
Left Join Entity E
ON T.EntityID = E.EntityID
Left Join Lookup TT
ON T.TicketType = TT.LookupID
Left Join Lookup TS
ON T.tStatus = TS.LookupID
Left Join LinkLookup TSS
ON T.SubStatusID = TSS.LinkLookupID
Left Join LinkLookup TSSS
ON T.SubSubStatusID = TSSS.LinkLookupID
Left Join LinkLookup PST
ON T.ProbSubType = PST.LinkLookupID
Left Join Lookup PROB
ON (CASE ISNUMERIC(T.ProbType) WHEN 1 THEN Convert(int,T.ProbType) ELSE 0 END) = PROB.LookupID
Left Join Lookup ET  
on T.EntityTypeID = ET.LookupID  
Left Join LinkLookup EST  
on T.EntitySubtypeID = EST.LinkLookupID 
Left Join TicketMachine TICMACH  
on T.ticketID = TICMACH.TicketID  
Left Join (Select (ISNULL(MachineNumber,'') + ISNULL((' - ' + MachineDescription),'')) as MacDetails, * From MachineDetails) MACHDET  
on TICMACH.MachineID = MACHDET.MachineConfigID
Left Join AccStock AST 
on MACHDET.StockID = AST.StockID 
Left Join Lookup SEV  
on T.SeverityID = SEV.LookupID
Left Join (Select EntityID,MAX(ISNULL(Address1,'')) + MAX(ISNULL(Address2,'')) + MAX(ISNULL(Address3,'')) as [Address] From EntityAddress Group By EntityID) ENTADD
ON E.EntityID = ENTADD.EntityID
left join Lookup PR  
on T.PriorityID = PR.LookupID
Left Join (Select COUNT(*) as [Tickets],ED.TicketID  From EntityDocument ED Left Join Tickets T WITH(NOLOCK) ON ED.TicketID = T.TicketID where ED.TicketID IS NOT NULL AND (ED.Name LIKE '%.eml%') Group by ED.TicketID) ED
ON T.TicketID = ED.TicketID
Left Join (Select  CAST(MAX(CAST(ISNULL(ReplySent,0) as INT)) AS BIT) as [Reply], TicketID From TicketEmailMap Group By TicketID) TEM
ON T.TicketID = TEM.TicketID
Left Join (Select Count(*) as [Notes], TicketID From Notes Where TicketID IS NOT NULL Group By TicketID) N
ON T.TicketID = N.TicketID
Left Join (Select Count(*) as Checklist, TicketID From JobChecklist Where TicketID IS NOT NULL Group By TicketID) CHECKLIST
ON T.TicketID = CHECKLIST.TicketID
Left Join (Select MAX(Date) as [DateChange],  TL.TicketID From ticketStatus_log TL Left Join Tickets T WITH(NOLOCK) ON TL.TicketID = T.TicketID Group By TL.TicketID) TLD
ON T.TicketID = TLD.TicketID
Left Join @DivEntityIDs DIVENT
ON E.EntityID = DIVENT.EntityID
Left Join @ExistingTicketIDs EXTIC
ON T.TicketID = EXTIC.TicketID
Left Join Projects P
ON T.ticketID = P.TicketID
Where 
--(@IsAdmin = 1 OR  
--(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 1  AND (T.UserID = @UserID  )) OR  
--(@IsAdmin = 0 AND ISNULL(@IsTicketManager,0) = 1) OR  
--(@IsAdmin = 0 AND ISNULL(@IsTechnician,0) = 0 AND ISNULL(@IsTicketManager,0) = 0 AND DIVENT.EntityID IS NOT NULL)
--)  
 (ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(T.TicketID AS VARCHAR) + ' ' + T.userID) > 0) )  
AND EXTIC.TicketID IS NULL  
AND ISNULL(T.IsMiTask,0) = 0  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketTypes) = 0 OR TT.LookupID IN (select TicketTypeID from @tblTicketTypes))  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketStatus) = 0 OR T.tStatus IN (select TicketStatusID from @tblTicketStatus))  
AND ((@ShowCompleted = 1 AND ((T.isComplete = 1 OR ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%' OR ISNULL(ts.Value,'') = @CompleteSettingName))  
OR (@ShowCancelled = 1 AND ISNULL(ts.Value,'') LIKE '%cancel%')  
OR (@ShowCancelled = 0 AND @ShowCompleted = 0 AND (@TicketStatusList IS NULL OR @TicketStatusList = '') AND ISNULL(T.isComplete,0) = 0 AND ISNULL(ts.Value,'') NOT LIKE '%complete%' AND ISNULL(ts.Value,'') NOT LIKE '%close%'  AND ISNULL(ts.Value,'') NOT LIKE '%cancel%')  
OR (@TicketStatusList is not null AND @TicketStatusList != '' AND CharIndex(',' + convert(varchar,TS.Value) +',' ,  ',' + @TicketStatusList + ',') > 0))
and (@TicketID IS NULL OR T.TicketID = @TicketID)  
and (ISNULL(@TicketSubStatusList,'') = '' OR CharIndex(',' + convert(varchar,T.SubStatusID) +',' ,  ',' + @TicketSubStatusList + ',') > 0) 
and (ISNULL(@TicketSubSubStatusList,'') = '' OR CharIndex(',' + convert(varchar,T.SubSubStatusID) +',' ,  ',' + @TicketSubSubStatusList + ',') > 0)  
and (ISNULL(@CreatedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LogByID) +',' ,  ',' + @CreatedByList + ',') > 0)  
and (ISNULL(@TicketTypeList,'') = '' OR CharIndex(',' + convert(varchar,TT.LookupID) +',' ,  ',' + @TicketTypeList + ',') > 0)   
and (ISNULL(@PriorityList,'') = '' OR CharIndex(',' + convert(varchar,T.PriorityID) +',' ,  ',' + @PriorityList + ',') > 0)  
and (ISNULL(@DivisionList,'') = '' OR CharIndex(',' + convert(varchar,T.DivID ) +',' ,  ',' + @DivisionList + ',') > 0)  
and (ISNULL(@TicketDepartment,'') = '' OR CharIndex(',' + convert(varchar,T.DepartmentID ) +',' ,  ',' + @TicketDepartment + ',') > 0)  
and (ISNULL(@EmployeeList,'') = '' OR CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @EmployeeList + ',') > 0)  
and (ISNULL(@ModifiedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LastModifiedBy ) +',' ,  ',' + @ModifiedByList + ',') > 0)  
and (ISNULL(@NotifyUsers,'') = '' OR T.TicketID IN (select TicketID from @TicketIDs))  
and (ISNULL(@TicketConfig,'') = '' OR T.TicketID IN (select TicketID from @TicketIDs))  
and (ISNULL(@TypeList,'') = '' OR CharIndex(',' + convert(varchar,T.EntityTypeID ) +',' ,  ',' + @TypeList + ',') > 0)  
and (ISNULL(@SelectedIDs,'') = '' OR CharIndex(',' + convert(varchar,T.ticketID ) +',' ,  ',' + @SelectedIDs + ',') > 0) 
and (ISNULL(@TicketSource,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSourceID ) +',' ,  ',' + @TicketSource + ',') > 0)  
and (ISNULL(@SubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.EntitySubtypeID ) +',' ,  ',' + @SubTypeList + ',') > 0)  
and (ISNULL(@ProblemTypeListItems,'') = '' OR CharIndex(',' + convert(varchar,T.ProbType ) +',' ,  ',' + @ProblemTypeListItems + ',') > 0)  
and (ISNULL(@DateCaptured_StartDate,'') = '' OR CAST(T.DateCaptured as Date) >= CAST(@DateCaptured_StartDate as Date))  
and (ISNULL(@DateCaptured_EndDate,'') = '' OR CAST(T.DateCaptured as Date) <= CAST(@DateCaptured_EndDate as Date))  
and (ISNULL(@DateCompleted_StartDate,'') = '' OR (CAST(T.DateCompleted as Date) >= CAST(@DateCompleted_StartDate as Date) AND ((T.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))  
and (ISNULL(@DateCompleted_EndDate,'') = '' OR (CAST(T.DateCompleted as Date) <= CAST(@DateCompleted_EndDate as Date) AND ((T.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))
and (ISNULL(@DueDate_StartDate,'') = '' OR CAST(T.DateCaptured as Date) >= CAST(@DueDate_StartDate as Date))  
and (ISNULL(@DueDate_EndDate,'') = '' OR CAST(T.DateCaptured as Date) <= CAST(@DueDate_EndDate as Date))  
and (ISNULL(@FilterStatus,'') = '' OR CharIndex(LOWER(@FilterStatus),LOWER(TS.Value)) > 0)  
and (ISNULL(@Make,'') = '' OR CharIndex(LOWER(@Make),LOWER(ISNULL(MACHDET.MachineNumber,'') + ISNULL(MACHDET.MachineDescription,'') + ISNULL(MACHDET.MachineNumber,'') + ISNULL(AST.StockDescription,''))) > 0)  
and (ISNULL(@SerialNo,'') = '' OR CharIndex(LOWER(@SerialNo),LOWER(MACHDET.Serialno)) > 0)  
and (ISNULL(@Subject,'') = '' OR CharIndex(LOWER(@Subject),LOWER(T.tSubj)) > 0)  
and (ISNULL(@CompanyName,'') = '' OR CharIndex(LOWER(@CompanyName),LOWER(E.Company)) > 0)  
and (ISNULL(@MachineID,'') = '' OR MACHDET.MachineConfigID = @MachineID)  
and (@ShowArchived = 0 OR (@ShowArchived = 1 AND ISNULL(T.IsArchived,0) = 1))
and (@EntityID is Null OR E.EntityID = @EntityID) 
and (@ProjectID is Null OR T.projectID = @ProjectID OR p.ProjectID = @ProjectID) 
and (@ResolutionTypeList is null or @ResolutionTypeList = '' OR CharIndex(',' + convert(varchar,T.ResolutionType) +',' ,  ',' + @ResolutionTypeList + ',') > 0)
AND (@FilterTicketsDivision = 'FALSE' OR T.DivID IN (Select Distinct DivisionID From UserDivisions Where UserID = @UserID))
and (ISNULL(@Text,'') = '' OR t.tSubj LIKE '%'+@Text+'%' OR E.Company LIKE '%'+@Text+'%' OR EC.FirstName LIKE '%'+@Text+'%' OR EC.Surname LIKE '%'+@Text+'%' OR t.tResults LIKE '%'+@Text+'%'
 OR t.Reference LIKE '%'+@Text+'%' OR TT.Value LIKE '%'+@Text+'%' OR TS.Value LIKE '%'+@Text+'%' OR ISNULL(PROB.Value,T.ProbType) LIKE '%'+@Text+'%' OR PST.Value LIKE '%'+@Text+'%'
  OR t.tMessage LIKE '%'+@Text+'%' OR SEV.Value LIKE '%'+@Text+'%' OR S.Firstname LIKE '%'+@Text+'%' OR S.Surname LIKE '%'+@Text+'%' OR PR.Value LIKE '%'+@Text+'%') 
END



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
WHEN 37 THEN 'Priority' 
WHEN 38 THEN 'TicketID' 
WHEN 39 THEN 'TicketID' 
WHEN 40 THEN 'TicketID' 
WHEN 41 THEN 'TicketID' 
WHEN 42 THEN 'TicketID' 
WHEN 43 THEN 'IsToDoAdded' 
WHEN 44 THEN 'SubStatus' 
WHEN 45 THEN 'SubSubStatus' 
WHEN 46 THEN 'Department' 
WHEN 47 THEN 'IsArchived'
                     WHEN 0 THEN 'TicketID' END  
  
SET @DynamicSQL = 'UPDATE #TicketList SET [RowNumber] = R FROM(SELECT TICKETID, ROW_NUMBER() OVER (ORDER BY ' + @Colname + ' ' + ISNULL(@SortOrder,'desc') + ') AS R FROM #TicketList) AS A WHERE A.TicketID = #TicketList.TicketID'  
  
EXEC sp_executesql @DynamicSQL  
  
SELECT * FROM #TicketList  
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
  
IF(ISNULL(@ShowStatusBlocks,1) = 1)
BEGIN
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
END
SELECT * FROM @StatusTotals ORDER BY Position  
  
DROP TABLE #TicketList
GO