SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Timeline_For_Sales_Report]
(
@LeadIDs nvarchar(max),
@IsDeal bit
)
AS
SET NOCOUNT ON
Begin
Select   OuterQ.* from (
SELECT DISTINCT
                         TOP (100) PERCENT A_1.[key], A_1.DivID, LD.Value AS Division,  A_1.DateCreated  as DateCreated , A_1.Type, A_1.SubType, A_1.Description, A_1.Subject, CASE WHEN A_1.AssignedTo < 0 THEN CONVERT(varchar, abs(A_1.AssignedTo))
                         + ' Assignees' ELSE U_1.Assignee END AS Assignee, A_1.Date AS [NextDate], CONVERT(varchar, A_1.Date, 103) AS Next_Date, A_1.Status, isnull(A_1.[Created By],'') as Created_By, A_1.EntityID, A_1.EntityContactID, CONVERT(varchar, A_1.EntityContactIDStr) AS EntityContactIDStr, A_1.Perc, A_1.ID, A_1.StartDate,
                         A_1.EndDate, A_1.AssignedTo, LeadName, DealName, CONVERT(int, A_1.CreatedBy) as CreatedBy, U_1.JobDepartment,
U_1.StaffPicture as StaffImage,
U_1.Firstname,
U_1.Surname,
'' as ContIDStr,
A_1.LeadID
FROM            
(
SELECT        
CONVERT(varchar, A.ActivityID) + '##Action' AS [key], A.AddedByID AS CreatedBy, A.EntityID, A.EntityContactID, '' AS EntityContactIDStr, 'Action' AS Type, L.Value AS SubType, A.UserID AS AssignedTo,
                                                    A.Comments AS Description, '' AS Subject, A.DateAdded AS DateCreated, A.DateAction AS Date, LO.Value AS Status, A.DivID, U.FirstName + ' ' + U.Surname AS [Created By], A.AssessmentID,
                                                    (CASE WHEN (select [Value] from Lookup where Class = 'ActOutcome' and LookupID = A.ActivityOutcomeID) like '%complete%' THEN '100' ELSE '0' END) AS Perc, A.ActivityID AS ID, A.DateAction AS StartDate, A.DateNextAction AS EndDate
,'' as LeadName,'' as DealName,
CASE WHEN @IsDeal = 1 THEN A.DealID ELSE A.LeadID END as LeadID
                          FROM            dbo.Activity AS A LEFT OUTER JOIN
                                                    dbo.Lookup AS L ON A.ActivityTypeID = L.LookupID LEFT OUTER JOIN
                                                    dbo.Lookup AS LO ON A.ActivityOutcomeID = LO.LookupID LEFT OUTER JOIN
                                                        (SELECT        UserID, FirstName, Surname
                                                          FROM            dbo.Users) AS U ON U.UserID = A.AddedByID
WHERE 
((@IsDeal = 0 AND CharIndex(',' + convert(varchar,A.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 1 AND CharIndex(',' + convert(varchar,A.DealID ) +',' ,  ',' + @LeadIDs + ',') > 0))

  UNION ALL
                          
  SELECT  
  CONVERT(varchar, CL.CallLogID) + '##' + CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'AdvancedCall' END AS [key],
  CL.CallCreatorID,
  EC.EntityID,
  CL.EntityContactID,
  '' AS EntityContactIDStr,
  CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'Advanced Call' END AS Expr1,
  L.Value,
  CL.UserID,
  CL.CallDescription,
  CL.CallSubject AS Subject,
  CL.ReminderDate as DateCreated,
  CL.ApptDate as Date,
  (CASE WHEN CL.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END) AS Expr3,
  CL.DivID,
  U_6.FirstName + ' ' + U_6.Surname AS [Created BY],
  CL.AssessmentID,
  (CASE WHEN CL.isComplete = 1 THEN '100' ELSE '0' END) AS Perc,
  CL.CallLogID AS ID,
  CL.ReminderDate AS StartDate,
  CL.ReminderDate AS EndDate,
  '' as LeadName,
  '' as DealName,
  CASE WHEN @IsDeal = 1 THEN CL.DealID ELSE CL.LeadID END as LeadID
  FROM CallLog CL
  LEFT OUTER JOIN (SELECT        EntityContactID, EntityID
                                                         FROM            dbo.EntityContact) AS EC ON CL.EntityContactID = EC.EntityContactID
  LEFT OUTER JOIN dbo.Lookup AS L ON CL.CallTypeID = L.LookupID
  LEFT OUTER JOIN dbo.Lookup AS LO ON CL.BusResID = LO.LookupID
  LEFT OUTER JOIN (SELECT UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_8) AS U_6 ON U_6.UserID = CL.CallCreatorID
  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Calllog')  AS tl on CL.CallLogID = tl.NewDocID
  WHERE
  ((@IsDeal = 0 AND CharIndex(',' + convert(varchar,CL.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 1 AND CharIndex(',' + convert(varchar,CL.DealID ) +',' ,  ',' + @LeadIDs + ',') > 0))
                          
  UNION ALL
                          
  SELECT        CONVERT(varchar, A.AppointmentID) + '##Appointment' AS [key], A.CreateUserID, ISNULL(A.EntityID, 0) AS Expr4
-- ISNULL(apc.EntityContactID, 0) AS 'EntityContactID',
, null AS EntityContactID
, STUFF((
SELECT DISTINCT ',' + enc.FirstName + ' ' + enc.Surname
FROM dbo.AppointmentContacts md
left join dbo.EntityContact enc on enc.EntityContactID = md.EntityContactID
WHERE md.apptID = A.AppointmentID
FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS 'EntityContactIDStr'
,'Appointment' AS Expr1,
                                                   CONVERT(nvarchar, L.Value) AS Expr5, CONVERT(nvarchar, A.ForUserID) AS Asignee, A.Notes, A.Subject, A.Date as DateCreated, A.Date,
   (CASE WHEN A.Cancelled = 1 THEN 'CANCELLED'
WHEN A.NotHeld = 1 THEN 'NOTHELD'
WHEN [EndDate] < getdate() THEN 'COMPLETED'
ELSE 'OPEN' END) AS Expr3, CONVERT(nvarchar, U_5.DefaultdivisionID) AS Expr6,
                                                  UN.FirstName + ' ' + UN.Surname AS [Created By], (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END)  AS Expr7, (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END) AS Perc, A.AppointmentID AS ID, A.Date AS StartDate, A.EndDate
  ,'' as LeadName,'' as DealName,
  CASE WHEN @IsDeal = 1 THEN A.DealID ELSE A.LeadID END as LeadID
                          FROM   Appointment A
  LEFT OUTER JOIN dbo.Lookup AS L ON A.ClientRelID = L.LookupID
  LEFT OUTER JOIN (SELECT        UserID, DefaultdivisionID
                                                         FROM            dbo.Users AS Users_7) AS U_5 ON A.ForUserID = U_5.UserID
  -- LEFT OUTER JOIN (SELECT EntityContactID, apptID FROM dbo.AppointmentContacts) AS apc ON apc.apptID = A.AppointmentID
  LEFT OUTER JOIN (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_6) AS UN ON UN.UserID = A.CreateUserID
  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Appointment')  AS tl on A.AppointmentID = tl.NewDocID
  WHERE ((@IsDeal = 0 AND CharIndex(',' + convert(varchar,A.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 1 AND CharIndex(',' + convert(varchar,A.DealID ) +',' ,  ',' + @LeadIDs + ',') > 0))

  UNION ALL
                          
  SELECT        CONVERT(varchar, N.NoteID) + '##Note' AS [key], N.createbyid, N.EntityID, ISNULL(N.EntityContactID, 0) AS EntitiyContactID, '' AS EntityContactIDStr, 'Note' AS Expr1, L_1_1.Lookup, U_3_1.UserID, N.Description,
                                                   N.Subject AS Expr2,N.Date as DateCreated, N.Date AS Expr4,
     (CASE WHEN N.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END)
    AS Expr5, N.DivID, U_3_1.FirstName + ' ' + U_3_1.Surname AS [Created By], ISNULL(N.AssessmentID, 0)
                                                   AS 'AssessmentID', (CASE WHEN N.isComplete = 1 THEN '100' ELSE '0' END) AS Perc,
  
    N.NoteID AS ID, N.Date AS StartDate, N.Date AS EndDate
   ,'' as LeadName,'' as DealName,
   CASE WHEN @IsDeal = 1 THEN N.DealID ELSE N.LeadID END as LeadID
                          FROM            dbo.Notes AS N
  LEFT OUTER JOIN (SELECT        UserID, FirstName, Surname
                                                         FROM            dbo.Users AS Users_4) AS U_3_1 ON U_3_1.UserID = N.createbyid
  LEFT OUTER JOIN (SELECT        LookupID, Value AS Lookup
                                                         FROM            dbo.Lookup AS Lookup_1) AS L_1_1 ON L_1_1.LookupID = N.NoteTypeID
  WHERE ((@IsDeal = 0 AND CharIndex(',' + convert(varchar,N.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 1 AND CharIndex(',' + convert(varchar,N.DealID ) +',' ,  ',' + @LeadIDs + ',') > 0))


UNION ALL

select CONVERT(varchar, l.LeadStatusLogID) + '##StatusLog' AS [key], l.UserID, l.EntityID, null as EntityContactID, '' AS EntityContactIDStr, 'StatusLog' AS Expr1,
null as Looup, u.UserID as CreatedBy, isnull(l.StatusDescription,'-') + (CASE WHEN l.SalesBoardFrom IS NULL THEN '' ELSE ' (' + l.SalesBoardFrom + ')' END) + ' => ' + l.CurrentStatus  + (CASE WHEN l.SalesBoardTo IS NULL THEN '' ELSE ' (' + l.SalesBoardTo + ')' END) AS Description, '' AS Subject, l.Date as DateCreated, l.Date as Expr4
,  isnull(l.StatusDescription,'-') + ' => ' + l.CurrentStatus AS Expr6, null as DivID, U.FirstName + ' ' + U.Surname AS  Created_By, l.UserID as AssignedTo, 0 AS Perc
, CONVERT(int, l.LeadStatusLogID) AS ID
, l.Date AS StartDate
, l.Date AS EndDate
, '' as LeadName
, '' as DealName,
l.LeadID
from LeadStatusLog l
Left Join Users u on l.UserID = u.UserID
left join Staff s on u.StaffID = s.StaffID
WHERE CharIndex(',' + convert(varchar,l.LeadID ) +',' ,  ',' + @LeadIDs + ',') > 0

UNION ALL

select CONVERT(varchar,e.EmailSentLogID) + '##EmailLog' AS [key], usr.UserID,e.EntityID,null,'' as EntityContactIDStr,'EmailLog' as Type,'' as SubType , e.SentByUserID AS AssignedTo,e.EmailTo as Description,e.EmailSubject as Subject,e.DateSent as DateCreated,e.DateSent AS Date,
e.EmailFrom as Status,null as DivID, usr.FirstName + ' ' + usr.Surname AS [Created By], null as AssessmentID,
                         0 AS Perc, e.EmailSentLogID AS ID,e.DateSent AS StartDate, e.DateSent AS EndDate
,null as LeadName,null as DealName,
e.DocID as LeadID
from EmailSentLog e
join Users usr on usr.UserID= e.SentByUserID
WHERE
(@IsDeal = 1 AND e.ModuleName = 'Deals' AND CharIndex(',' + convert(varchar,e.DocID) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 0 AND e.ModuleName = 'Leads' AND CharIndex(',' + convert(varchar,e.DocID) +',' ,  ',' + @LeadIDs + ',') > 0) 

UNION ALL

select CONVERT(varchar,s.SMSLogID) + '##SMSLog' AS [key], usr.UserID,null,null,'' as EntityContactIDStr,'SMSLog' as Type,'' as SubType , s.SMSUserID AS AssignedTo,S.SMSNumber as Description,s.SMSMsg as Subject,s.SMSTime as DateCreated,s.SMSTime AS Date,
'' as Status,null as DivID, usr.FirstName + ' ' + usr.Surname AS [Created By], null as AssessmentID,
                         0 AS Perc, s.SMSLogID AS ID,s.SMSTime AS StartDate, s.SMSTime AS EndDate
,null as LeadName,null as DealName,
s.DocID as LeadID
from SMSLog s
join Users usr on usr.UserID= s.SMSUserID
WHERE
(@IsDeal = 1 AND  s.Module = 'Deals' AND CharIndex(',' + convert(varchar,s.DocID) +',' ,  ',' + @LeadIDs + ',') > 0) OR
(@IsDeal = 0 AND  s.Module = 'Leads' AND CharIndex(',' + convert(varchar,s.DocID) +',' ,  ',' + @LeadIDs + ',') > 0)

) AS A_1
LEFT OUTER JOIN dbo.Lookup AS LD ON A_1.DivID = LD.LookupID
LEFT OUTER JOIN (SELECT  UserID, ISNULL(Users_1.FirstName, '') + ' ' + ISNULL(Users_1.Surname, '') AS Assignee,Users_1.Firstname, Users_1.Surname,Users_1.StaffID, Staffs_1.JobDepartment, Staffs_1.StaffPicture
FROM dbo.Users  AS Users_1 JOIN dbo.Staff  AS Staffs_1 on  Users_1.StaffID = Staffs_1.StaffID) AS U_1 ON A_1.AssignedTo = U_1.UserID
Order by A_1.DateCreated Desc
) AS OuterQ

End

SET NOCOUNT OFF
GO