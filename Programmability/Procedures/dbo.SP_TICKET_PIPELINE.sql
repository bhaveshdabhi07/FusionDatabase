SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_TICKET_PIPELINE]
(
	@RoleID AS INT,  
	@UserID AS INT,
	@IsAdmin as bit,  
	@IsClientUser as BIT,  
	@IsTicketManager as BIT,
	@ShowCompleted as BIT = 0,  
	@ShowCancelled as BIT = 0,
	@DefaultCustomer as INT,
	@TicketStatusList nvarchar(max),
	@TicketTypeList nvarchar(max),
	@PriorityList nvarchar(max),
	@DivisionList nvarchar(max),
	@EmployeeList nvarchar(max),
	@ModifiedByList nvarchar(max),
	@NotifyUsers nvarchar(max),
	@TypeList nvarchar(max), 
	@TicketSource nvarchar(max),
	@SubTypeList nvarchar(max),  
	@ProblemTypeListItems nvarchar(max),    
	@Make nvarchar(max), 
	@SerialNo nvarchar(max),
	@Subject nvarchar(max), 
	@CompanyName nvarchar(max),
	@ResolutionTypeList nvarchar(max),
	@DateCaptured_StartDate DateTime,  
	@DateCaptured_EndDate DateTime,  
	@DateCompleted_StartDate DateTime,  
	@DateCompleted_EndDate DateTime,
	@DueDate_StartDate DateTime,  
	@DueDate_EndDate DateTime,
	@ProblemSubTypeList nvarchar(max),
	@TicketNo nvarchar(max),
	@SalesRegionList varchar(8000)
)
AS
------------------------------------------------
--created by    : 
--created date  :
--modified by   : Bhavesh Dabhi
--date modified : 2025/01/24
--comment		: Added Condition For ToDo List
------------------------------------------------
BEGIN
Declare @UserModuleID int= (select top 1 UserModuleId from UserModule where ModuleName='TicketReport') --.Where(d => d.ModuleName == "TicketReport").Select(d => d.UserModuleId).FirstOrDefault();
Declare @StatusViewColumn Table  
(  
ID int,
Name nvarchar(max),
Color nvarchar(max),  
UseCustomColor bit,
ExpiryType int,
TimeToExpiry int,
Position int
)  
Declare @EnableTicketTypeConfig varchar(10)='FALSE'  
set @EnableTicketTypeConfig=(select top 1 isnull(SettingValue,'FALSE') from SystemSetting where SettingName='ENABLE_TICKET_TYPE_CONFIGURATION')

insert into @StatusViewColumn  
select svc.StatusID,ts.Value,svc.StatusColor,svc.UseCustomColor,ts.ExpiryType,ts.TimeToExpiry,svc.Position from StatusViewColumn svc
join Lookup ts on svc.StatusID=ts.LookupID
where UserID=@UserID and ClassType='TicketStatus' and isListStatus is null AND ISNULL(isHidden,0)<>1
and ((@EnableTicketTypeConfig='false' and svc.LinkTo is null) or (svc.LinkTo=@TicketTypeList))
order by svc.Position 

Declare @UserCount int=0  
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
	insert into @StatusViewColumn  
	select svc.StatusID,ts.Value,svc.StatusColor,svc.UseCustomColor,ts.ExpiryType,ts.TimeToExpiry,svc.Position from StatusViewColumn svc
	join Lookup ts on svc.StatusID=ts.LookupID
	where RoleID=@RoleID and ClassType='TicketStatus' and isListStatus is null AND ISNULL(isHidden,0)<>1 
	and ((@EnableTicketTypeConfig='FALSE' and svc.LinkTo is null) or (svc.LinkTo=@TicketTypeList))
	order by svc.Position
END 

set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)  
if @UserCount = 0  
BEGIN  
    insert into @StatusViewColumn  
	select ts.LookupID StatusID,ts.Value,null,'false',ts.ExpiryType,ts.TimeToExpiry,0 from Lookup ts
	where ts.Class='TicketStatus'
	order by ts.Value
END
--Inserting Timesheet Data
Select ISNULL(SUM(T.HoursDone),0) as [Hours], DA.GeneralDescription into #TimesheetHours From DevAppointment DA 
Left Join Timesheet T ON DA.DevApptID = T.DevApptID 
Where DA.GeneralDescription IS NOT NULL 
Group By DA.GeneralDescription

--Inserting TicketTypeIDs if user is not Admin
select distinct LookupID TicketTypeID into #TempTicketTypeIDs from ClientUserConfig where @IsAdmin=0 AND UserID=@UserID AND Type='TicketType'
Declare @TempTicketTypeCount int= (select Count(TicketTypeID) from #TempTicketTypeIDs)

--Inserting TicketStatusIDs if user is not Admin
select distinct LookupID TicketStatusID into #TempTicketStatusIDs from ClientUserConfig where @IsAdmin=0 AND UserID=@UserID AND Type='TicketStatus'
Declare @TempTicketStatusCount int= (select Count(TicketStatusID) from #TempTicketStatusIDs)

--Inserting EntityIDs if user is not Admin
select distinct EntityID into #TempTicketEntityIDs from UserDivisions ud
join EntityDivision ed on ud.DivisionID=ed.DivisionID 
where @IsAdmin=0 AND ud.UserID=@UserID 

--Breaking Multiselect Filter
SELECT iif(value='',null,value) TicketStatusID into #TicketStatusIDs FROM STRING_SPLIT(@TicketStatusList,',')
SELECT iif(value='',null,value) TicketTypeID into #TicketTypeIDs FROM STRING_SPLIT(@TicketTypeList,',')
SELECT iif(value='',null,value) PriorityID into #PriorityIDs FROM STRING_SPLIT(@PriorityList,',')
SELECT iif(value='',null,value) DivisionID into #DivisionIDs FROM STRING_SPLIT(@DivisionList,',')
SELECT iif(value='',null,value) EmployeeID into #EmployeeIDs FROM STRING_SPLIT(@EmployeeList,',')
SELECT iif(value='',null,value) ModifiedByID into #ModifiedByIDs FROM STRING_SPLIT(@ModifiedByList,',')
SELECT iif(value='',null,value) NotifyUserID into #NotifyUserIDs FROM STRING_SPLIT(@NotifyUsers,',')
SELECT iif(value='',null,value) EntityTypeID into #EntityTypeIDs FROM STRING_SPLIT(@TypeList,',')
SELECT iif(value='',null,value) TicketSourceID into #TicketSourceIDs FROM STRING_SPLIT(@TicketSource,',')
SELECT iif(value='',null,value) SalesRegionID into #SalesRegionIDs FROM STRING_SPLIT(@SalesRegionList,',')
SELECT iif(value='',null,value) EntitySubTypeID into #EntitySubTypeIDs FROM STRING_SPLIT(@SubTypeList,',')
SELECT iif(value='',null,value) ProblemTypeID into #ProblemTypeIDs FROM STRING_SPLIT(@ProblemTypeListItems,',')
SELECT iif(value='',null,value) ResolutionTypeID into #ResolutionTypeIDs FROM STRING_SPLIT(@ResolutionTypeList,',')
SELECT iif(value='',null,value) ProblemSubTypeID into #ProblemSubTypeIDs FROM STRING_SPLIT(@ProblemSubTypeList,',')

Select distinct TicketID into #NotifyTicketIDs from TicketReportAssignee ta join #NotifyUserIDs nu on ta.AssigneeID=nu.NotifyUserID 
where isnull(@NotifyUsers,'') != ''

Select distinct tm.TicketID into #MachineTicketIDs from TicketMachine tm join MachineDetails md on tm.MachineID=md.MachineConfigID 
where ((isnull(@Make,'') != '' and (md.MachineNumber like '%'+@Make+'%' or md.MachineDescription like '%'+@Make+'%')) 
or (isnull(@SerialNo,'') != '' and md.Serialno like '%'+@SerialNo+'%')) 

Declare @IsTechnician bit=isnull((select top 1 stf.isTechnician from Users usr join Staff stf on usr.StaffID=stf.StaffID where UserID=@UserID),'false')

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

select cast(tt.ticketID as bigint) ID
,et.Company,tt.EntityID,tcon.EntityContactID, ec.FirstName+' '+ec.Surname CompanyContact,
usr.StaffID UserID,stf.Firstname+' '+stf.Surname assignUser,stf.StaffPicture assignUserImage,FORMAT(tt.DateCaptured, 'yyyy-MM-dd HH:mm tt') Date,cast(isnull(tim.Hours,0) as decimal(16,2)) TotalHours,
ec.FirstName+' '+ec.Surname Requestor,tt.tMessage Description,tt.tStatus StatusID,ts.Value Status,ISNULL(svc.Color,'#000000') as StatusColor,
ISNULL(pt.Value,tt.ProbType) as Tracker,sev.Value as Severity,ISNULL(sev.Colour,'#000000') as SeverityColor,ec.Email,tp.Value as Type,ISNULL(tp.Colour,'#000000') as TicketTypeColor,
cast(iif(td.RecordID is null,'false','true') as bit) IsToDoAdded,Format(isnull(tim.Hours,0), '0.00') Value,tt.AdditionalText1,tt.AdditionalText2,
tsub.Value TicketSubType,ISNULL(tsub.Colour,'#000000') as TicketSubTypeColor,
TSST.Value TicketSubSubType,ISNULL(TSST.Colour,'#000000') as TicketSubSubTypeColor,
EST.Value CompanySubTypeName,ETYP.Value CompanyTypeName,dep.Value DepartmentName,
DIV.Value DivisionName,FORMAT(tt.ReminderDateTime, 'yyyy-MM-dd HH:mm tt') DueDate,
incl.ClaimDescription LinkedClaim,MACHDET.MacDetails as Machine,
PR.Value PriorityName,tt.tMessage ProblemDetails,tt.ProbType ProblemTypeName,
PST.Value ProblemSubTypeName,P.ProjectName,rpt.Value ReportedProblemTypeName,
rst.Value ReportProblemSubTypeName,tt.tSubj Subject,
TSS.Value TicketSubStatusName,ISNULL(TSS.Colour,'#000000') as TicketSubStatusColor,
TSSS.Value TicketSubSubStatusName,ISNULL(TSSS.Colour,'#000000') as TicketSubSubStatusColor,
salreg.Value SalesRegionName,
STUFF((
    select  ', '+isnull(stf.Firstname,'')+' '+isnull(stf.Surname,'') from TicketReportAssignee ta
left join Staff stf on ta.AssigneeID=stf.StaffID  
where TicketID=tt.ticketID
    for xml path('')),1,1,'') as  NotifyUsers,
STUFF((
    select  ', '+tc.Value from SubLinkLookup sl 
left join Lookup tc on tc.LookupID=sl.Value and sl.Class='TicketConfig' 
where sl.LinkedTo=tt.ticketID
    for xml path('')),1,1,'') TicketConfigs
into #TicketDetails
from Tickets tt
left join Entity et on tt.EntityID=et.EntityID
left join TicketContacts tcon on tt.ticketID = tcon.TicketID
left join EntityContact ec on tcon.EntityContactID=ec.EntityContactID
Left Join Users usr ON tt.UserID = usr.UserID
Left Join Staff stf ON usr.StaffID = stf.StaffID
Left Join #TimesheetHours tim ON tim.GeneralDescription = CONVERT(varchar,TT.TicketID)
left join Lookup ts on tt.tStatus = ts.LookupID
left join Lookup pt on (CASE ISNUMERIC(tt.ProbType) WHEN 1 THEN Convert(int,tt.ProbType) ELSE 0 END) = pt.LookupID
left join Lookup sev on tt.SeverityID = sev.LookupID AND sev.Class = 'TicketSeverity'
left join  Lookup tp on tt.TicketType = tp.LookupID
Left Join LinkLookup TSS ON tt.SubStatusID = TSS.LinkLookupID AND TSS.Class = 'TicketSubStatus'
Left Join LinkLookup TSSS ON tt.SubSubStatusID = TSSS.LinkLookupID AND TSSS.Class = 'TicketSubSubStatus'
Left Join LinkLookup tsub ON tt.TicketSubTypeID = tsub.LinkLookupID AND tsub.Class = 'TicketSubType'
Left Join LinkLookup TSST ON tt.TicketSubSubTypeID = TSST.LinkLookupID AND TSST.Class = 'TicketSubSubType'
Left Join LinkLookup PST ON tt.ProbSubType = PST.LinkLookupID AND PST.Class = 'ProblemSubType'
Left Join LinkLookup EST on ISNULL(tt.EntitySubtypeID,et.entitysubtypeid) = EST.LinkLookupID 
Left Join Lookup ETYP on ISNULL(tt.EntityTypeID,et.EntityTypeID) = ETYP.LookupID 
left join Lookup dep on tt.DepartmentID = dep.LookupID AND dep.Class = 'jobdepartment'
left join Lookup salreg on tt.SalesRegionID = salreg.LookupID AND salreg.Class = 'salesregions'
Left Join Lookup DIV ON tt.DivID = DIV.LookupID AND DIV.Class = 'divisions'
Left Join FleetInsuranceClaim incl on incl.FleetInsuranceClaimID = tt.FleetInsuranceClaimID
Left Join (SELECT TicketID,MachineID FROM TicketMachine where TicketID is not null) TICMACH on tt.ticketID = TICMACH.TicketID
Left Join (Select (ISNULL(MachineNumber,'') + ISNULL((' - ' + MachineDescription),'')) as MacDetails, * From MachineDetails) MACHDET on TICMACH.MachineID = MACHDET.MachineConfigID
left join Lookup PR on tt.PriorityID = PR.LookupID AND PR.Class = 'TicketPriority'
Left Join Projects P ON tt.projectID = P.ProjectID
Left Join Lookup rpt ON tt.ReportedProblemType = rpt.LookupID AND rpt.Class = 'ReportedProblemType'
Left Join LinkLookup rst ON tt.ReportedProblemSubType = rst.LinkLookupID AND rst.Class = 'ReportedProblemSubType'
left join (select RecordID,UserModuleID,UserID from ToDoList where Isnull(IsComplete,'false') != 'true' AND RemovedDate IS NULL) td on tt.ticketID=td.RecordID and td.UserID=@UserID and td.UserModuleID=@UserModuleID
left join @StatusViewColumn svc on tt.tStatus=svc.ID
left join #TempTicketTypeIDs ttid on tt.TicketType=ttid.TicketTypeID
left join #TempTicketStatusIDs tsid on tt.tStatus=tsid.TicketStatusID
left join #TempTicketEntityIDs Tet on tt.EntityID=Tet.EntityID
left join #TicketStatusIDs tst on tt.tStatus=tst.TicketStatusID
left join #TicketTypeIDs tyt on tt.TicketType=tyt.TicketTypeID
left join #PriorityIDs pid on tt.PriorityID=pid.PriorityID
left join #DivisionIDs did on tt.DivID=did.DivisionID
left join #EmployeeIDs eid on stf.StaffID=eid.EmployeeID
left join #ModifiedByIDs mid on tt.LastModifiedBy=mid.ModifiedByID
left join #NotifyTicketIDs nid on tt.ticketID=nid.TicketID
left join #EntityTypeIDs etd on tt.EntityTypeID=etd.EntityTypeID
left join #TicketSourceIDs tsd on tt.TicketSourceID=tsd.TicketSourceID
left join #SalesRegionIDs sr on tt.SalesRegionID=sr.SalesRegionID
left join #EntitySubTypeIDs esd on tt.EntitySubtypeID=esd.EntitySubTypeID
left join #ProblemTypeIDs ptd on tt.ProbType=ptd.ProblemTypeID
left join #MachineTicketIDs mtd on tt.ticketID=mtd.TicketID
left join #ResolutionTypeIDs rid on tt.ResolutionType=rid.ResolutionTypeID
left join #ProblemSubTypeIDs psd on tt.ProbSubType=psd.ProblemSubTypeID
left join @tblEntityIDs UCM on P.EntityID=UCM.EntityID
Left Join (select tm.ID,tm.TemplateRecordID from RecordTemplate tm JOIN UserModule um on tm.UserModuleID = um.UserModuleId AND um.ModuleName = 'TicketReport') temp on tt.ticketID = temp.TemplateRecordID
where tt.IsMiTask is null AND tt.tStatus is not null AND temp.ID IS NULL
AND (@IsAdmin=1 or ((@TempTicketTypeCount=0 OR ttid.TicketTypeID is not null) 
AND (@TempTicketStatusCount=0 OR tsid.TicketStatusID is not null)
AND (@IsTechnician!=1 OR tt.userID=@UserID)
AND ((@IsTicketManager=0 AND @IsClientUser=0) OR ((@IsTicketManager=1 AND @IsClientUser=0 AND Tet.EntityID is not null)
AND (@IsClientUser=0 OR tt.EntityID=@DefaultCustomer))) )) 
AND ((@ShowCompleted=0 AND @ShowCancelled=0) OR ((@ShowCompleted = 1 AND @ShowCancelled=1 AND ((tt.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%' OR ISNULL(ts.Value,'') LIKE '%cancel%')) 
OR (@ShowCompleted = 1 AND ((tt.isComplete = 1 AND ISNULL(ts.Value,'') LIKE '%complete%') OR ISNULL(ts.Value,'') LIKE '%close%'))
OR (@ShowCancelled = 1 AND ISNULL(ts.Value,'') LIKE '%cancel%')))
AND (isnull(@TicketStatusList,'') = '' OR tst.TicketStatusID is not null)
AND (isnull(@TicketTypeList,'') = '' OR tyt.TicketTypeID is not null)
AND (isnull(@PriorityList,'') = '' OR pid.PriorityID is not null)
AND (isnull(@DivisionList,'') = '' OR did.DivisionID is not null)
AND (isnull(@EmployeeList,'') = '' OR eid.EmployeeID is not null)
AND (isnull(@ModifiedByList,'') = '' OR mid.ModifiedByID is not null)
AND (isnull(@NotifyUsers,'') = '' OR nid.TicketID is not null)
AND (isnull(@TypeList,'') = '' OR etd.EntityTypeID is not null)
AND (isnull(@SalesRegionList,'') = '' OR sr.SalesRegionID is not null)
AND (isnull(@TicketSource,'') = '' OR tsd.TicketSourceID is not null)
AND (isnull(@SubTypeList,'') = '' OR esd.EntitySubTypeID is not null)
AND (isnull(@ProblemTypeListItems,'') = '' OR ptd.ProblemTypeID is not null)
AND ((isnull(@Make,'') = '' AND  isnull(@SerialNo,'') = '') OR mtd.TicketID is not null)
and (isnull(@Subject,'') = '' OR tt.tSubj like '%'+ @Subject + '%')
and (isnull(@CompanyName,'') = '' OR (et.Company+' - ' +et.accountnum) like '%'+ @CompanyName + '%')
AND (isnull(@ResolutionTypeList,'') = '' OR rid.ResolutionTypeID is not null)
and (ISNULL(@DateCaptured_StartDate,'') = '' OR CAST(tt.DateCaptured as Date) >= CAST(@DateCaptured_StartDate as Date))  
and (ISNULL(@DateCaptured_EndDate,'') = '' OR CAST(tt.DateCaptured as Date) <= CAST(@DateCaptured_EndDate as Date))  
and (ISNULL(@DateCompleted_StartDate,'') = '' OR (CAST(tt.DateCompleted as Date) >= CAST(@DateCompleted_StartDate as Date) AND ((tt.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))  
and (ISNULL(@DateCompleted_EndDate,'') = '' OR (CAST(tt.DateCompleted as Date) <= CAST(@DateCompleted_EndDate as Date) AND ((tt.isComplete = 1 AND ISNULL(TS.Value,'') LIKE '%complete%') OR ISNULL(TS.Value,'') LIKE '%close%')))
and (ISNULL(@DueDate_StartDate,'') = '' OR CAST(tt.DateCaptured as Date) >= CAST(@DueDate_StartDate as Date))  
and (ISNULL(@DueDate_EndDate,'') = '' OR CAST(tt.DateCaptured as Date) <= CAST(@DueDate_EndDate as Date))
AND (isnull(@ProblemSubTypeList,'') = '' OR psd.ProblemSubTypeID is not null)
and (isnull(@TicketNo,'') = '' OR tt.ticketID like '%'+ @TicketNo + '%')
AND (@IsAdmin=1 OR @IsClientUser!=1 OR (UCM.EntityID is not null))

select ts.LookupID,ts.Value Name,svc.StatusColor Color,svc.UseCustomColor into #StatusList from StatusViewColumn svc
join Lookup ts on svc.StatusID=ts.LookupID
where svc.UserID=@UserID 
and isListStatus is null and ts.Class='TicketStatus'

select * from #TicketDetails
select * from @StatusViewColumn

SELECT TicketID ID,[Date] MaxLogDate
FROM 
(
	SELECT ROW_NUMBER () OVER (PARTITION BY tl.TicketID ORDER BY tl.[Date]) Rn ,tl.TicketID,tl.[Date]
	FROM ticketStatus_log tl
	join #TicketDetails td on tl.TicketID=td.ID
) P 
 WHERE P.RN  = 1

END
GO