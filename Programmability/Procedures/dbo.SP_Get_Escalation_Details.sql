SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Get_Escalation_Details] 
AS

--Created by		:      Bhavesh Dabhi
--Created date      :      2021/06/24 13:10
--Modified by		:      
--Last modified     :      
--Comment			:	   



DECLARE @Escalation as TABLE
(
ProcessFlowID int,
[MessageSubject] varchar(max),
[MessageContent] varchar(max),
[MessageBody] nvarchar(max),
[SMSBody] nvarchar(max),
[CreatorEmail] varchar(500),
[CreatorCell] varchar(200),
[ClientEmail] varchar(500),
[ClientCell] varchar(200),
[SupplierEmail] varchar(500),
[SupplierCell] varchar(200),
[AssigneeEmail] varchar(500),
[AssigneeCell] varchar(200),
[ManagerEmail] varchar(500),
[ManagerCell] varchar(200),
[ClientManagerEmail] varchar(500),
[ClientManagerCell] varchar(200),
[BCCTo] VARCHAR(max),
ModuleID int,
[TriggerArea] nvarchar(max),
[TriggerField] nvarchar(max),
[TriggerValue] nvarchar(max),
[TriggerValueID] int,
[EscalateType] int,
[EscalateTime] int,
[EscalateToID] int,
EscalationCountry int,
ExcludePublicHoliday bit,
ExcludeSaturday bit,
ExcludeSunday bit
)
INSERT INTO @Escalation (ProcessFlowID, [MessageSubject],[MessageContent], MessageBody,SMSBody ,BCCTo,ModuleID,TriggerArea,
TriggerField,TriggerValue,TriggerValueID,EscalateType,EscalateTime,EscalateToID,EscalationCountry,ExcludePublicHoliday,ExcludeSaturday,ExcludeSunday)
SELECT PF.ProcessFlowID, 
DT.Subject, 
'',
DT.Data, 
ST.Data,  
DT.Bcc,ISNULL(DT.ModuleID,ST.ModuleID) as ModuleID,
PF.TriggerArea,
PF.TriggerField,
PF.TriggerValue,
PF.TempID,
PF.EscalateOnlyTypeID,
PF.EscalateAfterHoursElapsed,
PF.EscalateToID,
PF.EscalationCountry,
PF.ExcludePublicHolidays,
PF.ExcludeSaturdays,
PF.ExcludeSundays
FROM ProcessFlow PF
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 6) DT
	ON PF.EscalateEmailTemplateID = DT.ID
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 5) ST
	ON PF.EscalateSMSTemplateID = ST.ID
WHERE PF.ProcessFlowID is not null AND ISNULL(PF.InActive,1) = 0 AND ISNULL(SendEscalation,0) = 1
AND ISNULL(PF.TriggerValue,'') != '' AND PF.TriggerField IN ('Status','Problem Type')

DECLARE @TriggerAreas as nvarchar(max)
set @TriggerAreas = JSON_VALUE(
							REPLACE(
								(Select _ = TriggerArea From @Escalation FOR JSON PATH)
								,'"},{"_":"',','),'$[0]._')

DECLARE @Trigger as TABLE
(
[ID] bigint identity(1,1),
[ProcessFlowID] int,
[TriggerArea] varchar(500),
[TriggerID] bigint,
[TriggerField] varchar(500),
[TriggerValue] varchar(4000),
[TriggerUserID] int,
[DivisionID] int,
[ClientID] bigint,
[ClientEntityContactID] bigint,
[SupplierID] bigint,
[SupplierEntityContactID] bigint,
[AssigneeUserID] bigint,
[CreatorUserID] bigint,
[ManagerUserID] bigint,
[ClientManagerUserID] bigint,
[FormName]  varchar(1000),
[DocNo] bigint,
[DocType] varchar(4000),
[DocStatus] varchar(1000),
[DocNotes] varchar (4000),
[LastActivityDate] datetime,
[StatusID] int,
[EscalateType] int,
[EscalateTime] int,
[EscalationCountry] int,
ExcludePublicHoliday bit,
ExcludeSaturday bit,
ExcludeSunday bit
)

/*************************************************************************************************************************************************************************
--Populate a Temp table based on triggering form's module:
*************************************************************************************************************************************************************************/

--TICKET
IF (CharIndex(',' + 'Ticket' +',' ,  ',' + @TriggerAreas + ',') > 0) 
BEGIN
	INSERT INTO @Trigger ([ProcessFlowID],[TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],
	[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
	[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],LastActivityDate,StatusID,EscalateType,EscalateTime,EscalationCountry,ExcludePublicHoliday,
	ExcludeSaturday,ExcludeSunday)
	SELECT DISTINCT PF.ProcessFlowID, 'Ticket', T.ticketID, PF.TriggerField, PF.TriggerValue, null,
	T.DivID  ,T.EntityID, TEC.EntityContactID, T.SupplierID, TSEC.TicketSupplierContactID,
	T.UserID,T.LogByID, T.TicketManagerID  as [ManagerUserID], U.UserID as [ClientManagerUserID], 
	'frmLogTicketnew' as [FormName], T.ticketID, (CASE WHEN PF.TriggerField = 'Status' THEN LS.Value ELSE (CASE ISNUMERIC(T.ProbType) WHEN 1 THEN pt.Value ELSE T.ProbType END) END) as [Status], LT.Value as [Type], T.Reference,
	(CASE WHEN T.LastModifiedDate > T.DateCaptured THEN T.LastModifiedDate ELSE T.DateCaptured END) as LastActivityDate,
	(CASE WHEN PF.TriggerField = 'Status' THEN LS.LookupID ELSE pt.LookupID END),PF.EscalateType,PF.EscalateTime,PF.EscalationCountry,PF.ExcludePublicHoliday,
	PF.ExcludeSaturday,PF.ExcludeSunday
	FROM Tickets T
	CROSS JOIN (select * from @Escalation where lower(TriggerArea) = 'ticket') PF
	LEFT JOIN Lookup LS 
		ON T.tStatus = LS.LookupID 
	LEFT JOIN (SELECT * FROM TicketContacts) TEC
		ON T.ticketID = TEC.TicketID 
	LEFT JOIN (SELECT * FROM TicketSupplierContacts) TSEC
		ON T.ticketID = TSEC.TicketID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON T.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LT 
		ON T.TicketType = LT.LookupID 
	left join Lookup pt
		on (CASE ISNUMERIC(T.ProbType) WHEN 1 THEN Convert(int,T.ProbType) ELSE 0 END) = pt.LookupID
	WHERE ISNULL(T.isComplete,0) = 0
	AND ((PF.TriggerField = 'Status' AND T.tStatus = PF.TriggerValueID) OR (PF.TriggerField = 'Problem Type' AND (CASE ISNUMERIC(T.ProbType) WHEN 1 THEN pt.Value ELSE T.ProbType END) = PF.TriggerValue))
	--AND (CASE WHEN PF.EscalateType = 1 THEN DateDiff(DAY, isnull((CASE WHEN ISNULL(T.LastModifiedDate,'2000/01/01') > T.DateCaptured THEN T.LastModifiedDate ELSE T.DateCaptured END) ,'2000/01/01'), getdate())
	--WHEN PF.EscalateType = 2 THEN DateDiff(HOUR, isnull((CASE WHEN ISNULL(T.LastModifiedDate,'2000/01/01') > T.DateCaptured THEN T.LastModifiedDate ELSE T.DateCaptured END) ,'2000/01/01'), getdate())
	--ELSE DateDiff(MINUTE, isnull((CASE WHEN ISNULL(T.LastModifiedDate,'2000/01/01') > T.DateCaptured THEN T.LastModifiedDate ELSE T.DateCaptured END) ,'2000/01/01'), getdate()) END)  >= isnull(PF.EscalateTime ,0) 
END

--JOB
IF (CharIndex(',' + 'Job' +',' ,  ',' + @TriggerAreas + ',') > 0) 
BEGIN
	INSERT INTO @Trigger ([ProcessFlowID],[TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],
	[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
	[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],LastActivityDate,StatusID,EscalateType,EscalateTime,EscalationCountry,ExcludePublicHoliday,
	ExcludeSaturday,ExcludeSunday)
	SELECT DISTINCT PF.ProcessFlowID, 'Job', P.ProjectID, 'Status', LS.Value, null,
 P.DivID, P.EntityID, PEC.EntityContactID, P.SupplierID as [SupplierID], (select TOP 1 EntityContactID from EntityContact where EntityID = P.EntityID) as [SupplierContactID],
	UJT.UserID  as [AssigneeID],P.CreatedBy, UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
	'frmJobDetails', P.ProjectID  , LS.Value as [Status], LT.Value as [Type], P.ProjectName,
 (CASE WHEN P.DateModified > P.DateAdded THEN P.DateModified ELSE P.DateAdded END) as LastActivityDate,
	LS.LookupID,PF.EscalateType,PF.EscalateTime,PF.EscalationCountry,PF.ExcludePublicHoliday,
	PF.ExcludeSaturday,PF.ExcludeSunday
	FROM Projects P 
	JOIN Lookup LS
		ON P.ProjectStateID  = LS.LookupID 
	CROSS JOIN (select * from @Escalation where lower(TriggerArea) = 'job') PF
	LEFT JOIN (SELECT * FROM ProjContacts ) PEC
		ON P.ProjectID = PEC.ProjectID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
		ON P.SalesRepID = USR.StaffID 
	LEFT JOIN (SELECT * FROM JobTechnician where IsTechnician='true') JT
		ON P.ProjectID = JT.ProjectID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UJT
		ON JT.StaffID = UJT.StaffID
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
		ON UPM.StaffID = P.ProjectManagerID 
	LEFT JOIN Lookup LT
		ON P.ProjectTypeID  = LT.LookupID 
	WHERE isnull(P.IsComplete,0) = 0
	AND isnull(isJob,0) = 1
	AND P.ProjectStateID = PF.TriggerValueID
	--AND (CASE WHEN PF.EscalateType = 1 THEN DateDiff(DAY, isnull((CASE WHEN ISNULL(P.DateModified,'2000/01/01') > P.DateAdded THEN P.DateModified ELSE P.DateAdded END) ,'2000/01/01'), getdate())
	--WHEN PF.EscalateType = 2 THEN DateDiff(HOUR, isnull((CASE WHEN ISNULL(P.DateModified,'2000/01/01') > P.DateAdded THEN P.DateModified ELSE P.DateAdded END) ,'2000/01/01'), getdate())
	--ELSE DateDiff(MINUTE, isnull((CASE WHEN ISNULL(P.DateModified,'2000/01/01') > P.DateAdded THEN P.DateModified ELSE P.DateAdded END) ,'2000/01/01'), getdate()) END)  >= isnull(PF.EscalateTime ,0) 
END


--LEAD
IF (CharIndex(',' + 'Lead' +',' ,  ',' + @TriggerAreas + ',') > 0) 
BEGIN
	INSERT INTO @Trigger ([ProcessFlowID],[TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],
	[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
	[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],LastActivityDate,StatusID,EscalateType,EscalateTime,EscalationCountry,ExcludePublicHoliday,
	ExcludeSaturday,ExcludeSunday)
	SELECT DISTINCT PF.ProcessFlowID, 'Lead', LD.LeadID, 'Status', LS.Value, null,
 LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],  
UA.UserID as [AssigneeID],(select TOP 1 UserID from LeadStatusLog where LeadID = LD.LeadID order by Date), null  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],  
 'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.Notes,
 isnull(LSL.[Date], LD.DateCreated) as [LastActivityDate],
	LS.LookupID,PF.EscalateType,PF.EscalateTime,PF.EscalationCountry,PF.ExcludePublicHoliday,
	PF.ExcludeSaturday,PF.ExcludeSunday
FROM LeadDetails LD  
 JOIN Lookup LS  
  ON LD.StatusID = LS.LookupID   
  CROSS JOIN (select * from @Escalation where lower(TriggerArea) = 'lead') PF
 LEFT JOIN Lookup LT  
  ON LD.EntityTypeID = LT.LookupID   
 LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E  
  ON LD.EntityID = E.EntityID   
 LEFT JOIN (SELECT UserID, StaffID FROM Users) U  
  ON E.SalesConsID = U.StaffID   
 LEFT JOIN (SELECT UserID, StaffID From Users) UA
	ON LD.SalesConsID = UA.StaffID
	LEFT JOIN (SELECT LeadID, Max([Date])as [Date] FROM LeadStatusLog  GROUP BY LeadID ) LSL
	ON LD.LeadID = LSL.LeadID 
	WHERE ISNULL(LD.Converted,0) = 0
	AND isnull(isDeal,0) = 0
	AND LD.StatusID = PF.TriggerValueID
	--AND (CASE WHEN PF.EscalateType = 1 THEN DateDiff(DAY, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate())
	--WHEN PF.EscalateType = 2 THEN DateDiff(HOUR, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate())
	--ELSE DateDiff(MINUTE, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate()) END)  >= isnull(PF.EscalateTime ,0) 
END

--DEAL
IF (CharIndex(',' + 'Deal' +',' ,  ',' + @TriggerAreas + ',') > 0) 
BEGIN
	INSERT INTO @Trigger ([ProcessFlowID],[TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],
	[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
	[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],LastActivityDate,StatusID,EscalateType,EscalateTime,EscalationCountry,ExcludePublicHoliday,
	ExcludeSaturday,ExcludeSunday)
	SELECT DISTINCT PF.ProcessFlowID, 'Deal', LD.LeadID, 'Status', LS.Value, null,
 LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],  
UA.UserID as [AssigneeID],(select TOP 1 UserID from LeadStatusLog where LeadID = LD.LeadID order by Date), null  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],  
 'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.Notes,
 isnull(LSL.[Date], LD.DateCreated) as [LastActivityDate],
	LS.LookupID,PF.EscalateType,PF.EscalateTime,PF.EscalationCountry,PF.ExcludePublicHoliday,
	PF.ExcludeSaturday,PF.ExcludeSunday
FROM LeadDetails LD  
 JOIN Lookup LS  
  ON LD.StatusID = LS.LookupID   
  CROSS JOIN (select * from @Escalation where lower(TriggerArea) = 'deal') PF
 LEFT JOIN Lookup LT  
  ON LD.EntityTypeID = LT.LookupID   
 LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E  
  ON LD.EntityID = E.EntityID   
 LEFT JOIN (SELECT UserID, StaffID FROM Users) U  
  ON E.SalesConsID = U.StaffID   
 LEFT JOIN (SELECT UserID, StaffID From Users) UA
	ON LD.SalesConsID = UA.StaffID
	LEFT JOIN (SELECT LeadID, Max([Date])as [Date] FROM LeadStatusLog  GROUP BY LeadID ) LSL
	ON LD.LeadID = LSL.LeadID 
	WHERE ISNULL(LD.Converted,0) = 0
	AND isnull(isDeal,0) = 1
	AND LD.StatusID = PF.TriggerValueID
	--AND (CASE WHEN PF.EscalateType = 1 THEN DateDiff(DAY, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate())
	--WHEN PF.EscalateType = 2 THEN DateDiff(HOUR, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate())
	--ELSE DateDiff(MINUTE, isnull((isnull(LSL.[Date], LD.DateCreated)) ,'2000/01/01'), getdate()) END)  >= isnull(PF.EscalateTime ,0) 
END

Declare @PublicHolidays Table
(
  PublicHolidayID int,
  Description varchar(500),
  Date datetime,
  CompanyOpen bit,
  thisYear bit,
  CountryID int, 
  IsWorkDay bit
)

DECLARE @TID int
DECLARE @Date datetime
DECLARE @UserID int
DECLARE @EscalateType int
DECLARE @EscalateTime int
DECLARE @EscalationCountry int
DECLARE @ExcludePublicHoliday bit
DECLARE @ExcludeSaturday bit
DECLARE @ExcludeSunday bit
 
DECLARE DDCursor CURSOR FAST_FORWARD FOR
select TriggerID,LastActivityDate,EscalationCountry,EscalateType,EscalateTime,EscalationCountry,ExcludePublicHoliday,ExcludeSaturday,ExcludeSunday from @Trigger
 
OPEN DDCursor
FETCH NEXT FROM DDCursor INTO @TID,@Date,@UserID,@EscalateType,@EscalateTime,@EscalationCountry,@ExcludePublicHoliday,@ExcludeSaturday,@ExcludeSunday

WHILE @@FETCH_STATUS = 0
BEGIN

	IF(ISNULL(@ExcludePublicHoliday,0) = 1 OR ISNULL(@ExcludeSaturday,0) = 1 OR ISNULL(@ExcludeSunday,0) = 1)
	BEGIN
		DECLARE @SDATE DATETIME = @Date

		IF(ISNULL(@ExcludeSaturday,0) = 1)
		BEGIN
			WHILE DATENAME(WEEKDAY, @SDATE) = 'Saturday'
				SET @SDATE = DATEADD(DAY, 1, @SDATE)
		END

		IF(ISNULL(@ExcludeSunday,0) = 1)
		BEGIN
			WHILE DATENAME(WEEKDAY, @SDATE) = 'Sunday'
				SET @SDATE = DATEADD(DAY, 1, @SDATE)
		END
		IF(ISNULL(@ExcludePublicHoliday,0) = 1)
		BEGIN
			SET DATEFIRST 1
			DECLARE @STARTDATE DATETIME = @Date
			DECLARE @EndDATE DATETIME = (CASE WHEN @EscalateType = 1 THEN DATEADD(DAY, @EscalateTime, @STARTDATE) WHEN @EscalateType = 2 THEN DATEADD(HOUR, @EscalateTime, @STARTDATE) ELSE DATEADD(MINUTE, @EscalateTime, @STARTDATE) END)
			WHILE DATENAME(WEEKDAY, @EndDATE) = 'Saturday' OR DATENAME(WEEKDAY, @EndDATE) = 'Sunday'
				SET @EndDATE = (CASE WHEN @EscalateType = 1 THEN DATEADD(DAY, @EscalateTime, @STARTDATE) WHEN @EscalateType = 2 THEN DATEADD(HOUR, @EscalateTime, @STARTDATE) ELSE DATEADD(MINUTE, @EscalateTime, @STARTDATE) END)
			
			delete from @PublicHolidays
			insert into @PublicHolidays
			EXEC GetPublicHolidayByCountry @STARTDATE,@EndDATE,@EscalationCountry

			WHILE CAST(@SDATE as date) IN (select CAST([Date] as date) from @PublicHolidays)
				SET @SDATE = DATEADD(DAY, 1, @SDATE)
		END
		IF(@SDATE < getdate())
		BEGIN
			delete from @Trigger where TriggerID = @TID
		END
	END
	ELSE
	BEGIN
		IF((CASE WHEN @EscalateType = 1 THEN DateDiff(DAY, @Date, getdate())
		WHEN @EscalateType = 2 THEN DateDiff(HOUR, @Date, getdate())
		ELSE DateDiff(MINUTE, @Date, getdate()) END) < isnull(@EscalateTime ,0))
		BEGIN
			delete from @Trigger where TriggerID = @TID
		END
	END
	FETCH NEXT FROM DDCursor INTO @TID,@Date,@UserID,@EscalateType,@EscalateTime,@EscalationCountry,@ExcludePublicHoliday,@ExcludeSaturday,@ExcludeSunday
END
CLOSE DDCursor
DEALLOCATE DDCursor

UPDATE @Trigger
SET ManagerUserID =  SMU.UserID 
FROM @Trigger T
LEFT JOIN (SELECT UserID, StaffID FROM Users) UU
	ON T.[AssigneeUserID] = UU.UserID 
LEFT JOIN (SELECT StaffID, ManagerStaffID FROM Staff) SM
	ON UU.StaffID = SM.StaffID 
LEFT JOIN (SELECT StaffID, UserID FROM Users) SMU
	ON SM.ManagerStaffID = SMU.StaffID 
WHERE T.ManagerUserID is null


--Client tags
UPDATE @Escalation
SET 
[CreatorEmail] = CR.Email,
[CreatorCell] = CR.Cell,
[ClientEmail] = EC.Email,
[ClientCell] = EC.Cell,
[SupplierEmail] = SEC.Email,
[SupplierCell] = SEC.Cell,
[AssigneeEmail] = UA.Email,
[AssigneeCell] = UA.Cell,
[ManagerEmail] = UM.Email,
[ManagerCell] = UM.Cell,
[ClientManagerEmail] = USR.Email,
[ClientManagerCell] =USR.Cell
FROM  @Escalation P
LEFT JOIN @Trigger T
	ON T.ProcessFlowID = P.ProcessFlowID 
LEFT JOIN (SELECT * FROM Entity) E
	ON T.ClientID = E.EntityID 
LEFT JOIN (SELECT entityContactID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [ClientContact], isnull(cell, phone1) as [Cell], email FROM EntityContact) EC
	ON T.ClientEntityContactID  = EC.EntityContactID 
LEFT JOIN (SELECT * FROM Entity ) S
	ON T.SupplierID = S.EntityID 
LEFT JOIN (SELECT entityContactID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SupplierContact],  isnull(cell, phone1) as [Cell], email  FROM EntityContact ) SEC
	ON T.SupplierEntityContactID  = SEC.EntityContactID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) UA
	ON T.AssigneeUserID = UA.UserID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) CR
	ON T.CreatorUserID  = CR.UserID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) UM
	ON T.ManagerUserID  = UM.UserID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) USR
	ON T.ClientManagerUserID  = USR.UserID 

DECLARE @CUrrentDate as datetime
set @CUrrentDate = GETDATE()


/*************************************************************************************************************************************************************************
--Create Reminders to notify new assignees of escalation:
*************************************************************************************************************************************************************************/	
INSERT INTO Reminders (ReminderDate, MinsBeforeRemind, UserID, CreatedBy, [Subject], CreatedFromForm, CreatedFromID )
SELECT distinct 
DateAdd(hour, isnull(PF.ReminderDelayHours,0),getdate()),
0, 
isnull(
CASE PF.EscalationAssignee 
 	WHEN -2 THEN T.AssigneeUserID
	WHEN -3 THEN T.ManagerUserID
	WHEN -4 THEN T.ClientManagerUserID 
ELSE PF.EscalationAssignee END ,
T.AssigneeUserID) AS [Assignee],
T.AssigneeUserID, 
T.TriggerArea  + ' Escalated: ' + T.TriggerArea + ' #' + Convert(varchar,T.DocNo)  +  ' has been inactive for more than ' + convert(varchar,isnull(PF.EscalateAfterHoursElapsed,0)) + ' hour(s).'  ,
T.[FormName],
T.DocNo 
FROM  @Escalation E
LEFT JOIN @Trigger T
	ON T.ProcessFlowID = E.ProcessFlowID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 



/*************************************************************************************************************************************************************************
--Finally, update the status/priority of the original document to reflect the escalation
*************************************************************************************************************************************************************************/

IF((SELECT COUNT(*) FROM @Trigger where triggerArea = 'Ticket') > 0)
BEGIN
	DECLARE @Updated AS Table
	(
	ID bigint,
	Updated bit,
	StatusID int,
	[Type] varchar(500)
	)
	INSERT INTO  ticketStatus_log(EntityID,  TicketID, tStatus, UserID, CurrentStatus, [Date] )
	SELECT t.EntityID, t.ticketID, ll.Value, null, lll.Value, Getdate()
	FROM Tickets t
	JOIN Lookup ll on t.tStatus = ll.LookupID
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Ticket') TRG
		ON TRG.Docno = t.ticketID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN Lookup lll on E.EscalateToID = lll.LookupID
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND E.TriggerField = 'Status'

	UPDATE Tickets 
	SET
	LastModifiedDate = getdate(),
	tStatus = E.EscalateToID
	Output inserted.ticketID, 0, inserted.tStatus,E.TriggerField
	INTO @Updated
	FROM Tickets T
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Ticket') TRG
		ON TRG.Docno = T.TicketID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND E.TriggerField = 'Status'

	UPDATE Tickets 
	SET
	LastModifiedDate = getdate(),
	ProbType = E.EscalateToID
	Output inserted.ticketID, 0, inserted.ProbType,E.TriggerField
	INTO @Updated
	FROM Tickets T
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Ticket') TRG
		ON TRG.Docno = T.TicketID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND E.TriggerField = 'Problem Type'
	
	
	--Execute Process flow SP for each updated record sequencially
	DECLARE @UpdateID AS Bigint 
	DECLARE @UpdatedType AS varchar(500)

	SELECT @UpdateID = MIN(ID),@UpdatedType = MIN([Type]) FROM @Updated WHERE Updated = 0

	DECLARE @UpdateStatus AS varchar(MAX) = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @Updated WHERE ID = @UpdateID))
	While (SELECT MIN(ID) FROM @Updated WHERE Updated = 0) <= (SELECT MAX(ID) FROM @Updated WHERE Updated = 0)
		BEGIN
			EXEC [SP_Process_Flow_Trigger] 'Ticket', @UpdateID,@UpdatedType,@UpdateStatus,1
			UPDATE @Updated SET Updated = 1 WHERE ID = @UpdateID
			SET @UpdateID = (SELECT MIN(ID) FROM @Updated WHERE Updated = 0)
			SET @UpdateStatus = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @Updated WHERE ID = @UpdateID))
		END
END

IF((SELECT COUNT(*) FROM @Trigger where triggerArea = 'Job') > 0)
BEGIN
	DECLARE @JobUpdated AS Table
	(
	ID bigint,
	Updated bit,
	StatusID int
	)
	INSERT INTO JobStatus_Log(EntityID,  JobID, StatusID,jStatus, UserID, CurrentStatus, [Date] )
	SELECT p.EntityID, p.ProjectID,E.EscalateToID, ll.Value, null, lll.Value, Getdate()
	FROM Projects p
	JOIN Lookup ll on p.ProjectStateID = ll.LookupID
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Job') TRG
		ON TRG.Docno = p.ProjectID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN Lookup lll on E.EscalateToID = lll.LookupID
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(p.isJob,0) = 1

	UPDATE Projects  SET
	DateModified = getdate(),
	ProjectStateID = E.EscalateToID
	Output inserted.ProjectID, 0, inserted.ProjectStateID
	INTO @JobUpdated
	FROM Projects p
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Job') TRG
		ON TRG.Docno = p.ProjectID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(p.isJob,0) = 1
	
	--Execute Process flow SP for each updated record sequencially
	DECLARE @UpdateJobID AS Bigint = (SELECT MIN(ID) FROM @JobUpdated WHERE Updated = 0)
	DECLARE @UpdateJobStatus AS varchar(MAX) = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @JobUpdated WHERE ID = @UpdateJobID))
	While (SELECT MIN(ID) FROM @JobUpdated WHERE Updated = 0) <= (SELECT MAX(ID) FROM @JobUpdated WHERE Updated = 0)
		BEGIN
			EXEC [SP_Process_Flow_Trigger] 'Job', @UpdateJobID,'Status',@UpdateJobStatus,1
			UPDATE @JobUpdated SET Updated = 1 WHERE ID = @UpdateJobID
			SET @UpdateJobID = (SELECT MIN(ID) FROM @JobUpdated WHERE Updated = 0)
			SET @UpdateJobStatus = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @JobUpdated WHERE ID = @UpdateJobID))
		END
END

IF((SELECT COUNT(*) FROM @Trigger where triggerArea = 'Lead') > 0)
BEGIN
	DECLARE @LeadUpdated AS Table
	(
	ID bigint,
	Updated bit,
	StatusID int
	)
	INSERT INTO  LeadStatusLog(EntityID,  StatusID, StatusDescription, UserID, CurrentStatus, [Date] )
	SELECT ld.EntityID, E.EscalateToID, ll.Value, null, lll.Value, Getdate()
	FROM LeadDetails ld
	JOIN Lookup ll on ld.StatusID = ll.LookupID
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Lead') TRG
		ON TRG.Docno = ld.LeadID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN Lookup lll on E.EscalateToID = lll.LookupID
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(isDeal,0) = 0

	UPDATE LeadDetails  SET
	StatusID = E.EscalateToID
	Output inserted.LeadID, 0, inserted.StatusID
	INTO @LeadUpdated
	FROM LeadDetails L
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Lead') TRG
		ON TRG.Docno = L.LeadID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(isDeal,0) = 0
	
	
	--Execute Process flow SP for each updated record sequencially
	DECLARE @UpdateLeadID AS Bigint = (SELECT MIN(ID) FROM @LeadUpdated WHERE Updated = 0)
	DECLARE @UpdateLeadStatus AS varchar(MAX) = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @LeadUpdated WHERE ID = @UpdateLeadID))
	While (SELECT MIN(ID) FROM @LeadUpdated WHERE Updated = 0) <= (SELECT MAX(ID) FROM @LeadUpdated WHERE Updated = 0)
		BEGIN
			EXEC [SP_Process_Flow_Trigger] 'Lead', @UpdateLeadID,'Status',@UpdateLeadStatus,1
			UPDATE @LeadUpdated SET Updated = 1 WHERE ID = @UpdateLeadID
			SET @UpdateLeadID = (SELECT MIN(ID) FROM @LeadUpdated WHERE Updated = 0)
			SET @UpdateLeadStatus = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @LeadUpdated WHERE ID = @UpdateLeadID))
		END
END

IF((SELECT COUNT(*) FROM @Trigger where triggerArea = 'Deal') > 0)
BEGIN
	DECLARE @DealUpdated AS Table
	(
	ID bigint,
	Updated bit,
	StatusID int
	)
	INSERT INTO  LeadStatusLog(EntityID,  StatusID, StatusDescription, UserID, CurrentStatus, [Date] )
	SELECT ld.EntityID, E.EscalateToID, ll.Value, null, lll.Value, Getdate()
	FROM LeadDetails ld
	JOIN Lookup ll on ld.StatusID = ll.LookupID
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Deal') TRG
		ON TRG.Docno = ld.LeadID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN Lookup lll on E.EscalateToID = lll.LookupID
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(isDeal,0) = 1

	UPDATE LeadDetails  SET
	StatusID = E.EscalateToID
	Output inserted.LeadID, 0, inserted.StatusID
	INTO @DealUpdated
	FROM LeadDetails L
	JOIN (SELECT * FROM @Trigger where triggerArea = 'Deal') TRG
		ON TRG.Docno = L.LeadID 
	JOIN (SELECT * FROM  @Escalation) E
		ON TRG.ProcessFlowID = E.ProcessFlowID 
	JOIN (SELECT * FROM ProcessFlow) PF
		ON E.ProcessFlowID = PF.ProcessFlowID 
	WHERE TRG.DocNo is not null AND ISNULL(isDeal,0) = 1
	
	
	--Execute Process flow SP for each updated record sequencially
	DECLARE @UpdateDealID AS Bigint = (SELECT MIN(ID) FROM @DealUpdated WHERE Updated = 0)
	DECLARE @UpdateDealStatus AS varchar(MAX) = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @DealUpdated WHERE ID = @UpdateDealID))
	While (SELECT MIN(ID) FROM @DealUpdated WHERE Updated = 0) <= (SELECT MAX(ID) FROM @DealUpdated WHERE Updated = 0)
		BEGIN
			EXEC [SP_Process_Flow_Trigger] 'Deal', @UpdateDealID,'Status',@UpdateDealStatus,1
			UPDATE @DealUpdated SET Updated = 1 WHERE ID = @UpdateDealID
			SET @UpdateDealID = (SELECT MIN(ID) FROM @DealUpdated WHERE Updated = 0)
			SET @UpdateDealStatus = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @DealUpdated WHERE ID = @UpdateDealID))
		END
END



/*************************************************************************************************************************************************************************
--Finally, save to the ServiceMessage table for collection by the Fusion Unified Service:
*************************************************************************************************************************************************************************/

DECLARE @MessageList as TABLE
(
SendEmail bit,
SendSMS bit,
SendWhatsApp bit,
SendTo varchar(max),
SentFrom varchar(max),
MessageSubject varchar(max),
MessageBody  nvarchar(max),
DateCreated datetime,
SendViaService bit,
CreatedByUserID int,
AttachDocument bit,
AttachmentFiles varchar(max),
BccTo varchar(max), 
ModuleID int,
TemplateName varchar(max),
TemplateID int,
DocID bigint,
DocType varchar(max)
)

--EMAILS
INSERT INTO @MessageList (SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService, CreatedByUserID, AttachDocument, AttachmentFiles,BccTo,ModuleID,TemplateName,TemplateID,DocID,DocType)
SELECT distinct  1 as [SendEmail],  0 as [SendSMS],  0 as [SendWhatsApp], ST.Email  as [SendTo], null as [SentFrom],
P.MessageSubject as MessageSubject, P.MessageBody, @CUrrentDate as DateCreated, PF.SendViaService,1 as CreatedByUserID, 0 as AttachDocument,
'' as AttachmentFiles,
P.BCCTo,P.ModuleID,DT.UniqueTemplateName as TemplateName,DT.ID,T.TriggerID,T.TriggerArea
FROM @Trigger T
JOIN (SELECT * FROM @Escalation) P
	ON T.ProcessFlowID = P.ProcessFlowID
JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate DT
	ON PF.EscalateEmailTemplateID = DT.ID
LEFT JOIN (SELECT EntityID, replace(replace(replace(replace(Company,' ','_'), '/', ''),'\',''),'.','') as [Company] FROM Entity) E
	ON isnull(T.ClientID, T.SupplierID) = E.EntityID 
LEFT JOIN (
		SELECT ProcessFlowID, CreatorEmail as [Email], CreatorCell as [Cell], 1 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ClientEmail as [Email], ClientCell as [Cell], 0 as [SendToCreator], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT PFF.ProcessFlowID, TRAS.Email as [Email], TRAS.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],1 as [SendToNotifyUsers]  
		FROM @Escalation PFF
		JOIN @Trigger T ON PFF.ProcessFlowID = T.ProcessFlowID
		JOIN TicketReportAssignee TRA ON T.DocNo = TRA.TicketID
		JOIN Staff TRAS ON TRA.AssigneeID = TRAS.StaffID
		where PFF.TriggerArea = 'Ticket'
	) ST
	ON  ST.ProcessFlowID  = T.ProcessFlowID
	AND (
		(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.SendToCreator,0) =1 )
		OR 
		(isnull(PF.[SendToClient],0) = 1 AND isnull(ST.SendToClient,0) =1 )
		OR 
		(isnull(PF.[SendToSupplier],0) = 1 AND isnull(ST.[SendToSupplier],0) =1)
		OR 
		(isnull(PF.[SendToAssignee],0) = 1 AND isnull(ST.[SendToAssignee],0) =1)
		OR 
		(isnull(PF.[SendToManager],0) = 1 AND isnull(ST.[SendToManager],0) =1)
		OR 
		(isnull(PF.[SendToClientManager],0) =1 AND isnull(ST.[SendToClientManager],0) =1)
		OR 
		(isnull(PF.[SendToNotifyUsers],0) =1 AND isnull(ST.[SendToNotifyUsers],0) =1)
	)
WHERE PF.EscalateEmailTemplateID IS NOT NULL
AND isnull(ST.Email,'') like '%@%.%' OR P.BCCTo LIKE '%@%.%'


--SMS 
INSERT INTO @MessageList (SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService ,CreatedByUserID,ModuleID,TemplateName,TemplateID,DocID,DocType)
SELECT distinct 0 as [SendEmail],  1 as [SendSMS],  0 as [SendWhatsApp], ST.Cell  as [SendTo], null as [SentFrom],
P.MessageSubject, P.SMSBody , @CUrrentDate, PF.SendViaService, 1 ,
P.ModuleID, SST.UniqueTemplateName as TemplateName,SST.ID,T.TriggerID,T.TriggerArea
FROM @Trigger T
JOIN (SELECT * FROM @Escalation) P
	ON T.ProcessFlowID = P.ProcessFlowID
JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate SST
	ON PF.EscalateSMSTemplateID = SST.ID
LEFT JOIN (
		SELECT ProcessFlowID, CreatorEmail as [Email], CreatorCell as [Cell], 1 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ClientEmail as [Email], ClientCell as [Cell], 0 as [SendToCreator], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT ProcessFlowID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager],0 as [SendToNotifyUsers]  FROM @Escalation
		UNION ALL
		SELECT PFF.ProcessFlowID, TRAS.Email as [Email], TRAS.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],1 as [SendToNotifyUsers]  
		FROM @Escalation PFF
		JOIN @Trigger T ON PFF.ProcessFlowID = T.ProcessFlowID
		JOIN TicketReportAssignee TRA ON T.DocNo = TRA.TicketID
		JOIN Staff TRAS ON TRA.AssigneeID = TRAS.StaffID
		where PFF.TriggerArea = 'Ticket'
	) ST
	ON  ST.ProcessFlowID  = T.ProcessFlowID
	AND (
		(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.SendToCreator,0) =1 )
		OR 
		(isnull(PF.[SendToClient],0) = 1 AND isnull(ST.SendToClient,0) =1 )
		OR 
		(isnull(PF.[SendToSupplier],0) = 1 AND isnull(ST.[SendToSupplier],0) =1)
		OR 
		(isnull(PF.[SendToAssignee],0) = 1 AND isnull(ST.[SendToAssignee],0) =1)
		OR 
		(isnull(PF.[SendToManager],0) = 1 AND isnull(ST.[SendToManager],0) =1)
		OR 
		(isnull(PF.[SendToClientManager],0) =1 AND isnull(ST.[SendToClientManager],0) =1)
		OR 
		(isnull(PF.[SendToNotifyUsers],0) =1 AND isnull(ST.[SendToNotifyUsers],0) =1)
	)
WHERE PF.EscalateSMSTemplateID IS NOT NULL
AND  len(isnull(ST.Cell,'')) > 9


select * from @MessageList
GO