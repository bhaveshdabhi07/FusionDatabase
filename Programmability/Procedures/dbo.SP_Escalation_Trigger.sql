SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Escalation_Trigger] 
AS


--Created by		:      Hal Fynn
--Created date      :      2019/04/18 14:14
--Modified by		:      Johan,Freddy en Dylan
--Last modified     :      2021/06/15 09:05


DECLARE @Trigger as TABLE
(
[ID] bigint identity(1,1),
[TriggerArea] varchar(500),
[DivisionID] int,
[ClientID] bigint,
[ClientEntityContactID] bigint,
[SupplierID] bigint,
[SupplierEntityContactID] bigint,
[AssigneeUserID] bigint,
[ManagerUserID] bigint,
[ClientManagerUserID] bigint,
[FormName]  varchar(1000),
[DocNo] bigint,
[DocType] varchar(4000),
[DocTypeID] int,
[DocStatus] varchar(1000),
[DocNotes] varchar (4000),
[LastActivityDate] datetime,
[SeverityID] int,
[DueDate] datetime
)

/*************************************************************************************************************************************************************************
--Populate a Temp table based on triggering form's module:
*************************************************************************************************************************************************************************/

--TICKET
INSERT INTO @Trigger (TriggerArea, [DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocTypeID], [DocNotes], [LastActivityDate],[SeverityID])
SELECT DISTINCT  'Ticket', T.DivID  ,T.EntityID, TEC.EntityContactID, T.SupplierID, TSEC.TicketSupplierContactID,
T.UserID, null as [ManagerUserID], U.UserID as [ClientManagerUserID], 
'frmLogTicketnew' as [FormName], T.ticketID, LS.Value as [Status], LT.Value as [Type],LT.LookupID ,T.Reference, 
CASE WHEN T.LastModifiedDate > isnull(TS.[Date], T.DateCaptured  ) THEN T.LastModifiedDate ELSE isnull(TS.[Date],T.DateCaptured  ) END as [LastActivityDate],
T.[SeverityID]
FROM Tickets T
LEFT JOIN (SELECT * FROM TicketContacts) TEC
	ON T.ticketID = TEC.TicketID 
LEFT JOIN (SELECT * FROM TicketSupplierContacts) TSEC
	ON T.ticketID = TSEC.TicketID 
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
	ON T.EntityID = E.EntityID 
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
	ON E.SalesConsID = U.StaffID 
LEFT JOIN Lookup LS 
	ON T.tStatus = LS.LookupID 
LEFT JOIN Lookup LT 
	ON T.TicketType = LT.LookupID 
LEFT JOIN (SELECT TicketID, Max([Date])as [Date] FROM ticketStatus_log  GROUP BY TicketID ) TS
	ON T.ticketID = TS.TicketID 
WHERE  isnull(IsComplete,0) = 0

--LEAD
INSERT INTO @Trigger (TriggerArea,[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocTypeID],[DocNotes], [LastActivityDate],[SeverityID])
SELECT DISTINCT 'Lead' as [Area], LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],
LD.SalesConsID as [AssigneeID], LD.SalesConsID  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],
'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type],LT.LookupID , LD.[Description],
isnull(LSL.[Date], LD.DateCreated) as [LastActivityDate],
StatusID as [Severity]
FROM  LeadDetails LD
LEFT JOIN Lookup LS
	ON LD.StatusID = LS.LookupID 
LEFT JOIN Lookup LT
	ON LD.EntityTypeID = LT.LookupID 
LEFT JOIN (SELECT LeadID, Max([Date])as [Date] FROM LeadStatusLog  GROUP BY LeadID ) LSL
	ON LD.LeadID = LSL.LeadID 
WHERE isnull(LD.Converted,0) = 0

--JOB
INSERT INTO @Trigger (TriggerArea,[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocTypeID],[DocNotes], [LastActivityDate],[SeverityID],[DueDate])
SELECT DISTINCT 'Job', P.DivID, P.EntityID, PEC.EntityContactID, P.SupplierID as [SupplierID], null as [SupplierContactID],
UJT.UserID  as [AssigneeID], UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
'frmJobDetails', P.ProjectID  , LS.Value as [Status], LT.Value as [Type], LT.LookupID , P.ProjectName,
CASE WHEN P.DateModified  > isnull(JS.[Date],P.DateAdded   ) THEN P.DateModified ELSE isnull(JS.[Date],P.DateAdded ) END as [LastActivityDate],
P.ProjectStateID as [SeverityID],
P.CustomerDueDate as [DueDate]
FROM Projects P 
LEFT JOIN (SELECT * FROM ProjContacts ) PEC
	ON P.ProjectID = PEC.ProjectID 
LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
	ON P.SalesRepID = USR.StaffID 
LEFT JOIN (SELECT * FROM JobTechnician where IsEngineer is null ) JT
	ON P.ProjectID = JT.ProjectID 
LEFT JOIN (SELECT StaffID, UserID FROM Users) UJT
	ON JT.StaffID = UJT.StaffID
LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
	ON UPM.StaffID = P.ProjectManagerID 
LEFT JOIN Lookup LS
	ON P.ProjectStateID  = LS.LookupID 
LEFT JOIN Lookup LT
	ON P.ProjectTypeID  = LT.LookupID 
LEFT JOIN (SELECT JobID, Max([Date])as [Date] FROM JobStatus_Log GROUP BY JobID ) JS
	ON P.ProjectID = JS.JobID
WHERE isnull(P.IsComplete,0) = 0
AND isnull(isJob,0) = 1



/*************************************************************************************************************************************************************************
--Filter based on whether or not there is a matching Process Flow rule for the passed record (also get message templates at the same time:
*************************************************************************************************************************************************************************/
DECLARE @Escalation as TABLE
(
ProcessFlowID int,
ID bigint,
[EmailMessageSubject] varchar(max),
[EmailMessageContent] varchar(max),
[EmailMessageBody] nvarchar(max),
[SMSTemplate]  varchar(max),
[ActionComments] varchar(max),
[ClientEmail] varchar(500),
[ClientCell] varchar(20),
[SupplierEmail] varchar(500),
[SupplierCell] varchar(20),
[AssigneeEmail] varchar(500),
[AssigneeCell] varchar(20),
[ManagerEmail] varchar(500),
[ManagerCell] varchar(20),
[ClientManagerEmail] varchar(500),
[ClientManagerCell] varchar(20)
)
-- Status insert
INSERT INTO @Escalation (ProcessFlowID, ID, [EmailMessageSubject],[EmailMessageContent], EmailMessageBody, SMSTemplate, ActionComments )
SELECT PF.ProcessFlowID, T.ID, 
PF.EmailSubject, PF.EmailContent, HT.HtmlTemplate, CASE WHEN PF.SendSMS = 1 THEN  PF.SMSTemplate ELSE null END, 
CASE WHEN PF.SendAction = 1 THEN  PF.ActionComments  ELSE null END
FROM @Trigger T
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON T.TriggerArea like PF.TriggerArea 
	and PF.Triggerfield = 'Status' 
	AND T.DocStatus  like PF.TriggerValue 
	AND (T.DivisionID = PF.DivisionID  OR PF.DivisionID = 0) 
	AND (isnull(PF.EscalateOnlyTypeID,0) = 0 OR PF.EscalateOnlyTypeID = T.DocTypeID  )
	AND DateDiff(Hour, isnull(T.LastActivityDate ,'2000/01/01'), getdate()) >= isnull(PF.EscalateAfterHoursElapsed ,0)
	AND (isnull(T.[SeverityID],0) <> isnull(PF.EscalateToID ,0) OR isnull(PF.EscalateToID ,0)  = 0)
LEFT JOIN (SELECT * FROM Templates) HT
	ON PF.EmailTemplateID = HT.TemplateID AND isnull(PF.SendEmail,0) = 1
WHERE PF.ProcessFlowID is not null
AND isnull(PF.SendEscalation,0) = 1

--PastDue insert
INSERT INTO @Escalation (ProcessFlowID, ID, [EmailMessageSubject],[EmailMessageContent], EmailMessageBody, SMSTemplate, ActionComments )
SELECT PF.ProcessFlowID, T.ID, 
PF.EmailSubject, PF.EmailContent, HT.HtmlTemplate, CASE WHEN PF.SendSMS = 1 THEN  PF.SMSTemplate ELSE null END, 
CASE WHEN PF.SendAction = 1 THEN  PF.ActionComments  ELSE null END
FROM @Trigger T
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON T.TriggerArea like PF.TriggerArea 
	and PF.Triggerfield = 'PastDue' 
	AND T.DueDate <= GETDATE()
	AND (T.DivisionID = PF.DivisionID  OR PF.DivisionID = 0) 
	AND (isnull(PF.EscalateOnlyTypeID,0) = 0 OR PF.EscalateOnlyTypeID = T.DocTypeID  )
	AND DateDiff(Hour, isnull(T.LastActivityDate ,'2000/01/01'), getdate()) >= isnull(PF.EscalateAfterHoursElapsed ,0)
	AND (isnull(T.[SeverityID],0) <> isnull(PF.EscalateToID ,0) OR isnull(PF.EscalateToID ,0)  = 0)
LEFT JOIN (SELECT * FROM Templates) HT
	ON PF.EmailTemplateID = HT.TemplateID AND isnull(PF.SendEmail,0) = 1
LEFT JOIN Lookup LS
	ON PF.EscalateToID = LS.LookupID
WHERE PF.ProcessFlowID is not null
AND isnull(PF.SendEscalation,0) = 1
AND t.DocStatus <> LS.[Value]

DELETE FROM @Trigger WHERE ID not in (SELECT ID FROM @Escalation )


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
	ON T.ID = E.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 


/*************************************************************************************************************************************************************************
--Finally, update the status/priority of the original document to reflect the escalation
*************************************************************************************************************************************************************************/

DECLARE @Updated AS Table
(
ID bigint,
Updated bit,
StatusID int
)

--TICKETS
UPDATE Tickets  SET
LastModifiedDate = getdate(),
SeverityID = CASE WHEN isnull(PF.EscalateToID,0) = 0 THEN T.SeverityID ELSE PF.EscalateToID END,
userID = isnull(CASE PF.EscalationAssignee 
 		WHEN -2 THEN TRG.AssigneeUserID
		WHEN -3 THEN TRG.ManagerUserID
		WHEN -4 THEN TRG.ClientManagerUserID 
		ELSE PF.EscalationAssignee END ,
		TRG.AssigneeUserID) 
FROM Tickets T
LEFT JOIN (SELECT * FROM @Trigger where triggerArea = 'Ticket') TRG
	ON TRG.Docno = T.TicketID 
LEFT JOIN (SELECT * FROM  @Escalation) E
	ON TRG.ID = E.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 
WHERE TRG.DocNo is not null


--JOBS
UPDATE Projects  SET
DateModified  = getdate(),
ProjectStateID  = CASE WHEN isnull(PF.EscalateToID,0) = 0 THEN ProjectStateID ELSE PF.EscalateToID END 
Output inserted.ProjectID, 0, inserted.ProjectStateID
INTO @Updated
FROM Projects P
LEFT JOIN (SELECT * FROM @Trigger where triggerArea = 'Job') TRG
	ON TRG.Docno = P.ProjectID 
LEFT JOIN (SELECT * FROM  @Escalation) E
	ON TRG.ID = E.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 
WHERE TRG.DocNo is not null

--Execute Process flow SP for each updated record sequencially
DECLARE @UpdateID AS Bigint = (SELECT MIN(ID) FROM @Updated WHERE Updated = 0)
DECLARE @UpdateStatus AS varchar(MAX) = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @Updated WHERE ID = @UpdateID))
While (SELECT MIN(ID) FROM @Updated WHERE Updated = 0) <= (SELECT MAX(ID) FROM @Updated WHERE Updated = 0)
	BEGIN
		EXEC [SP_Process_Flow_Trigger] 'Job', @UpdateID,'Status',@UpdateStatus,1
		UPDATE @Updated SET Updated = 1 WHERE ID = @UpdateID
		SET @UpdateID = (SELECT MIN(ID) FROM @Updated WHERE Updated = 0)
		SET @UpdateStatus = (SELECT [Value] FROM Lookup WHERE LookupID = (SELECT StatusID FROM @Updated WHERE ID = @UpdateID))
	END

--LEADS
UPDATE LeadDetails   SET
StatusID  = CASE WHEN isnull(PF.EscalateToID,0) = 0 THEN StatusID ELSE PF.EscalateToID END,
SalesConsID =  isnull(CASE PF.EscalationAssignee 
 		WHEN -2 THEN TRG.AssigneeUserID
		WHEN -3 THEN TRG.ManagerUserID
		WHEN -4 THEN TRG.ClientManagerUserID 
		ELSE PF.EscalationAssignee END ,
		TRG.AssigneeUserID)
FROM LeadDetails LD
LEFT JOIN (SELECT * FROM @Trigger where triggerArea = 'Lead') TRG
	ON TRG.Docno = LD.LeadID 
LEFT JOIN (SELECT * FROM  @Escalation) E
	ON TRG.ID = E.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 
WHERE TRG.DocNo is not null

INSERT INTO  LeadStatusLog (EntityID,  LEadID, StatusDescription, UserID, CurrentStatus, [Date] )
SELECT LD.EntityID, LD.LeadID, 'ESCALATION', null, 'ESCALATION', Getdate()
FROM LeadDetails LD
LEFT JOIN (SELECT * FROM @Trigger where triggerArea = 'Lead') TRG
	ON TRG.Docno = LD.LeadID 
LEFT JOIN (SELECT * FROM  @Escalation) E
	ON TRG.ID = E.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON E.ProcessFlowID = PF.ProcessFlowID 
WHERE TRG.DocNo is not null

GO