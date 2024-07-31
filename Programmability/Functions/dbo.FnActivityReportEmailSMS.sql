SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FnActivityReportEmailSMS]
(@UserID NVARCHAR(MAX), 
@IsAdmin INT, 
@DivID NVARCHAR(MAX),
@AddedByID NVARCHAR(MAX),
@AssignedToID NVARCHAR(MAX), 
@Description VARCHAR(100), 
@DateFrom DATETIME, 
@DateTo DATETIME, 
@DateType VARCHAR(100), 
@LeadDealName VARCHAR(100) , 
@JobDepartmentID NVARCHAR(MAX),
@StartDate Datetime ,
@EndDate Datetime,
@KeyList nvarchar(max),
@MessageType nvarchar(max))
RETURNS @ReturnTable TABLE (
	[key] varchar(max)COLLATE Latin1_General_CI_AS,
	[DivID] int null,
	[DateCreated] DateTime null,
	[Type] varchar(max)COLLATE Latin1_General_CI_AS null,
	[SubType] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Description] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Subject] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Assignee] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Next Date] DateTime null,
	[Status] varchar(max)COLLATE Latin1_General_CI_AS null,
	[StatusColor] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Created By] varchar(max)COLLATE Latin1_General_CI_AS null,
	[EntityID] int null,
	[EntityContactID] int null,
	[EntityContactIDStr] varchar(max)COLLATE Latin1_General_CI_AS null,
	[Perc] int null,
	[ID] int null,
	[StartDate] DateTime null,
	[EndDate] DateTime null,
	[AssignedTo] int null,
	[LeadName] varchar(max)COLLATE Latin1_General_CI_AS null,
	[DealName] varchar(max)COLLATE Latin1_General_CI_AS null,
	[CreatedBy] int null,
	[JobDepartment] int null,
	[IsCompleted] bit null,
	[Location] nvarchar(max)COLLATE Latin1_General_CI_AS,
	[EntityContactIDs] varchar(max)COLLATE Latin1_General_CI_AS null,
	[SubTypeID] int null,
	[LeadID] int null,
	[StaffID] int null,
	[ModuleDetails] nvarchar(50)
)
AS
BEGIN

--Inserting where DocID is 0
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		null, 
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		 WHERE (isnull(mg.FromDocID,0)=0 or mg.FromDocType='Details' or mg.FromDocType='Notifications') AND 
		 ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR 1=0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     ----AND (isnull(@AssignedToID,'')='' and 1=0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting B2B
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		q.EntityID, 
		q.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		q.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_QUOTE_LIST q on mg.FromDocID=q.DocID
		 WHERE mg.FromDocType='B2B' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,q.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting CRMCompanies
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		E.EntityID, 
		ec.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ed.DivisionID, 
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Entity E on mg.FromDocID=E.EntityID
		left join (Select EntityID,MAX(DivisionID) DivisionID from EntityDivision group by EntityID) ed on E.EntityID=ed.EntityID
		left join (Select EntityID,MAX(EntityContactID) EntityContactID from EntityContact group by EntityID) ec on E.EntityID=ed.EntityID
		 WHERE mg.FromDocType='CRMCompanies' AND ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
		 and (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ed.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     --AND (isnull(@AssignedToID,'')='' and 1=0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Invoice
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		iv.EntityID, 
		iv.AttentionOf, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		iv.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_INVOICE_LIST iv on mg.CreatedByUserID=iv.DocID
		 WHERE mg.FromDocType='Invoice' AND ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,iv.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     --AND (isnull(@AssignedToID,'')='' and 1=0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Job
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		P.EntityID, 
		ec.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		P.DivID, 
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_JOB_LIST P on mg.FromDocID=P.JobID
		left join (Select ProjectID,MAX(EntityContactID) EntityContactID from ProjContacts group by ProjectID) ec on P.JobID=ec.ProjectID
		 WHERE mg.FromDocType='Job' AND ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,P.DivID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     --AND (isnull(@AssignedToID,'')='' and 1=0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Lead
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		l.EntityID, 
		l.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		l.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_OnlineLeadDetails l on mg.FromDocID=l.LeadID
		 WHERE (mg.FromDocType='Lead' or mg.FromDocType='Leads') AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,l.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Onboard Document
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		od.DivID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join StaffDetails sd on mg.FromDocID=sd.StaffDetailsID
		join Onboarding od on sd.StaffDetailsID=od.StaffDetailID
		 WHERE (mg.FromDocType='OnboardDoc') AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,od.DivID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Performance Management
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ud.DefaultdivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Users ud on mg.FromDocID=ud.UserID
		 WHERE mg.FromDocType='PerformanceManagement' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ud.DefaultdivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Projects
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		P.EntityID, 
		ec.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		P.DivID, 
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Projects P on mg.FromDocID=P.ProjectID
		left join (Select ProjectID,MAX(EntityContactID) EntityContactID from ProjContacts group by ProjectID) ec on P.ProjectID=ec.ProjectID
		 WHERE mg.FromDocType='Projects' AND ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,P.DivID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     --AND (isnull(@AssignedToID,'')='' and 1=0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Quote
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		q.EntityID, 
		q.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		q.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_QUOTE_LIST q on mg.FromDocID=q.DocID
		 WHERE mg.FromDocType='Quote' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,q.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Review
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ud.DefaultdivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Staff st on mg.FromDocID=st.StaffID
		left join Users ud on st.StaffID=ud.StaffID
		 WHERE mg.FromDocType='Review' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ud.DefaultdivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Site
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		sd.EntityID, 
		sd.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ed.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join SiteDetails sd on mg.FromDocID=sd.SiteID
		left join (Select EntityID,MAX(DivisionID) DivisionID from EntityDivision group by EntityID) ed on sd.EntityID=ed.EntityID
		 WHERE mg.FromDocType='Site' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ed.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting StaffDoc
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ud.DefaultdivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Staff st on mg.FromDocID=st.StaffID
		left join Users ud on st.StaffID=ud.StaffID
		 WHERE mg.FromDocType='StaffDoc' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ud.DefaultdivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Ticket
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		t.EntityID, 
		t.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		t.DivID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_TICKET_LIST t on mg.FromDocID=t.ticketID
		 WHERE mg.FromDocType='Ticket' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,t.DivID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting Timesheet
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		t.EntityID, 
		t.EntityContactID, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ed.DivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join V_TIMESHEET_LIST t on mg.FromDocID=t.TimesheetID
		left join (Select EntityID,MAX(DivisionID) DivisionID from EntityDivision group by EntityID) ed on t.EntityID=ed.EntityID
		 WHERE mg.FromDocType='Timesheet' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ed.DivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

--Inserting User
Insert into @ReturnTable 
	(
		[key], 
		[CreatedBy], 
		[EntityID], 
		[EntityContactID], 
		[EntityContactIDStr], 
		[Type], 
		[SubType], 
		[AssignedTo], 
		[Description], 
		[Subject], 
		[DateCreated],
		[Next Date],
		[Status], 
		[StatusColor],
		[DivID], 
		[Created By],
		[Assignee],
		[Perc],
		[ID],
		[StartDate],
		[EndDate],
		[LeadName],
		[DealName],
		[JobDepartment],
		[IsCompleted],
		[Location],
		[EntityContactIDs],
		[SubTypeID],
		[LeadID],
		[StaffID],
		[ModuleDetails]
	)
select  mg.MessagingID,
		mg.CreatedByUserID, 
		null, 
		null, 
		null, 
		@MessageType, 
		mg.FromDocType, 
		null, 
		null, 
		mg.MessageSubject, 
		mg.DateCreated,
		null,
		null, 
		null,
		ud.DefaultdivisionID,
		isnull(ur.FirstName,'')+' '+isnull(ur.Surname,''),
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		null,
		'' from Messaging_Archive mg
		left join Users ur on mg.CreatedByUserID=ur.UserID
		join Users ud on mg.FromDocID=ud.UserID
		 WHERE mg.FromDocType='User' AND  ((@MessageType ='Email' and mg.SendEmail=1) or (@MessageType='SMS' and mg.SendSMS=1))
	     AND (isnull(@DivID,'') ='' OR CHARINDEX(','+CONVERT(varchar,ud.DefaultdivisionID)+',',','+@DivID+',')>0)
       AND (isnull(@AddedByID,'')='' OR CHARINDEX(','+CONVERT(varchar,mg.CreatedByUserID)+',',','+@AddedByID+',')>0)
     AND (ISNULL(@Description,'')='' OR 1=0)
     AND (ISNULL(@JobDepartmentID,'')='' OR 1=0)
       AND ((@DateFrom IS NULL AND @DateTo IS NULL) OR (CAST(mg.DateCreated as DATE) >= CAST(@DateFrom as DATE) AND CAST(mg.DateCreated as DATE) <= CAST(@DateTo as DATE)))
     AND ((@StartDate IS NULL AND @EndDate IS NULL) OR 1=0)
	    AND (ISNULL(@KeyList,'')='' OR 1=0) AND (ISNULL(@LeadDealName,'')='' OR 1=0)

RETURN
END;
GO