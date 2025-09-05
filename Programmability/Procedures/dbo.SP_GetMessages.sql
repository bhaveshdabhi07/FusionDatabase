SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages]
(@StaffID int,@UserID int,@IsAdmin bit,
@IsTimesheet bit,@IsTimesheetApprover bit,@IsAuthMsg bit,
@IsLeave bit,@IsLeaveApprover bit,@IsClaim bit,@IsClaimApprover bit,
@IsDetail bit,@IsDetailApprover bit,@IsLead bit,@IsOpportunity bit,
@IsAction bit,@IsQuote bit,@IsNote bit,@DefaultDivisionID int,
@JobDepartment int,@IsNoteAdmin bit,@IsReview bit,
@IsDeal bit,@IsClient bit,@EntityID int,
@IsProject bit,@IsCRM bit,@IsPayroll bit,@IsTicket bit, @IsJob bit, @IsTask bit,
@IsPerformanceManagement bit,@IsOnboard bit = 0,@EnableOnboardCustomerProject bit = 0,
@IsStaffBooking bit = 0)
as


--Created by         :      Hal Fynn
--Created date       :      2018/08/16 17:26
--Last modified by   :      Hemendra Vanpariya
--Last modified      :      2025/07/17
--Comments           :      Resolved the count issues


DECLARE @PageAccessDate AS DateTime
DECLARE @TimesheetOpenID  AS int
DECLARE @TimesheetPostedID AS int
DECLARE @TimesheetDeclinedID AS int
DECLARE @DetailDeclinedID as int
DECLARE @DetailPendingID AS int
DECLARE @Notifications AS TABLE
(
[MessageType] varchar(max),
[Message] varchar(max),
[URL] varchar(max),
[ListCount] int,
[IsOverdue] bit,
[SubType] varchar(max),
[TempID] int
)


SET @PageAccessDate = (SELECT Max([DateTime]) FROM PageAccessLog PAL
   LEFT JOIN UserModulePermission UMP
   ON PAL.UserModulePermissionID = UMP.UserModulePermissionId
   WHERE PAL.UserID = @UserID AND UMP.PermissionName='APPROVE_TIMESHEET')
SET @TimesheetOpenID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Open')
SET @TimesheetPostedID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Posted')
SET @TimesheetDeclinedID = (Select top 1 LookupID from Lookup where Class='devapptstatus' and Value='Declined')


--SELECT userid, count(userID) as [All] FROM OnlineTimesheetApproval group by userid ORDER by  [All]
--SELECT * FROM users where userid = 357

/********************************************************************************************
IMPORTANT NOTIFICATIONS
********************************************************************************************/
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 
'IMPORTANT NOTIFICATIONS', 'You have ' + convert(varchar,Count(m.MessagingID)) + ' important notifications',
'' as [URL], 
Count(m.MessagingID),
0 as [IsOverdue],
1
FROM Messaging m
join (select CAST(Value as int) as UserID,LinkedTo from SubLinkLookup t where Class = 'ProcessFlowNotificationTo') sl
	on m.SendTo = sl.LinkedTo
WHERE m.SendNotification = 1 
AND ISNULL(m.IsSent,0) = 0
AND sl.UserID = @UserID

/********************************************************************************************
TIMESHEET MESSAGES
********************************************************************************************/
IF @IsTimesheet = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 
'TIME', 'You have ' + convert(varchar,Count(T.TimesheetID)) + ' Timesheet(s) to approve',
'/TimeSheet/ApproveTimesheet' as [URL], 
Count(T.TimesheetID),
0 as [IsOverdue],
1
FROM DevAppointment DA 
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
WHERE DA.ForUserID IN 
(
SELECT UserID FROM OnlineTimesheetApproval OTA WHERE OTA.ForuserID = @UserID 
UNION ALL
SELECT @UserID
)
AND DA.DevApptStatus = @TimesheetPostedID

UNION ALL

SELECT 
'TIME', 'You have ' + convert(varchar,Count(T.TimesheetID)) + ' un-posted Timesheet(s)',
'/TimeSheet/Capture' as [URL], 
Count(T.TimesheetID),
0 as [IsOverdue],
2
FROM DevAppointment DA 
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
WHERE T.DeveloperID = @UserID
AND DA.DevApptStatus = @TimesheetOpenID

UNION ALL

SELECT 
'TIME', 'You have ' + convert(varchar,Count(T.TimesheetID)) + ' declined Timesheet(s)',
'/TimeSheet/Capture' as [URL], 
Count(T.TimesheetID),
0 as [IsOverdue],
3
FROM DevAppointment DA 
Left Join Timesheet T
ON DA.DevapptID = T.DevApptID
WHERE T.DeveloperID = @UserID
AND DA.DevApptStatus = @TimesheetDeclinedID
END

/********************************************************************************************
TIMESHEET DOCUMENT MESSAGES
********************************************************************************************/
IF @IsTimesheet = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 'TIME','You have '+  convert(varchar,Count(TimesheetDocumentID)) +' Timesheet Document(s) to approve ','/TimeSheet/ApproveTimesheet',
Count(TimesheetDocumentID) as [TimesheetDocumentForApproval],0,4
FROM TimesheetDocument TD
WHERE TD.CreatedDate > isnull(@PageAccessDate,'2000/01/01')
AND TD.UserID IN 
(

SELECT UserID FROM OnlineTimesheetApproval OTA WHERE OTA.ForUserID = @UserID 

)
END

/********************************************************************************************
LEAVE MESSAGES
********************************************************************************************/
IF @IsLeave = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'LEAVE','You have '+ convert(varchar,Count(LeaveID)) +' Leave Request(s) to approve','/Leave/Manager',
Count(LeaveID) as [LeaveForApproval],0
FROM Leave L
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON L.UserID = U.StaffID
LEFT JOIN Staff S
ON U.StaffID = S.StaffID
WHERE 
S.isActive = 1 AND
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND 
(
(L.Appr1 = @StaffID AND isnull(L.IsAppr1,0) = 0)
OR
(L.Appr2 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 0 )
OR
(L.Appr3 = @StaffID AND isnull(L.IsAppr1,0) = 1 AND isnull(L.IsAppr2,0) = 1 AND isnull(L.IsAppr3,0) = 0)
)
END


/********************************************************************************************
EXPENSE CLAIM MESSAGES
********************************************************************************************/
IF @IsClaim = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'CLAIMS','You have ' + convert(varchar,count(EM.DocID)) +  ' Claim(s) to approve','/Claim/Claims',
count(EM.DocID)      as [ClaimsForApproval],0
FROM EXPENDITURE_MASTER EM
WHERE DocType = 'Expense Claim' 
AND DocStatus = 'Pending'
AND CASE WHEN isnull(Appr3,0) <> 0 AND isnull(IsAppr1,0) = 1 AND isnull(IsAppr2,0) = 1 AND isnull(Appr3,0) = 0 THEN Appr3 
       ELSE CASE WHEN isnull(Appr2,0) <> 0 AND isnull(IsAppr1,0) = 1 AND isnull(IsAppr2,0) = 0  THEN Appr2
       ELSE CASE WHEN isnull(Appr1,0) <> 0 AND isnull(IsAppr1,0) = 0 THEN Appr1
       END END END 
       = @Staffid
END


/********************************************************************************************
STAFF DETAILS MESSAGES
********************************************************************************************/
IF @IsDetail = 1 AND @IsDetailApprover =1
BEGIN

INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
select 'DETAILS','You have ' + convert(varchar,count(spa.StaffID)) +  ' Staff Detail update(s) to approve',
'/MiDetail/UpdateLog',COUNT(SPA.StaffID),0,1
from   
(
select spa.StaffID,sas.Value
FROM  StaffDetailPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
union all
select spa.StaffID,sas.Value
FROM  StaffContactPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffHRPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffBankPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffAddressPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffKin1PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffKin2PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  staffMedical_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffInsurance_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  InsuranceBeneficiary_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffDocuments_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and (Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  AccASSET_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and(Value='Pending' or Value='WIP – Pending')) sas
on sdp.ApprovalStatus=sas.LookupID
)as SPA
JOIN (SELECT StaffID, IsActive FROM Staff) S
ON S.StaffID = SPA.StaffID
WHERE isnull(S.IsActive,1) = 1
and (@IsDetailApprover=1 or (@IsDetailApprover=0 and S.StaffID=@StaffID))

UNION ALL

select 'DETAILS','You have ' + convert(varchar,count(spa.StaffID)) +  ' rejected Staff Detail update(s)',
'/MiDetail/UpdateLog',COUNT(SPA.StaffID),0,2
from   
(
select spa.StaffID,sas.Value
FROM  StaffDetailPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
union all
select spa.StaffID,sas.Value
FROM  StaffContactPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffHRPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffBankPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffAddressPendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffKin1PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffKin2PendingApproval sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  staffMedical_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffInsurance_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  InsuranceBeneficiary_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  StaffDocuments_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
Union all
select spa.StaffID,sas.Value
FROM  AccASSET_ApprovalPending sdp
join Staff_PendingApproval spa on sdp.StaffApprovalPendingID=spa.ID
Join (select * from lookup where Class='StaffApprovalStatus' and Value='Rejected') sas
on sdp.ApprovalStatus=sas.LookupID
)as SPA
JOIN (SELECT StaffID, IsActive FROM Staff) S
ON S.StaffID = SPA.StaffID
WHERE isnull(S.IsActive,1) = 1
--and s.StaffID=@StaffID
and (@IsDetailApprover=1 or (@IsDetailApprover=0 and S.StaffID=@StaffID))
END

/********************************************************************************************
LEADS AND DEALS MESSAGES
********************************************************************************************/
IF @IsLead = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 'LEAD', 'You have '+ convert(varchar,COUNT(1)) +' new Lead(s)' ,
'/MiLeads/Manage',
COUNT(1),
0,1
FROM LeadDetails LD
LEFT JOIN Lookup L
ON LD.StatusID = L.LookupID
WHERE isnull(LD.Converted,0) = 0
AND LD.SalesConsID = @StaffID  AND ISNULL(LD.isDeal,0) = 0
AND (isnull(L.Value ,'New') like '%new%' OR L.Value like '%open%')

UNION ALL

SELECT 
'LEAD', 'You have '+ convert(varchar,COUNT(1)) + ' Lead(s) about to expire' ,
'/MiLeads/Manage',
COUNT(1),
0,2
FROM LeadDetails LD
LEFT JOIN (SELECT LeadID,  max(LeadStatusLogID) as [LeadStatusLogID]  FROM LeadStatusLog GROUP BY LeadID) LSM
ON LD.LeadID = LSM.LeadID
LEFT JOIN (SELECT LeadStatusLogID, StatusID, [Date] FROM LeadStatusLog) LS
ON LSM.LeadStatusLogID= LS.LeadStatusLogID
LEFT JOIN Lookup L
ON LS.StatusID = L.LookupID
WHERE isnull(LD.Converted,0) = 0
AND LD.SalesConsID = @StaffID  AND ISNULL(LD.isDeal,0) = 0
AND isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date])  < dateAdd(hour,-1, getdate())
END



IF @IsDeal = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 
'DEAL', 'You have '+ convert(varchar,COUNT(1)) +' new Deal(s)',
'/MiDeals/Manage',
COUNT(1),
0,1
FROM LeadDetails LD
LEFT JOIN Lookup L
ON LD.StatusID = L.LookupID
WHERE LD.SalesConsID = @StaffID AND ISNULL(LD.isDeal,0) = 1
AND (isnull(L.Value ,'New') like '%new%' OR L.Value like '%open%')

UNION ALL 

SELECT 
'DEAL',  'You have '+ convert(varchar,COUNT(1)) + ' Deal(s) about to expire' ,
'/MiDeals/Manage',
COUNT(1)
,0,2
FROM LeadDetails LD
LEFT JOIN (SELECT LeadID,  max(LeadStatusLogID) as [LeadStatusLogID]  FROM LeadStatusLog GROUP BY LeadID) LSM
ON LD.LeadID = LSM.LeadID
LEFT JOIN (SELECT LeadStatusLogID, StatusID, [Date] FROM LeadStatusLog) LS
ON LSM.LeadStatusLogID= LS.LeadStatusLogID
LEFT JOIN Lookup L
ON LS.StatusID = L.LookupID
WHERE LD.SalesConsID = @StaffID AND ISNULL(LD.isDeal,0) = 1
AND isnull(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date])  < dateAdd(hour,-1, getdate())

END


/********************************************************************************************
OPPORTUNITY MESSAGES
********************************************************************************************/
IF @IsOpportunity = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 
'OPPORTUNTIY','You have ' + Convert(varchar,SUM(CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND dateAdd(hour,-1, getdate()) > DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date])  THEN 1 ELSE 0 END)) + ' Opportunitie(s) that are about to expire','/Oppertunities/Report',
SUM(CASE WHEN isnull(L.TimeToExpiry,0) <> 0 AND dateAdd(hour,-1, getdate()) > DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date])  THEN 1 ELSE 0 END) as [OpportunitiesExpiring],0
FROM Opportunities O
LEFT JOIN (SELECT OppertunityID,  max(LogID) as [LogID]  FROM OppertunityStatusLog GROUP BY OppertunityID) OSM
ON O.OpportunityID = OSM.OppertunityID
LEFT JOIN (SELECT LogID, StatusID, [DateChanged] as [Date] FROM OppertunityStatusLog) OS
ON OSM.LogID= OS.LogID
LEFT JOIN (SELECT * FROM Lookup where Class = 'Sales Oppertunity') L
ON OS.StatusID = L.LookupID
WHERE  O.SalesConsID = @UserID   
END


/********************************************************************************************
ACTION MESSAGES
********************************************************************************************/
IF @IsAction = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
SELECT 
'ACTION','You have ' + Convert(varchar,SUM(CASE WHEN  isnull(L.TimeToExpiry,0) <> 0 AND dateAdd(hour,1, getdate()) > DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date])   THEN 1 ELSE 0 END)) + ' Action(s) that are about to expire','/MiCRM/ManageActions',
SUM(CASE WHEN  isnull(L.TimeToExpiry,0) <> 0 AND dateAdd(hour,1, getdate()) > DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date])   THEN 1 ELSE 0 END) as [ActionExpiring],0,1
FROM Activity A
LEFT JOIN (SELECT ActivityID,  max(ActivityOutcomeLogID) as [ActivityOutcomeLogID]  FROM ActivityOutcomeLog GROUP BY ActivityID) AOLM
ON A.ActivityID = AOLM.ActivityID
LEFT JOIN (SELECT ActivityOutcomeLogID, NewOutcomeID as [StatusID], [DateChanged] as [Date] FROM ActivityOutcomeLog) AOL
ON AOLM.ActivityOutcomeLogID= AOL.ActivityOutcomeLogID
LEFT JOIN (SELECT * FROM Lookup where Class = 'ActOutcome') L
ON AOL.StatusID = L.LookupID
LEFT JOIN (SELECT * FROM  ActivityAssignee WHERE AssigneeID = @UserID ) AA
ON A.ActivityID = AA.ActivityID
WHERE isnull(A.isComplete,0) = 0
AND  AA.AssigneeID is not null


INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])
Select 
	'ACTION TASK',
	'You have ' + CONVERT(varchar,COUNT(*)) + ' Task(s) assigned to you',
	'/MiCRM/ManageActions',
	COUNT(1),
	0,
	1
From ActionTask T
Left Join (Select * From Lookup where Class = 'ActionTaskStatus') L
ON T.Status = L.LookupID 
Where T.AssignedTo = @UserID
AND L.Value NOT LIKE '%Complete%'

END

/********************************************************************************************
QUOTE MESSAGES
********************************************************************************************/
IF @IsQuote = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'QUOTES','You have ' + CONVERT(varchar,Count(CEM.DocID)) + ' Quote(s) that are about to expire','/MiQuote/Manage',
SUM(CASE WHEN  dateAdd(hour,1, getdate()) <= CEM.EndDate THEN 1 ELSE 0 END) as [QuoteExpiring],0
FROM COST_ESTIMATE_MASTER CEM
WHERE  CEM.SalesRepID = @UserID
	AND DocStatus Not in ('Accepted', 'Rejected', 'Expired')
	AND DATEADD(Day,-5,CEM.EndDate) <= GetDate()
	AND CEM.EndDate !< GetDate()
END

/********************************************************************************************
NOTICE BOARD MESSAGES
********************************************************************************************/
IF @IsNote = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'NOTES','You have ' + Convert(varchar,Count(NB.NoticeID)) + ' unread Message(s)','/NoticeBoard/Notes',
Count(NB.NoticeID) as [UnreadNoticeBoards] ,0     
FROM NoticeBoard NB
LEFT JOIN (SELECT * FROM BusinessUnitNote WHERE JobDepartmentID IN (SELECT JobDepartment FROM Staff WHERE StaffID = @StaffID )) BUN
ON NB.NoticeID = BUN.NoticeID AND NB.MessageType = 'Business Unit'
LEFT JOIN (SELECT * FROM ReadNote WHERE UserID = @UserID ) RN 
ON NB.NoticeID = RN.NoticeID 
LEFT JOIN (SELECT * FROM NoticeStaff WHERE StaffID = @StaffID )  NS
ON NB.NoticeID = NS.NoticeID AND NB.MessageType = 'Staff'
LEFT JOIN (SELECT * FROM NoticeDivision WHERE DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserID )) DN
ON NB.NoticeID = DN.NoteID AND NB.MessageType = 'Division'
WHERE RN.UserID is null
AND    (
(NB.MessageType = 'Business Unit' AND BUN.JobDepartmentID is not null)
OR
(NB.MessageType = 'Staff' AND NS.StaffID is not null)
)
END

/********************************************************************************************
STAFF REVIEW MESSAGES
********************************************************************************************/

IF @IsReview = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'REVIEW','You have ' + convert(varchar,Count(RR.ReviewerID)) + ' Review(s) to complete','/MiReview/Manage',
Count(RR.ReviewerID) as [Reviews],0
FROM ReviewReviewer RR
LEFT JOIN (SELECT ReviewMainID,Startdate FROM Review) R
ON RR.ReviewID = R.ReviewMainID
LEFT JOIN (SELECT * FROM ReviewStatus) RSS
ON RR.ReviewID = RSS.ReviewID  AND RR.StaffID = RSS.StaffID
WHERE isnull(RSS.[Status],'') <> 'Complete'
AND RR.ReviewerID = @StaffID
AND R.StartDate <= GETDATE()
END

/********************************************************************************************
PROJECT MESSAGES
********************************************************************************************/
IF @IsProject = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])

SELECT 'PROJECTS','You have ' + convert(varchar,count(P.ProjectID)) +  ' assigned Project(s)','/MiProject/Manage',
count(P.ProjectID)  as [ActiveProjects],0
FROM Projects P 
LEFT JOIN (SELECT * FROM ProjectManagers WHERE StaffID = @StaffID) PM 
ON P.ProjectID = PM.ProjectID 
WHERE PM.StaffID is not null
AND isnull(P.IsComplete,0) = 0
END

/********************************************************************************************
STAFF BOOKING MESSAGES
********************************************************************************************/
IF @IsStaffBooking = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])

SELECT 'STAFFBOOKING','You have added in ' + convert(varchar,count(SC.StaffCalendarID)) +  ' bookings','/Staff/ManageStaffBookings',
count(SC.StaffCalendarID) as [Added Bookings],0
FROM StaffCalendar SC
JOIN StaffBookingDate SBD on SC.StaffCalendarID = SBD.StaffCalendarID
WHERE SBD.Date >= GETDATE()
AND SBD.StaffID=@StaffID
group by SC.StaffCalendarID
END

/********************************************************************************************
ACTIVITY REPORT MESSAGES
********************************************************************************************/
IF @IsCRM = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[SubType],[TempID])

SELECT 'APPOINTMENT','You have ' + convert(varchar,Count(AppointmentID))  + ' assigned Appointment(s)','/MICRM/ActivityReport',
Count(AppointmentID) as [Appointments],0,'Appointments',1
FROM Appointment A
WHERE ForUserID = @UserID AND isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0
AND Cast(A.[Date] as date) = cast(getdate() as date)

UNION ALL

SELECT 'APPOINTMENT','You have ' + convert(varchar,Count(AppointmentID))  + ' assigned Appointment(s) that is overdue','/MICRM/ActivityReport',
Count(AppointmentID) as [Appointments],1,'Appointments',2
FROM Appointment A
WHERE ForUserID = @UserID AND isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0
AND Cast(A.[Date] as date) < cast(getdate() as date)

UNION ALL

SELECT 'CALLLOG','You have ' + convert(varchar,count(CallLogID)) + ' assigned Call Log(s) that is overdue','/MICRM/ActivityReport',
count(CallLogID) as [CallLogs],1,'CallLogs',1
FROM CallLog CL 
WHERE UserID = @UserID 
AND isnull(CL.IsComplete,0) = 0
AND CAST(CL.[Date] as Date) < CAST(GETDATE() AS date)

UNION ALL

SELECT 'CALLLOG','You have ' + convert(varchar,count(CallLogID)) + ' assigned Call Log(s)','/MICRM/ActivityReport',
count(CallLogID) as [CallLogs],0,'CallLogs',2
FROM CallLog CL 
WHERE UserID = @UserID 
AND isnull(CL.IsComplete,0) = 0
AND CAST(CL.ReminderDate as Date) = CAST(GETDATE() as DATE)

UNION ALL

SELECT
'ACTION','You have ' + convert(varchar,Count(A.ActivityID) ) + ' assigned Action(s)','/MICRM/ActivityReport',
Count(A.ActivityID) as [Actions],0,'Actions',2
FROM Activity A
LEFT JOIN (SELECT * FROM ActivityAssignee ) AA
ON A.ActivityID = AA.ActivityID
WHERE isnull(A.IsComplete,0) = 0
AND AA.AssigneeID = @UserID 
END

/********************************************************************************************
PAYROLL MESSAGES
********************************************************************************************/
IF @IsPayroll = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])

SELECT 'PAY','You have ' + CONVERT(VARCHAR,COUNT(AP.DocID)) + ' new Payslip','/MiPay/MiPay',
count(AP.DocID)  as [ActivePayslips],0
FROM AccPayroll AP
WHERE AP.StaffID = @StaffID
              AND DATEDIFF(DAY,AP.DatePaid, GETDATE()) > 0
              AND DATEDIFF(DAY,AP.DatePaid, GETDATE()) < 20
              AND DAY(GETDATE()) < 10
END

/********************************************************************************************
Ticket Messages
********************************************************************************************/
IF @IsTicket = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])

SELECT 'TICKETS','You have ' + CONVERT(VARCHAR,COUNT(T.TicketID)) + ' new Tickets','/TicketReport/Home',
count(T.ticketID)  as [Tickets],0,1
FROM Tickets T
WHERE T.userID = @StaffID
              AND ISNULL(isComplete,0) = 0    
  AND ISNULL(T.IsMiTask,0) = 0  
END


/********************************************************************************************
Ticket Changed Messages
********************************************************************************************/
IF @IsTicket = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])

SELECT 'TICKETS','You have ' + CONVERT(VARCHAR,COUNT(T.TicketID)) + ' Tickets that has been changed','/TicketReport/Home',
count(T.ticketID)  as [Tickets],0,2
FROM Tickets T
Left Join Staff S
ON T.UserID = S.StaffID
Left Join USers U
ON U.StaffID = S.StaffID
WHERE T.userID = @StaffID
    AND ISNULL(isComplete,0) = 0    
AND ISNULL(T.IsMiTask,0) = 0  
AND T.LastModifiedBy <> U.UserID
END


/********************************************************************************************
Ticket Copied in on Messages
********************************************************************************************/
IF @IsTicket = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[TempID])

SELECT 'TICKETS','You have ' + CONVERT(VARCHAR,COUNT(T.TicketID)) + ' You have been copied in on','/TicketReport/Home',
count(T.ticketID)  as [Tickets],0,3
FROM Tickets T
Left Join TicketReportAssignee TA
ON T.TicketID = TA.TicketID
Left Join Staff S
ON TA.AssigneeID = S.StaffID
Left Join USers U
ON U.StaffID = S.StaffID
WHERE S.StaffID = @StaffID
    AND ISNULL(isComplete,0) = 0    
AND ISNULL(T.IsMiTask,0) = 0  
END

/********************************************************************************************
Task Messages
********************************************************************************************/
IF @IsTask = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])

SELECT 'TASKS','You have ' + CONVERT(VARCHAR,COUNT(T.TicketID)) + ' new Task(s)','MiTasks/Tasks',
count(T.ticketID)  as [Tickets],0
FROM Tickets T
Left Join TicketAssignee TA
       ON T.ticketID = TA.TicketID
Left Join Lookup L
       ON T.tStatus = L.LookupID
WHERE TA.AssigneeID = @USERID
              AND ISNULL(isComplete,0) = 0    
			  AND T.IsMiTask = 1  
END


/********************************************************************************************
JOB MESSAGES
********************************************************************************************/
--Jobs Count By Technician
IF @IsJob = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[SubType])

SELECT 'Jobs','You are assigned to ' + convert(varchar,count(P.ProjectID)) +  ' Job(s) as technician','/JobReport/Report',
count(P.ProjectID)  as [ActiveProjects],0,1
FROM Projects P 
LEFT JOIN (SELECT * FROM JobTechnician WHERE StaffID = @StaffID and IsTechnician=1) PM 
ON P.ProjectID = PM.ProjectID 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join Lookup L
ON P.ProjectStateID = L.LookupID 
Left Join Users u
ON PM.StaffID = u.StaffID
Left Join (select DivisionID from UserDivisions where UserID=@userID and DivisionID is not null) ud
ON ud.DivisionID = p.DivID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobType' and LookupID is not null) jt
ON jt.LookupID = p.ProjectTypeID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobStatus' and LookupID is not null) js
ON js.LookupID = p.ProjectStateID 
WHERE PM.StaffID is not null
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND P.isJob = 1
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
and (@IsAdmin=1 or (ud.DivisionID is not null and jt.LookupID is not null and js.LookupID is not null))
END

--Jobs Count By Manager
IF @IsJob = 1 
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[SubType])
SELECT 'Jobs','You have ' + convert(varchar,count(P.ProjectID)) +  ' assigned Job(s)','/JobReport/Report',
count(P.ProjectID)  as [JobsAssigned],0,2
FROM Projects P 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join (SElect * From Lookup where Class = 'ProjectState') L
ON P.ProjectStateID = L.LookupID
Left Join Users u
ON P.ProjectManagerID = u.StaffID 
Left Join (select DivisionID from UserDivisions where UserID=@userID and DivisionID is not null) ud
ON ud.DivisionID = p.DivID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobType' and LookupID is not null) jt
ON jt.LookupID = p.ProjectTypeID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobStatus' and LookupID is not null) js
ON js.LookupID = p.ProjectStateID 
WHERE P.ProjectManagerID is not null
AND P.ProjectManagerID = @StaffID
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND P.isJob = 1
and (@IsAdmin=1 or (ud.DivisionID is not null and jt.LookupID is not null and js.LookupID is not null))
END

--Overdue Jobs
IF @IsJob = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'Jobs','You have ' + convert(varchar,count(P.ProjectID)) +  ' Overdue Job(s)','/JobReport/Report',
count(P.ProjectID)  as [JobsAssigned],1
FROM Projects P 
Left Join Entity E
ON P.EntityID = E.EntityID
Left Join (SElect * From Lookup where Class = 'ProjectState') L
ON P.ProjectStateID = L.LookupID
Left Join Users u
ON P.ProjectManagerID = u.StaffID 
Left Join (select DivisionID from UserDivisions where UserID=@userID and DivisionID is not null) ud
ON ud.DivisionID = p.DivID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobType' and LookupID is not null) jt
ON jt.LookupID = p.ProjectTypeID 
Left Join (select LookupID from ClientUserConfig where UserID=@userID and Type='JobStatus' and LookupID is not null) js
ON js.LookupID = p.ProjectStateID 
WHERE P.CustomerDueDate < GetDate()
AND P.ProjectManagerID = @StaffID
AND isnull(P.IsComplete,0) = 0 AND isnull(P.IsCanceled,0) = 0
AND L.Value NOT LIKE '%Complete%'
AND L.Value NOT LIKE '%Cancel%'
and (@IsAdmin=1 or (ud.DivisionID is not null and jt.LookupID is not null and js.LookupID is not null))
END

--Overdue Jobs
IF @IsOnboard = 1 and @EnableOnboardCustomerProject = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue])
SELECT 'STAFF ON BOARDING','You have ' + convert(varchar,count(ps.ID)) +  ' submitted job positions','/Staff/Onboard',
count(ps.ID)  as [JobsAssigned],1
from PreAssessmentStatus ps
join StaffDetails s on ps.StaffID = s.StaffDetailsID
join StaffOnboardPositions sop 
on ps.OnboardPositionID=sop.OnboardPositionID
join OnboardJobDeparment ojd 
on sop.DepartmentID=ojd.OnboardJobDepID
join OnboardSiteManager osm
on ojd.OnboardJobDepID = osm.DepartmentID
where ps.OnboardPositionID is not null
and osm.StaffID=@StaffID
--FROM Projects P 
--Left Join (SElect * From Lookup where Class = 'ProjectState') L
--ON P.ProjectStateID = L.LookupID
--WHERE P.CustomerDueDate < GetDate()
--AND P.ProjectManagerID = @StaffID
--AND isnull(P.IsComplete,0) = 0
--AND L.Value NOT LIKE '%Complete%'
--AND L.Value NOT LIKE '%Cancel%'
END
/********************************************************************************************
PERFORMANCE MANAGEMENT MESSAGES
********************************************************************************************/
IF @IsPerformanceManagement = 1
BEGIN
INSERT INTO @Notifications  ([MessageType],[Message],[URL],[ListCount],[IsOverdue],[SubType],[TempID])

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' pending performance contract needs to be submitted','/MiReview/PerformanceManagement',
Count(A.ID) as [PendingContracts],0,'P',1
FROM PerformanceMgmtComplete A
WHERE A.UserId = @UserID AND A.Action = 'P' AND Section = 1

UNION ALL

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' pending interim contract needs to be submitted','/MiReview/PerformanceManagement',
Count(A.ID) as [PendingContracts],0,'P',2
FROM PerformanceMgmtComplete A
WHERE A.UserId = @UserID AND A.Action = 'P' AND Section = 2

UNION ALL

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' pending final contract needs to be submitted','/MiReview/PerformanceManagement',
Count(A.ID) as [PendingContracts],0,'P',3
FROM PerformanceMgmtComplete A
WHERE A.UserId = @UserID AND A.Action = 'P' AND Section = 3

UNION ALL

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' submitted performance contract needs to be completed','/MiReview/PerformanceManagement',
Count(A.ID) as [SubmittedContract],0,'S',1
FROM PerformanceMgmtComplete A
join PerformanceMgmtTeam pmt on A.UserId = pmt.UserID
WHERE A.Action = 'S' AND ISNULL(pmt.ModuleType,1) = 1
AND pmt.ProviderUserID = @UserID AND A.Section = 1

UNION ALL

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' submitted interim contract needs to be completed','/MiReview/PerformanceManagement',
Count(A.ID) as [SubmittedContract],0,'S',2
FROM PerformanceMgmtComplete A
join PerformanceMgmtTeam pmt on A.UserId = pmt.UserID
WHERE A.Action = 'S' AND ISNULL(pmt.ModuleType,1) = 1
AND pmt.ProviderUserID = @UserID AND A.Section = 2

UNION ALL

SELECT 'PERFORMANCE','You have ' + convert(varchar,Count(A.ID))  + ' submitted final contract needs to be completed','/MiReview/PerformanceManagement',
Count(A.ID) as [SubmittedContract],0,'S',3
FROM PerformanceMgmtComplete A
join PerformanceMgmtTeam pmt on A.UserId = pmt.UserID
WHERE A.Action = 'S' AND ISNULL(pmt.ModuleType,1) = 1
AND pmt.ProviderUserID = @UserID AND A.Section = 3
END


SELECT [MessageType], [Message], [URL],[IsOverdue],[SubType],[TempID],[ListCount] FROM @Notifications WHERE Isnull(Listcount,0) > 0
GO