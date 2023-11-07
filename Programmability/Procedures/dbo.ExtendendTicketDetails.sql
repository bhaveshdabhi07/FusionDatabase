SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[ExtendendTicketDetails](@TicketID int)
as

DECLARE @TicketData Table
(
TicketID int,
EntityID int,
EntityName varchar(500),
Hours decimal(18,2),
TypeID int,
SubTypeID int,
DivID int,
timeCaptured datetime,
timeReminder datetime,
EntityContactID int,
ContactName varchar(500),
TicketType int,
TicketTypeString varchar(500),
TicketStatusString varchar(500),
CurrentStatus int,
Severity int,
Assignto varchar(MAX),
Reference varchar(500),
tMessage varchar(MAX),
ticketMachineID int,
ProblemType varchar(MAX),
ProblemSubType int,
Signature varchar(MAX),
Subject varchar(500),
ChargesTotal float,
UserID int)
INSERT INTO @TicketData
SELECT 
T.ticketID,
T.EntityID,
E.Company,
T.Durations,
T.EntityTypeID,
T.EntitySubtypeID,
T.DivID,
T.DateCaptured,
T.ReminderDateTime,
TC.EntityContactID,
ec.FirstName +' '+ec.Surname,
Convert(int,ISNULL(T.TicketType,0)),
L.Value,
LS.Value,
T.tStatus,
T.SeverityID,
STUFF((SELECT ',' + cast(t1.AssigneeID as varchar(200))
FROM TicketReportAssignee t1
join Staff t2
on t1.AssigneeID =t2.StaffID
where t1.TicketID = T.ticketID
order by t2.Firstname,t2.Surname
FOR XML PATH ('')), 1, 1, '') as Assignto,
T.Reference,
T.tMessage,
tm.MachineID,
T.ProbType as ProblemType,
T.ProbSubType as ProblemSubType,
CONVERT(VARCHAR(MAX), CONVERT(VARBINARY(MAX), T.Signature), 2),
T.tSubj,
0,
stf.StaffID as UserID
FROM Tickets T
LEFT JOIN Entity E
ON T.EntityID = E.EntityID
LEFT JOIN TicketContacts TC
ON T.ticketID = TC.TicketID
Left JOIN EntityContact ec
on TC.EntityContactID = ec.EntityContactID
LEFT JOIN Lookup L
ON Convert(int,ISNULL(T.TicketType,0)) = L.LookupID
LEFT JOIN Lookup LS
ON T.tStatus = L.LookupID
left join Users assn
on T.userID = assn.UserID
left join Staff stf
on assn.StaffID = stf.StaffID
LEFT JOIN TicketMachine tm
ON T.ticketID = tm.TicketID
WHERE T.TicketID = @TicketID

DECLARE @History Table(
DateCreated datetime,
AddedBy varchar(500),
Hours decimal(18,2),
Comments varchar(max),
Project varchar(500),
WorkCode varchar(500),
DBSign image)
INSERT INTO @History
SELECT 
T.TimesheetDate,
U.FirstName + ' ' + U.Surname,
T.HoursDone,
T.ProjectStatus,
P.ProjectName,
M.ModuleName,
ts.Signature
FROM Timesheet T
LEFT JOIN DevAppointment DA
ON T.DevApptID = DA.DevApptID
LEFT JOIN TicketSignOff ts
ON T.TimesheetID = ts.TimesheetID
LEFT JOIN Users U
ON T.DeveloperID = U.UserID
LEFT JOIN Projects P
ON T.ProjectID = P.ProjectID
LEFT JOIN Modules M
ON T.ModuleID = M.ModuleID
WHERE DA.GeneralDescription = CONVERT(varchar(MAX), @TicketID)

DECLARE @Charges Table(
ID bigint,
CostCategory varchar(500),
BillingStatus varchar(500),
Qty float,
TotalCost float,
Description varchar(max))
Insert into @Charges
Select 
DocID,
StockCode,
BillingStatus,
Qty,
CostPriceEx,
Memo
from 
EXPENDITURE_MASTER  
where ISNUMERIC(SerialNumber) = 1 AND SerialNumber = CONVERT(varchar(100), @TicketID)

DECLARE @AssignedData Table(
TicketReportAssigneeID int, TicketID int,AssigneeID int)
Insert into @AssignedData
Select TicketReportAssigneeID,TicketID,AssigneeID
from 
TicketReportAssignee 
where TicketID = @TicketID


Select * from @TicketData as TicketDetails

Select * from @History as History

Select * from @Charges as Charges

Select * from @AssignedData as TicketReportAssigneeDomain
GO