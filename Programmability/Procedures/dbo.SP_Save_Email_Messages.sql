SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Save_Email_Messages]
AS

--Created by		:      Bhavesh Dabhi
--Created date      :      2120/10/25 13:10
--Modified by		:      
--Last modified     :      
--Comment			:	   


DECLARE @ProcessFlow as TABLE
(
ID int,
StaffID int,
[EmailMessageSubject] varchar(max),
[EmailMessageContent] varchar(max),
[MessageContent] varchar(max),
[Email] varchar(500)
)
INSERT INTO @ProcessFlow (ID,StaffID, [EmailMessageSubject],[EmailMessageContent],[MessageContent], Email)
SELECT N.NoticeID,(CASE WHEN N.MessageType = 'Staff' THEN ns.StaffID
WHEN N.MessageType = 'Division' THEN u.StaffID
WHEN N.MessageType = 'Business Unit' THEN s.StaffID END), 
HT.Subject, HT.Data,N.Details,null
FROM NoticeBoard N
left join NoticeStaff ns on N.NoticeID = ns.NoticeID
left join NoticeDivision nd on N.NoticeID = nd.NoteID
left join UserDivisions ud on nd.DivisionID = ud.DivisionID
left join Users u on ud.UserID = u.UserID
left join BusinessUnitNote nb on N.NoticeID = nb.NoticeID
left join Staff s on nb.JobDepartmentID = s.JobDepartment
left join (select * from Messaging where FromDocType = 'Messaging' AND CAST(DateCreated as date) = CAST(GETDATE() as date)) m on N.NoticeID = m.FromDocID
LEFT JOIN (SELECT * FROM DocumentTemplate) HT
	ON N.TemplateID = HT.ID AND isnull(N.SendEmailNotification,0) = 1
WHERE CAST(N.StartDate as date) = CAST(GETDATE() as date)
AND ((N.MessageType = 'Staff' AND ns.StaffID IS NOT NULL)
OR (N.MessageType = 'Division' AND u.StaffID IS NOT NULL)
OR (N.MessageType = 'Business Unit' AND s.StaffID IS NOT NULL)
)
AND (m.MessagingID IS NULL)

--Client tags
UPDATE @ProcessFlow
SET 
Email = s.Email,
[EmailMessageContent]=
		replace(replace(replace(replace(replace(replace(replace(replace(replace([EmailMessageContent]
			,'{StaffNo}', isnull(s.StaffNum,'')
		)
			,'{StaffName}', isnull(S.Firstname + ' ' + s.Surname,'')
		)
			,'{FirstName}', isnull(S.Firstname,'')
		)
			,'{Surname}', isnull(S.Surname,'')
		)
			,'{Initial}', isnull(S.Initials,'')
		)
			,'{Position}', isnull(po.Value,'')
		)
			,'{Division}', isnull(d.Value,'')
		)
			,'{BusinessUnit}', isnull(b.Value,'')
		)
			,'{MessageContent}', isnull(P.MessageContent,'')
		),
[EmailMessageSubject] =
		replace(replace(replace(replace(replace(replace(replace(replace(replace([EmailMessageContent]
			,'{StaffNo}', isnull(s.StaffNum,'')
		)
			,'{StaffName}', isnull(S.Firstname + ' ' + s.Surname,'')
		)
			,'{FirstName}', isnull(S.Firstname,'')
		)
			,'{Surname}', isnull(S.Surname,'')
		)
			,'{Initial}', isnull(S.Initials,'')
		)
			,'{Position}', isnull(po.Value,'')
		)
			,'{Division}', isnull(d.Value,'')
		)
			,'{BusinessUnit}', isnull(b.Value,'')
		)
			,'{MessageContent}', isnull(P.MessageContent,'')
		)
FROM  @ProcessFlow P
LEFT JOIN (SELECT * FROM Staff) s
	ON P.StaffID = s.StaffID 
LEFT JOIN Lookup d
	ON s.Departmentid = d.LookupID 
LEFT JOIN Lookup b
	ON s.JobDepartment = b.LookupID 
LEFT JOIN Lookup po
	ON s.position = po.LookupID 

/*************************************************************************************************************************************************************************
--Finally, save to the ServiceMessage table for collection by the Fusion Unified Service:
*************************************************************************************************************************************************************************/
--EMAILS
INSERT INTO Messaging (SendEmail, SendSMS, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService, CreatedByUserID,FromDocID,FromDocType)
SELECT distinct  1 as [SendEmail],  0 as [SendSMS], P.Email  as [SendTo], null as [SentFrom],
P.EmailMessageSubject, P.EmailMessageContent, getdate(), 1 ,1,P.ID,'Messaging'
FROM @ProcessFlow P
where isnull(P.Email,'') like '%@%.%'

GO