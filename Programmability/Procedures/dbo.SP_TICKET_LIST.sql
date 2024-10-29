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
@ShowArchived as BIT = 0,
@ReportedProblemType nvarchar(max) = null,
@ReportedProblemSubType nvarchar(max) = null,
@ResolutionMethodList nvarchar(max) = NULL,
@TicketSubTypeList nvarchar(max) = null,
@TicketSubSubTypeList nvarchar(max) = null,
@PremisesType nvarchar(50),  
@PremisesValueIDs nvarchar(1000) 
)  
AS 
--DECLARE @Start int =0  
--DECLARE @Length int =10
--DECLARE @UserID int =1  
--DECLARE @RoleID int =1
--DECLARE @IsAdmin bit =1  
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
--DECLARE @EmployeeList nvarchar(max) ='1162,1266,1,1298,1163,1164,1212,1233,1166,1207,1282,1301,1223,1342,1284,1168,1248,1257,1343,1267,1159,1261,1237,1292,1273,1293,1262,1208,1161,1244,1295,1160,1297,1271,1258,1288,1219,1289,1347,1203,1270,1158,1294,1252,1228,1222,1156,1559,1251,1153,1155,1213,1246,1296,1302,1214,1151,1152,1221,1250,1142,1307,1149,1560,1313,1314,1255,1305,1144,1210,1224,1209,1256,1115,1278,1242,1303,1145,1146,1147,1148,1318,1243,1279,1137,1315,1249,1345,1309,1321,1240,1291,1138,1139,1140,1141,1308,1285,1235,1561,1121,1122,1323,1117,1211,1123,1124,1220,1272,1231,1239,1118,1119,1120,1320,1310,1225,1562,1268,1316,1352,1319,1132,1133,1135,1230,1281,1127,1129,1304,1200,1215,1201,1202,1254,1236,1253,1183,1184,1185,1198,1226,1181,1182,1232,1275,1354,1269,1171,1172,1322,1196,1299,1283,1173,1174,1175,1176,1311,1238,1177,1178,1179,1276,1169,1170,1277,1197,1287,1216,1192,1194,1195,1326,1300,1241,1290,1259,1317,1260,1189,1191,1265,1329,1338,1330,1332,1333,1334,1335,1336,1337,1234,1205,1217,1247,1206,1264,1186,1187,1188'  
--DECLARE @NotifyUsers nvarchar(max) =''  
--DECLARE @CompanyName nvarchar(max) =NULL
--DECLARE @MachineID int =NULL  
--DECLARE @DateCaptured_StartDate DateTime ='2023-03-01 00:00:00'  
--DECLARE @DateCaptured_EndDate DateTime ='2023-03-08 00:00:00' 
--DECLARE @DueDate_StartDate DateTime =NULL  
--DECLARE @DueDate_EndDate DateTime =NULL  
--DECLARE @SortBy int =0 
--DECLARE @SortOrder Nvarchar(max) =NULL 
--DECLARE @IsTicketManager as BIT = 1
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
--DECLARE @TicketConfig nvarchar(max) = ''
--DECLARE @IncludeCompleted as BIT = 0
--DECLARE @IncludeCancelled as BIT = 0
--DECLARE @TicketDepartment nvarchar(max) = ''
--DECLARE @TicketSubStatusList nvarchar(max) = ''
--DECLARE @TicketSubSubStatusList nvarchar(max) = ''
--DECLARE @Text nvarchar(max) = null
--DECLARE @CreatedByList nvarchar(max) = ''
--DECLARE @ShowArchived as BIT = 0
--DECLARE @ProjectID AS INT = NULL
--DECLARE @ReportedProblemSubType AS nvarchar(max)
--DECLARE @ReportedProblemType AS nvarchar(max)

--SET @Start=0
--SET @Length=10
--SET @UserID=1391
--SET @RoleID=7
--SET @IsAdmin=0
--SET @IsClientUser=0
--SET @IsTicketManager=1
--SET @DefaultCustomer=NULL
--SET @ShowCompleted=0
--SET @ShowCancelled=0
--SET @TicketStatusList=''
--SET @TicketSubStatusList=''
--SET @TicketSubSubStatusList=''
--SET @TicketID=NULL
--SET @TicketTypeList=''
--SET @ResolutionTypeList=''
--SET @FilterStatus=NULL
--SET @DivisionList=''
--SET @TypeList=''
--SET @TicketSource=''
--SET @TicketConfig=''
--SET @TicketDepartment=''
--SET @SubTypeList=''
--SET @ProblemTypeListItems=''
--SET @SerialNo=NULL
--SET @Subject=NULL
--SET @Make=NULL
--SET @EmployeeList='1651'
--SET @ModifiedByList=''
--SET @CreatedByList=''
--SET @NotifyUsers=''
--SET @CompanyName=NULL
--SET @MachineID=NULL
--SET @DateCaptured_StartDate='2024-01-15 00:00:00'
--SET @DateCaptured_EndDate='2024-03-15 00:00:00'
--SET @DateCompleted_StartDate=NULL
--SET @DateCompleted_EndDate=NULL
--SET @DueDate_StartDate=NULL
--SET @DueDate_EndDate=NULL
--SET @search=NULL
--SET @PriorityList=''
--SET @EntityID=NULL
--SET @PageType='TicketStatus'
--SET @SelectedIDs=''
--SET @ProjectID=NULL
--SET @IncludeCompleted=0
--SET @IncludeCancelled=0
--SET @Text=NULL
--SET @ShowArchived=0
--SET @ReportedProblemType=''
--SET @ReportedProblemSubType=''
--SET @SortBy=0
--SET @SortOrder=NULL

------------------------------------------------
--created by    : 
--created date  :
--modified by   : Hashir Akhtar
--date modified : 2024/08/013
--comment		: Increase the size of description
--				:
------------------------------------------------

Declare @EnableTicketTypeConfig varchar(50)  
set @EnableTicketTypeConfig = (select SettingValue from SystemSetting where SettingName = 'ENABLE_TICKET_TYPE_CONFIGURATION')  

Declare @UserTicketTypeIDs Table  
(  
  TicketTypeID int  
)  
  
IF(@EnableTicketTypeConfig = 'TRUE')  
BEGIN  
 Insert into @UserTicketTypeIDs(TicketTypeID)  
 select LookupID from ClientUserConfig where Type = 'TicketType' AND UserID = @UserID  
END  

DECLARE @CompleteSettingValue varchar(10) = (Select Settingvalue From SystemSetting where SettingName = 'TICKET_COMPLETED_STATUS')
DECLARE @CompleteSettingName varchar(max) = (Select Value From Lookup where LookupID = @CompleteSettingValue)

DECLARE @CancelledSettingValue varchar(10) = (Select Settingvalue From SystemSetting where SettingName = 'TICKET_CANCELLED_STATUS')
DECLARE @CancelledSettingName int = (Select LookupID From Lookup where LookupID = @CancelledSettingValue)

DECLARE @UserModuleID int
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'TicketReport')

Declare @DefaultClient int=(select top 1 Default_Customer from Users where UserID=@UserID)
DECLARE @tblEntityIDs TABLE  
(  
 EntityID int  
)
IF @IsClientUser='true'
BEGIN
	Insert into @tblEntityIDs Values(@DefaultClient)
	Insert into @tblEntityIDs
	select ClientID from UserClientMapping where UserID=@UserID
END

IF OBJECT_ID('tempdb.dbo.#TicketList', 'U') IS NOT NULL  
  DROP TABLE #TicketList;  
CREATE TABLE #TicketList (  
ID int IDENTITY(1,1),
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
Division nvarchar(100),  
tStatus int,
StatusID int,  
Subject nvarchar(1000),  
Reference varchar(5000),  
tResults varchar(5000),  
BillingStatus int,  
IsComplete bit,  
IsCancelled bit,  
TicketSourceID int,  
TicketSourceName nvarchar(1000),  
ModifiedBy int,  
ModifiedUser nvarchar(100),  
ModifiedByPicture nvarchar(max),  
TicketDuration int, 
TicketWorkDaysDuration int, 
BillingStatusName nvarchar(100),  
TotalHours decimal(18,2),  
LastModifiedDate datetime,  
DateC datetime,  
LoggedBy nvarchar(100),  
LoggedByPicture nvarchar(max),  
AssignTo nvarchar(100),  
AssigntoNames nvarchar(500),  
AssigntoNamesWithImage nvarchar(max),  
Company nvarchar(500),  
Contact nvarchar(100),  
CompanyAccountNo nvarchar(100),  
ContactEmail nvarchar(100),  
ContactTel nvarchar(100),  
MobileNo nvarchar(100),  
EmployeeNumber nvarchar(100),  
TicketType nvarchar(100),  
TicketTypeColor nvarchar(100),  
TicketTypeID int,  
CurrentStatus nvarchar(100),  
StatusColor nvarchar(100),
ProblemType nvarchar(100),  
ProblemSubType nvarchar(100),  
ProblemSubTypeName nvarchar(100),  
ProblemTypeName nvarchar(100),  
Client nvarchar(500),
ClientTypeID int,
SubClient nvarchar(500),  
SubClientID int,
DateR datetime,  
Machine nvarchar(500),  
MachineID int,  
MachineDescription nvarchar(1000),  
MachineNumber nvarchar(100),  
SerialNo nvarchar(100),  
StockDescription nvarchar(1000),  
[Hours] decimal(18,2),  
[ProblemDetails] varchar(max),  
Severity nvarchar(100),  
SeverityColor nvarchar(100),  
PercentageComplete int,  
SeverityID int,  
AccountAddress nvarchar(1000),  
TicketIDLink int,  
AssignUser nvarchar(100),  
AssignUserImage nvarchar(max),  
CreatedBy nvarchar(200),  
DateCompleted datetime,  
IsResolutionEnable bit,  
PriorityID int,  
[Priority] nvarchar(100),
PriorityColor nvarchar(100),
isTimeCaptured bit,  
isLinkedEmails bit,
IsReply bit,  
isNoteCaptured bit,
isChecklistCaptured bit,
DaysInStatus int,
ProjectID int,
ProjectName nvarchar(100),
IsToDoAdded bit,
IsArchived bit,
SubStatus nvarchar(100),
SubStatusColor nvarchar(100),
SubSubStatus nvarchar(100),
SubSubStatusColor nvarchar(100),
Department varchar(100),
ReportedProblemTypeName varchar(100),
ReportedProblemSubTypeName varchar(100),
LinkedTickets varchar(1000),
LinkedTicketAssignee varchar(500),
AdditionalText1 varchar(500),
AdditionalText2 varchar(500),
ResolutionTypeText varchar(100),
[Description] varchar(8000),
ResolutionMethodText varchar(100),
TicketDescription varchar(5000),
TicketSubType nvarchar(100),
TicketSubTypeColor nvarchar(100),
TicketSubSubType nvarchar(100),
TicketSubSubTypeColor nvarchar(100),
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

Declare @LinkedTicketAssigneeTicketIDs Table  
(  
  TicketID int  
)  

IF(ISNULL(@EmployeeList,'') != '')
BEGIN
	insert into @LinkedTicketAssigneeTicketIDs
	select ltm.TicketID from Tickets ts 
	join LinkedTicketMapping ltm on ts.ticketID = ltm.LinkedTicketID
	join Users u on ts.userID = u.UserID
	where CharIndex(',' + convert(varchar,u.StaffID) +',' ,  ',' + @EmployeeList + ',') > 0
END
  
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
	   set @CompanyName=null
       Insert into @DivEntityIDs  
       select @DefaultCustomer  
End  
  
if(@NotifyUsers IS NOT NULL AND @NotifyUsers != '')  
Begin  
       Insert into @TicketIDs  
       select TicketID from TicketReportAssignee  
   where CharIndex(',' + convert(varchar,AssigneeID) +',' ,  ',' + @NotifyUsers + ',') > 0  
End  
 
IF(@TicketID IS NOT NULL)
BEGIN
Insert into @ExistingTicketIDs  
select ticketIDLink from Tickets jt WITH(NOLOCK) where jt.ticketIDLink IS NOT NULL AND jt.ticketIDLink != @TicketID 
END
ELSE
BEGIN
Insert into @ExistingTicketIDs  
select ticketIDLink from Tickets jt WITH(NOLOCK) where jt.ticketIDLink IS NOT NULL
END
  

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
	MODIS.FirstName + ' ' + MODIS.Surname AS [ModifiedUser],
	MODIS.StaffPicture as ModifiedByPicture,
	DATEDIFF(d,T.DateCaptured,ISNULL(T.DateCompleted,GETDATE())) 
	as TicketDuration,
	(DATEDIFF(dd, T.DateCaptured, ISNULL(T.DateCompleted,GETDATE())) - (datediff(wk, T.DateCaptured, ISNULL(T.DateCompleted,GETDATE())) * 2) -
       (case when datepart(dw, T.DateCaptured) = 1 then 1 else 0 end) +
      case when datepart(dw, ISNULL(T.DateCompleted,GETDATE())) = 1 then 1 else 0 end)
	as TicketWorkDaysDuration,
	CASE WHEN T.BillingStatus = 0 THEN 'Billable' WHEN T.BillingStatus = 1 THEN 'Non-Billable' ELSE billstat.Value end as BillingStatusName,
	TIM.HoursDone as TotalHours,
	T.LastModifiedDate as LastModifiedDate,
	T.DateCaptured as DateC,
	(CREAS.FirstName + ' ' + CREAS.Surname) as LoggedBy,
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
	E.AccountNo as CompanyAccountNo,  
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
	T.ProbType as ProblemTypeName,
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
	ISNULL(CREAS.FirstName,'') + ' ' + ISNULL(CREAS.Surname,'') + ISNULL('~'+CREAS.StaffPicture,'') as CreatedBy,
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
	dep.Value as Department,
	RPT.Value as ReportedProblemTypeName,
	RPST.Value as ReportedProblemSubTypeName,
	LinkedTickets = JSON_VALUE(    
       REPLACE(    
        (Select _ = CONVERT(varchar,LT.LinkedTicketID) From LinkedTicketMapping LT Where LT.TicketID = T.ticketID FOR JSON PATH)    
        ,'"},{"_":"',','),'$[0]._'),
	(select top 1 s.Firstname + ' ' + s.Surname + '~' + (ISNULL(s.StaffPicture,'')) from LinkedTicketMapping ltm join Tickets lt on ltm.LinkedTicketID=lt.ticketID join Users u on lt.userID=u.UserID join Staff s on u.StaffID=s.StaffID where ltm.TicketID = T.ticketID order by LinkTicketMappingID desc),
	T.AdditionalText1,
	T.AdditionalText2,
	ISNULL(LRT.Value,'') as ResolutionTypeText,
	 ISNULL(T.tResults,'') as Description,
	 ISNULL(LMT.Value,'') as ResolutionMethodText,
	 T.TicketDescription as TicketDescription,
	 TST.Value as TicketSubType,
	ISNULL(TST.Colour,'#000000') as TicketSubTypeColor,
	TSST.Value as TicketSubSubType,
	ISNULL(TSST.Colour,'#000000') as TicketSubSubTypeColor
From Tickets T WITH(NOLOCK)
Left Join (Select MAX(EntityContactID) as EntityContactID, TicketID From TicketContacts Group By TicketID) TC
	ON T.TicketID = TC.TicketID
Left Join (SELECT EntityContactID,FirstName,Surname,Email,Phone1,Cell,Additional2 FROM EntityContact) EC
	ON TC.EntitycontactID = EC.EntityContactID
Left Join (SELECT UserID,StaffID FROM Users) U
	ON T.UserID = U.UserID
Left Join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) S
	ON U.StaffID = S.StaffID
Left Join Lookup DIV
	ON T.DivID = DIV.LookupID
	AND DIV.Class = 'divisions'
left join Lookup ticksour
	on T.TicketSourceID = ticksour.LookupID 
	AND ticksour.Class = 'TicketSource'
left join Lookup LRT
	on T.ResolutionType = LRT.LookupID 
	AND LRT.Class = 'ResolutionType'
left join Lookup dep
	on T.DepartmentID = dep.LookupID 
	AND dep.Class = 'jobdepartment'
	left join Lookup RPT
	on T.ReportedProblemType = RPT.LookupID 
	AND RPT.Class = 'ReportedProblemType'
left join LinkLookup RPST
	on T.ReportedProblemSubType = RPST.LinkLookupID 
Left Join (SELECT UserID,StaffID FROM Users) MODI
	ON T.LastModifiedBy = MODI.UserID
Left Join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) MODIS
	ON MODI.StaffID = MODIS.StaffID
Left Join Lookup billstat  
	on T.BillingStatus = billstat.LookupID 
	AND billStat.Class = 'Billing Status'
Left Join (Select ISNULL(SUM(T.HoursDone),0) as [HoursDone], DA.GeneralDescription From DevAppointment DA Left Join Timesheet T ON DA.DevApptID = T.DevApptID Where DA.GeneralDescription IS NOT NULL AND T.TimesheetDate >= @DateCaptured_StartDate Group By DA.GeneralDescription) TIM
	ON TIM.GeneralDescription = CONVERT(varchar,T.TicketID)
left join (SELECT UserID,StaffID FROM Users) CREA  
	on T.LogByID = CREA.UserID  
left join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) CREAS  
	on CREA.StaffID = CREAS.StaffID
Left Join V_OnlineCompaniesListView E
	ON T.EntityID = E.EntityID
Left Join Lookup TT
	ON T.TicketType = TT.LookupID
	AND TT.Class = 'TicketType'
Left Join Lookup TS
	ON T.tStatus = TS.LookupID
	AND TS.Class = 'TicketStatus'
Left Join LinkLookup TSS
	ON T.SubStatusID = TSS.LinkLookupID
	AND TSS.Class = 'TicketSubStatus'
Left Join LinkLookup TSSS
	ON T.SubSubStatusID = TSSS.LinkLookupID
	AND TSSS.Class = 'TicketSubSubStatus'
Left Join LinkLookup TST
	ON T.TicketSubTypeID = TST.LinkLookupID
	AND TST.Class = 'TicketSubType'
Left Join LinkLookup TSST
	ON T.TicketSubSubTypeID = TSST.LinkLookupID
	AND TSST.Class = 'TicketSubSubType'
Left Join LinkLookup PST
	ON T.ProbSubType = PST.LinkLookupID
	AND PST.Class = 'ProblemSubType'
Left Join Lookup ET  
	on ISNULL(T.EntityTypeID,E.EntityTypeID) = ET.LookupID 
	AND ET.class = 'Type'
Left Join LinkLookup EST  
	on ISNULL(T.EntitySubtypeID,E.entitysubtypeid) = EST.LinkLookupID 
Left Join (SELECT TicketID,MachineID FROM TicketMachine where TicketID is not null) TICMACH  
	on T.ticketID = TICMACH.TicketID
Left Join (Select (ISNULL(MachineNumber,'') + ISNULL((' - ' + MachineDescription),'')) as MacDetails, * From MachineDetails) MACHDET  
	on TICMACH.MachineID = MACHDET.MachineConfigID
Left Join (SELECT StockID,StockDescription FROM AccStock) AST 
	on MACHDET.StockID = AST.StockID 
Left Join Lookup SEV  
	on T.SeverityID = SEV.LookupID
	AND SEV.Class = 'TicketSeverity'
Left Join (Select EntityID,MAX(ISNULL(Address1,'')) + MAX(ISNULL(Address2,'')) + MAX(ISNULL(Address3,'')) as [Address] From EntityAddress Group By EntityID) ENTADD
	ON E.EntityID = ENTADD.EntityID
left join Lookup PR  
	on T.PriorityID = PR.LookupID
	AND PR.Class = 'TicketPriority'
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
Left Join (SELECT ProjectID,TicketID,ProjectName FROM Projects) P
	ON T.ticketID = P.TicketID
LEFT JOIN @tblTicketTypes WTT
	ON WTT.TicketTypeID = TT.LookupID
LEFT JOIN @tblTicketStatus WTS
	ON WTS.TicketStatusID = T.tStatus
LEFT JOIN @TicketIDs WT
	ON WT.TicketID = T.TicketID
LEFT JOIN @LinkedTicketAssigneeTicketIDs LTA
	ON LTA.TicketID = T.TicketID
LEFT JOIN UserDivisions UD
	ON UD.USerID = @UserID 
	AND UD.DivisionID = T.DivID
left join Lookup LMT
	on T.ResolutionMethodID = LMT.LookupID 
	AND LMT.Class = 'ResolutionMethod'
left join @tblEntityIDs UCM 
	on T.EntityID=UCM.EntityID
LEFT JOIN AddTicketLink ATL
	ON T.ticketID = ATL.TicketID 
Where ISNULL(T.IsComplete,0) = 0
AND (@IsAdmin = 1 OR (@IsAdmin = 0 AND ISNULL(@IsClientUser,0) = 1 AND DIVENT.EntityID IS NOT NULL) OR (@IsAdmin = 0 AND ISNULL(@IsClientUser,0) = 0))
AND (ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(T.TicketID AS VARCHAR) + ' ' + T.userID) > 0) )  
AND EXTIC.TicketID IS NULL  
AND ISNULL(T.IsMiTask,0) = 0  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketTypes) = 0 OR WTT.TicketTypeID IS NOT NULL)  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketStatus) = 0 OR WTS.TicketStatusID IS NOT NULL) 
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
and (ISNULL(@ReportedProblemType,'') = '' OR CharIndex(',' + convert(varchar,T.ReportedProblemType) +',' ,  ',' + @ReportedProblemType + ',') > 0) 
and (ISNULL(@ReportedProblemSubType,'') = '' OR CharIndex(',' + convert(varchar,T.ReportedProblemSubType) +',' ,  ',' + @ReportedProblemSubType + ',') > 0) 
and (ISNULL(@TicketTypeList,'') = '' OR CharIndex(',' + convert(varchar,TT.LookupID) +',' ,  ',' + @TicketTypeList + ',') > 0)   
and ((select COUNT(*) from @UserTicketTypeIDs) = 0 OR T.TicketType IN (select TicketTypeID from @UserTicketTypeIDs)) 
and (ISNULL(@PriorityList,'') = '' OR CharIndex(',' + convert(varchar,T.PriorityID) +',' ,  ',' + @PriorityList + ',') > 0)  
and (ISNULL(@DivisionList,'') = '' OR CharIndex(',' + convert(varchar,T.DivID ) +',' ,  ',' + @DivisionList + ',') > 0)  
and (ISNULL(@TicketDepartment,'') = '' OR CharIndex(',' + convert(varchar,T.DepartmentID ) +',' ,  ',' + @TicketDepartment + ',') > 0)  
and (ISNULL(@EmployeeList,'') = '' OR CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @EmployeeList + ',') > 0  OR LTA.TicketID IS NOT NULL)  
and (ISNULL(@ModifiedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LastModifiedBy ) +',' ,  ',' + @ModifiedByList + ',') > 0)  
and (ISNULL(@NotifyUsers,'') = '' OR WT.TicketID IS NOT NULL)  
and (ISNULL(@TicketConfig,'') = '' OR WT.TicketID IS NOT NULL) 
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
and (ISNULL(@TicketSubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSubTypeID) +',' ,  ',' + @TicketSubTypeList + ',') > 0)  
and (ISNULL(@TicketSubSubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSubSubTypeID) +',' ,  ',' + @TicketSubSubTypeList + ',') > 0)  
and (ISNULL(@CompanyName,'') = '' OR (E.Company+' - ' +E.AccountNo) LIKE '%'+@CompanyName+'%' OR E.AccountNo LIKE '%'+@CompanyName+'%' OR E.SalesCons LIKE '%'+@CompanyName+'%' OR E.Switchboard LIKE '%'+@CompanyName+'%'
 OR E.comptel LIKE '%'+@CompanyName+'%' OR E.LegalName LIKE '%'+@CompanyName+'%' OR E.Email LIKE '%'+@CompanyName+'%' OR E.Comments LIKE '%'+@CompanyName+'%'
  OR E.DefaultContact LIKE '%'+@CompanyName+'%' OR E.Fax LIKE '%'+@CompanyName+'%' OR E.GPSDirection LIKE '%'+@CompanyName+'%'
   OR E.ReportCategory LIKE '%'+@CompanyName+'%' OR E.website LIKE '%'+@CompanyName+'%' OR E.AlternateCompany LIKE '%'+@CompanyName+'%'
    OR CAST(E.EntityID as varchar(50)) LIKE '%'+@CompanyName+'%' OR E.AlternateCompany LIKE '%'+@CompanyName+'%' OR E.DefaultPriceCategory LIKE '%'+@CompanyName+'%'
	 OR E.VATnum LIKE '%'+@CompanyName+'%' OR E.TaxType LIKE '%'+@CompanyName+'%' OR E.VATexemptNum LIKE '%'+@CompanyName+'%'
	  OR E.compregnum LIKE '%'+@CompanyName+'%' OR E.CreditLimit LIKE '%'+@CompanyName+'%' OR E.AccountTo LIKE '%'+@CompanyName+'%'
	   OR E.PaymentTerms LIKE '%'+@CompanyName+'%' OR E.AccountStatus LIKE '%'+@CompanyName+'%')  
and (ISNULL(@MachineID,'') = '' OR MACHDET.MachineConfigID = @MachineID)  
and (@ShowArchived = 0 OR (@ShowArchived = 1 AND ISNULL(T.IsArchived,0) = 1))
and (@EntityID is Null OR E.EntityID = @EntityID) 
and (@ProjectID is Null OR T.projectID = @ProjectID OR p.ProjectID = @ProjectID) 
and (@ResolutionTypeList is null or @ResolutionTypeList = '' OR CharIndex(',' + convert(varchar,T.ResolutionType) +',' ,  ',' + @ResolutionTypeList + ',') > 0)
AND (@FilterTicketsDivision = 'FALSE' OR UD.UserDivisionID IS NOT NULL)
and (ISNULL(@Text,'') = '' OR t.tSubj LIKE '%'+@Text+'%' OR Convert(varchar(20),t.ticketID) LIKE '%'+@Text+'%' OR E.Company LIKE '%'+@Text+'%' OR EC.FirstName LIKE '%'+@Text+'%' OR EC.Surname LIKE '%'+@Text+'%' OR t.tResults LIKE '%'+@Text+'%'
 OR t.Reference LIKE '%'+@Text+'%' OR TT.Value LIKE '%'+@Text+'%' OR TS.Value LIKE '%'+@Text+'%' OR T.ProbType LIKE '%'+@Text+'%' OR PST.Value LIKE '%'+@Text+'%'
  OR t.tMessage LIKE '%'+@Text+'%' OR SEV.Value LIKE '%'+@Text+'%' OR S.Firstname LIKE '%'+@Text+'%' OR S.Surname LIKE '%'+@Text+'%' 
  OR t.AdditionalText1 LIKE '%'+@Text+'%' OR t.AdditionalText2 LIKE '%'+@Text+'%') 
and (ISNULL(@ResolutionMethodList,'') = '' OR CharIndex(',' + convert(varchar,T.ResolutionMethodID ) +',' ,  ',' + @ResolutionMethodList + ',') > 0)
AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))
and (ISNULL(@PremisesValueIDs,'') = '' 
OR ((ISNULL(@PremisesType,'') = 'Premises' AND CharIndex(',' + convert(varchar,ATL.AddPremisesID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'MDU' AND CharIndex(',' + convert(varchar,ATL.AddMultiDwellingUnitID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Pole' AND CharIndex(',' + convert(varchar,ATL.AddPoleID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Block' AND CharIndex(',' + convert(varchar,ATL.AddBlockID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'City' AND CharIndex(',' + convert(varchar,ATL.AddCityID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Fibrehood' AND CharIndex(',' + convert(varchar,ATL.AddFibreHoodID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Aggregation' AND CharIndex(',' + convert(varchar,ATL.AddAggregationID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Province' AND CharIndex(',' + convert(varchar,ATL.AddProvinceID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)
OR (ISNULL(@PremisesType,'') = 'Country' AND CharIndex(',' + convert(varchar,ATL.AddCountryID ) +',' ,  ',' + @PremisesValueIDs + ',') > 0)))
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
	MODIS.FirstName + ' ' + MODIS.Surname AS [ModifiedUser],
	MODIS.StaffPicture as ModifiedByPicture,
	DATEDIFF(d,T.DateCaptured,ISNULL(T.DateCompleted,GETDATE())) as TicketDuration,
	(DATEDIFF(dd, T.DateCaptured, ISNULL(T.DateCompleted,GETDATE())) - (datediff(wk, T.DateCaptured, ISNULL(T.DateCompleted,GETDATE())) * 2) -
       (case when datepart(dw, T.DateCaptured) = 1 then 1 else 0 end) +
      case when datepart(dw, ISNULL(T.DateCompleted,GETDATE())) = 1 then 1 else 0 end)
	as TicketWorkDaysDuration,
	CASE WHEN T.BillingStatus = 0 THEN 'Billable' WHEN T.BillingStatus = 1 THEN 'Non-Billable' ELSE billstat.Value end as BillingStatusName,
	TIM.HoursDone as TotalHours,
	T.LastModifiedDate as LastModifiedDate,
	T.DateCaptured as DateC,
	(CREAS.FirstName + ' ' + CREAS.Surname) as LoggedBy,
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
	E.AccountNo as CompanyAccountNo,  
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
	T.ProbType as ProblemTypeName,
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
	ISNULL(CREAS.FirstName,'') + ' ' + ISNULL(CREAS.Surname,'') + ISNULL('~'+CREAS.StaffPicture,'') as CreatedBy,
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
	dep.Value as Department,
	RPT.Value as ReportedProblemTypeName,
	RPST.Value as ReportedProblemSubTypeName,
	LinkedTickets = JSON_VALUE(    
       REPLACE(    
        (Select _ = CONVERT(varchar,LT.LinkedTicketID) From LinkedTicketMapping LT Where LT.TicketID = T.ticketID FOR JSON PATH)    
        ,'"},{"_":"',','),'$[0]._'),
		(select top 1 s.Firstname + ' ' + s.Surname from LinkedTicketMapping ltm join Tickets lt on ltm.LinkedTicketID=lt.ticketID join Users u on lt.userID=u.UserID join Staff s on u.StaffID=s.StaffID where ltm.TicketID = T.ticketID order by LinkTicketMappingID desc),
	T.AdditionalText1,
	T.AdditionalText2,
	ISNULL(LRT.Value,'') as ResolutionTypeText,
	 ISNULL(T.tResults,'') as Description,
	 ISNULL(LMT.Value,'') as ResolutionMethodText,
	 T.TicketDescription as TicketDescription,
	 TST.Value as TicketSubType,
	ISNULL(TST.Colour,'#000000') as TicketSubTypeColor,
	TSST.Value as TicketSubSubType,
	ISNULL(TSST.Colour,'#000000') as TicketSubSubTypeColor
From Tickets T WITH(NOLOCK)
Left Join (Select MAX(EntityContactID) as EntityContactID, TicketID From TicketContacts Group By TicketID) TC
	ON T.TicketID = TC.TicketID
Left Join (SELECT EntityContactID,FirstName,Surname,Email,Phone1,Cell,Additional2 FROM EntityContact) EC
	ON TC.EntitycontactID = EC.EntityContactID
Left Join (SELECT UserID,StaffID FROM Users) U
	ON T.UserID = U.UserID
Left Join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) S
	ON U.StaffID = S.StaffID
Left Join Lookup DIV
	ON T.DivID = DIV.LookupID
	AND DIV.Class = 'divisions'
left join Lookup ticksour
	on T.TicketSourceID = ticksour.LookupID 
	AND ticksour.Class = 'TicketSource'
left join Lookup LRT
	on T.ResolutionType = LRT.LookupID 
	AND LRT.Class = 'ResolutionType'
left join Lookup dep
	on T.DepartmentID = dep.LookupID 
	AND dep.Class = 'jobdepartment'
		left join Lookup RPT
	on T.ReportedProblemType = RPT.LookupID 
	AND RPT.Class = 'ReportedProblemType'
left join LinkLookup RPST
	on T.ReportedProblemSubType = RPST.LinkLookupID 
Left Join (SELECT UserID,StaffID FROM Users) MODI
	ON T.LastModifiedBy = MODI.UserID
Left Join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) MODIS
	ON MODI.StaffID = MODIS.StaffID
Left Join Lookup billstat  
	on T.BillingStatus = billstat.LookupID 
	AND billStat.Class = 'Billing Status'
Left Join (Select ISNULL(SUM(T.HoursDone),0) as [HoursDone], DA.GeneralDescription From DevAppointment DA Left Join Timesheet T ON DA.DevApptID = T.DevApptID Where DA.GeneralDescription IS NOT NULL AND T.TimesheetDate >= @DateCaptured_StartDate Group By DA.GeneralDescription) TIM
	ON TIM.GeneralDescription = CONVERT(varchar,T.TicketID)
left join (SELECT UserID,StaffID FROM Users) CREA  
	on T.LogByID = CREA.UserID  
left join (SELECT StaffID,FirstName,Surname,StaffPicture FROM Staff) CREAS  
	on CREA.StaffID = CREAS.StaffID
Left Join V_OnlineCompaniesListView E
	ON T.EntityID = E.EntityID
Left Join Lookup TT
	ON T.TicketType = TT.LookupID
	AND TT.Class = 'TicketType'
Left Join Lookup TS
	ON T.tStatus = TS.LookupID
	AND TS.Class = 'TicketStatus'
Left Join LinkLookup TSS
	ON T.SubStatusID = TSS.LinkLookupID
	AND TSS.Class = 'TicketSubStatus'
Left Join LinkLookup TSSS
	ON T.SubSubStatusID = TSSS.LinkLookupID
	AND TSSS.Class = 'TicketSubSubStatus'
Left Join LinkLookup TST
	ON T.TicketSubTypeID = TST.LinkLookupID
	AND TST.Class = 'TicketSubType'
Left Join LinkLookup TSST
	ON T.TicketSubSubTypeID = TSST.LinkLookupID
	AND TSST.Class = 'TicketSubSubType'
Left Join LinkLookup PST
	ON T.ProbSubType = PST.LinkLookupID
	AND PST.Class = 'ProblemSubType'
Left Join Lookup ET  
	on ISNULL(T.EntityTypeID,E.EntityTypeID) = ET.LookupID 
	AND ET.class = 'Type'
Left Join LinkLookup EST  
	on ISNULL(T.EntitySubtypeID,E.entitysubtypeid) = EST.LinkLookupID 
	AND EST.class = 'EntitySubType'
Left Join (SELECT TicketID,MachineID FROM TicketMachine where TicketID is not null) TICMACH  
	on T.ticketID = TICMACH.TicketID
Left Join (Select (ISNULL(MachineNumber,'') + ISNULL((' - ' + MachineDescription),'')) as MacDetails, * From MachineDetails) MACHDET  
	on TICMACH.MachineID = MACHDET.MachineConfigID
Left Join (SELECT StockID,StockDescription FROM AccStock) AST 
	on MACHDET.StockID = AST.StockID 
Left Join Lookup SEV  
	on T.SeverityID = SEV.LookupID
	AND SEV.Class = 'TicketSeverity'
Left Join (Select EntityID,MAX(ISNULL(Address1,'')) + MAX(ISNULL(Address2,'')) + MAX(ISNULL(Address3,'')) as [Address] From EntityAddress Group By EntityID) ENTADD
	ON E.EntityID = ENTADD.EntityID
left join Lookup PR  
	on T.PriorityID = PR.LookupID
	AND PR.Class = 'TicketPriority'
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
Left Join (SELECT ProjectID,TicketID,ProjectName FROM Projects) P
	ON T.ticketID = P.TicketID
LEFT JOIN @tblTicketTypes WTT
	ON WTT.TicketTypeID = TT.LookupID
LEFT JOIN @tblTicketStatus WTS
	ON WTS.TicketStatusID = T.tStatus
LEFT JOIN @TicketIDs WT
	ON WT.TicketID = T.TicketID
LEFT JOIN @LinkedTicketAssigneeTicketIDs LTA
	ON LTA.TicketID = T.TicketID
LEFT JOIN UserDivisions UD
	ON UD.USerID = @UserID 
	AND UD.DivisionID = T.DivID
left join Lookup LMT
	on T.ResolutionMethodID = LMT.LookupID 
	AND LMT.Class = 'ResolutionMethod'
left join @tblEntityIDs UCM 
	on T.EntityID=UCM.EntityID
Where 
(ISNULL(@search,'') = '' OR (CHARINDEX(@Search,E.Company + ' ' + CAST(T.TicketID AS VARCHAR) + ' ' + T.userID) > 0) )  
AND EXTIC.TicketID IS NULL  
AND ISNULL(T.IsMiTask,0) = 0  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketTypes) = 0 OR WTT.TicketTypeID IS NOT NULL)  
AND (@IsAdmin = 1 OR (select COUNT(*) from @tblTicketStatus) = 0 OR WTS.TicketStatusID IS NOT NULL) 
AND ((@ShowCompleted = 1 AND ((T.isComplete = 1 OR ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%'))  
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
and (ISNULL(@ReportedProblemType,'') = '' OR CharIndex(',' + convert(varchar,T.ReportedProblemType) +',' ,  ',' + @ReportedProblemType + ',') > 0) 
and (ISNULL(@ReportedProblemSubType,'') = '' OR CharIndex(',' + convert(varchar,T.ReportedProblemSubType) +',' ,  ',' + @ReportedProblemSubType + ',') > 0) 
and (ISNULL(@TicketTypeList,'') = '' OR CharIndex(',' + convert(varchar,TT.LookupID) +',' ,  ',' + @TicketTypeList + ',') > 0)   
and ((select COUNT(*) from @UserTicketTypeIDs) = 0 OR T.TicketType IN (select TicketTypeID from @UserTicketTypeIDs)) 
and (ISNULL(@PriorityList,'') = '' OR CharIndex(',' + convert(varchar,T.PriorityID) +',' ,  ',' + @PriorityList + ',') > 0)  
and (ISNULL(@DivisionList,'') = '' OR CharIndex(',' + convert(varchar,T.DivID ) +',' ,  ',' + @DivisionList + ',') > 0)  
and (ISNULL(@TicketDepartment,'') = '' OR CharIndex(',' + convert(varchar,T.DepartmentID ) +',' ,  ',' + @TicketDepartment + ',') > 0)  
and (ISNULL(@EmployeeList,'') = '' OR CharIndex(',' + convert(varchar,S.StaffID ) +',' ,  ',' + @EmployeeList + ',') > 0 OR LTA.TicketID IS NOT NULL)  
and (ISNULL(@ModifiedByList,'') = '' OR CharIndex(',' + convert(varchar,T.LastModifiedBy ) +',' ,  ',' + @ModifiedByList + ',') > 0)  
and (ISNULL(@NotifyUsers,'') = '' OR WT.TicketID IS NOT NULL)  
and (ISNULL(@TicketConfig,'') = '' OR WT.TicketID IS NOT NULL) 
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
and (ISNULL(@TicketSubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSubTypeID) +',' ,  ',' + @TicketSubTypeList + ',') > 0)  
and (ISNULL(@TicketSubSubTypeList,'') = '' OR CharIndex(',' + convert(varchar,T.TicketSubSubTypeID) +',' ,  ',' + @TicketSubSubTypeList + ',') > 0) 
and (ISNULL(@CompanyName,'') = '' OR (E.Company+' - ' +E.AccountNo) LIKE '%'+@CompanyName+'%' OR E.AccountNo LIKE '%'+@CompanyName+'%' OR E.SalesCons LIKE '%'+@CompanyName+'%' OR E.Switchboard LIKE '%'+@CompanyName+'%'
 OR E.comptel LIKE '%'+@CompanyName+'%' OR E.LegalName LIKE '%'+@CompanyName+'%' OR E.Email LIKE '%'+@CompanyName+'%' OR E.Comments LIKE '%'+@CompanyName+'%'
  OR E.DefaultContact LIKE '%'+@CompanyName+'%' OR E.Fax LIKE '%'+@CompanyName+'%' OR E.GPSDirection LIKE '%'+@CompanyName+'%'
   OR E.ReportCategory LIKE '%'+@CompanyName+'%' OR E.website LIKE '%'+@CompanyName+'%' OR E.AlternateCompany LIKE '%'+@CompanyName+'%'
    OR CAST(E.EntityID as varchar(50)) LIKE '%'+@CompanyName+'%' OR E.AlternateCompany LIKE '%'+@CompanyName+'%' OR E.DefaultPriceCategory LIKE '%'+@CompanyName+'%'
	 OR E.VATnum LIKE '%'+@CompanyName+'%' OR E.TaxType LIKE '%'+@CompanyName+'%' OR E.VATexemptNum LIKE '%'+@CompanyName+'%'
	  OR E.compregnum LIKE '%'+@CompanyName+'%' OR E.CreditLimit LIKE '%'+@CompanyName+'%' OR E.AccountTo LIKE '%'+@CompanyName+'%'
	   OR E.PaymentTerms LIKE '%'+@CompanyName+'%' OR E.AccountStatus LIKE '%'+@CompanyName+'%')  
and (ISNULL(@MachineID,'') = '' OR MACHDET.MachineConfigID = @MachineID)  
and (@ShowArchived = 0 OR (@ShowArchived = 1 AND ISNULL(T.IsArchived,0) = 1))
and (@EntityID is Null OR E.EntityID = @EntityID) 
and (@ProjectID is Null OR T.projectID = @ProjectID OR p.ProjectID = @ProjectID) 
and (@ResolutionTypeList is null or @ResolutionTypeList = '' OR CharIndex(',' + convert(varchar,T.ResolutionType) +',' ,  ',' + @ResolutionTypeList + ',') > 0)
AND (@FilterTicketsDivision = 'FALSE' OR UD.UserDivisionID IS NOT NULL)
and (ISNULL(@Text,'') = '' OR t.tSubj LIKE '%'+@Text+'%' OR Convert(varchar(20),t.ticketID) LIKE '%'+@Text+'%' OR E.Company LIKE '%'+@Text+'%' OR EC.FirstName LIKE '%'+@Text+'%' OR EC.Surname LIKE '%'+@Text+'%' OR t.tResults LIKE '%'+@Text+'%'
 OR t.Reference LIKE '%'+@Text+'%' OR TT.Value LIKE '%'+@Text+'%' OR TS.Value LIKE '%'+@Text+'%' OR T.ProbType LIKE '%'+@Text+'%' OR PST.Value LIKE '%'+@Text+'%'
  OR t.tMessage LIKE '%'+@Text+'%' OR SEV.Value LIKE '%'+@Text+'%' OR S.Firstname LIKE '%'+@Text+'%' OR S.Surname LIKE '%'+@Text+'%' OR PR.Value LIKE '%'+@Text+'%'
  OR t.AdditionalText1 LIKE '%'+@Text+'%' OR t.AdditionalText2 LIKE '%'+@Text+'%')
 and (ISNULL(@ResolutionMethodList,'') = '' OR CharIndex(',' + convert(varchar,T.ResolutionMethodID ) +',' ,  ',' + @ResolutionMethodList + ',') > 0)  
 AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))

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
WHEN 34 THEN 'LinkedTickets'  
WHEN 35 THEN 'assignUser'  
WHEN 36 THEN 'Priority' 
WHEN 37 THEN 'TicketID' 
WHEN 38 THEN 'TicketID' 
WHEN 39 THEN 'TicketID' 
WHEN 40 THEN 'TicketID' 
WHEN 41 THEN 'TicketID' 
WHEN 42 THEN 'IsToDoAdded' 
WHEN 43 THEN 'SubStatus' 
WHEN 44 THEN 'SubSubStatus' 
WHEN 45 THEN 'Department' 
WHEN 46 THEN 'IsArchived'
WHEN 47 THEN 'ReportedProblemTypeName'
WHEN 48 THEN 'RrportedProblemSubTypeName'
WHEN 49 THEN 'TicketWorkDaysDuration'
WHEN 50 THEN 'LinkedTicketAssignee'
WHEN 51 THEN 'AdditionalText1'
WHEN 52 THEN 'AdditionalText2'
WHEN 53 THEN 'ResolutionTypeText'
WHEN 54 THEN 'DateCompleted'
WHEN 55 THEN 'Description'
WHEN 56 THEN 'ResolutionMethodText'
WHEN 57 THEN 'TicketDescription'
WHEN 58 THEN 'TicketSubType'
WHEN 59 THEN 'TicketSubSubType'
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
where UserID=@UserID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0)<>1 and ((@EnableTicketTypeConfig = 'TRUE' AND @PageType='TicketStatus' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @TicketTypeList + ',') > 0) OR ((@EnableTicketTypeConfig = 'FALSE' OR @PageType!='TicketStatus') AND LinkTo IS NULL))   

Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
	insert into @StatusViewColumn  
	select StatusID,StatusColor,Position from StatusViewColumn  
	where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0)<>1  and ((@EnableTicketTypeConfig = 'TRUE' AND @PageType='TicketStatus' AND CharIndex(',' + convert(varchar,LinkTo) +',' ,  ',' + @TicketTypeList + ',') > 0) OR ((@EnableTicketTypeConfig = 'FALSE' OR @PageType!='TicketStatus') AND LinkTo IS NULL))  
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