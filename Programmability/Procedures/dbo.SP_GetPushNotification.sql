SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPushNotification]
(
@PrevDate datetime,
@Date datetime,
@NextDate datetime
)
as


--Created by         :      Bhavesh Dabhi
--Created date       :      2019/07/15
--Last modified by   :      Bhavesh Dabhi	
--Last modified      :      2024/10/16
--Comments		     :      made sql actually compile

--DECLARE @PrevDate as datetime  = '2023-01-11 09:38:38.297'
--DECLARE @Date as datetime  ='2023-01-11 09:43:38.297'
--DECLARE @NextDate as datetime  ='2023-01-11 09:48:38.297'

DECLARE @Notifications AS TABLE
(
Header varchar(max),
SubTitle varchar(max),
Content varchar(max),
Date datetime,
UserID int
)

DECLARE @PopMessages AS TABLE
(
Module varchar(max),
Page varchar(max),
Message varchar(max),
Label varchar(max)
)

INSERT INTO @PopMessages([Module],[Page],[Message],[Label])
SELECT Module,Page,Message,Label from OnlinePopupMessages where Module = 'PushNotification'


INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Leave' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{staffname}',ISNULL(U.FirstName,'') +' '+ISNULL(U.Surname,'')),
'{actualleavedays}', ISNULL(L.NoDaysTaken,'')),
'{comments}',ISNULL(L.Comments,'')),
'{leavedurationtype}',ISNULL(LP.LeavePeriod,'')),
'{leavefrom}', convert(varchar,ISNULL(L.StartDate,''),0)),
'{leaveto}', convert(varchar,ISNULL(L.EndDate,''),0)),
'{leavetype}',ISNULL(LT.LeaveType,'')),
'{totaldays}',ISNULL(convert(varchar,ISNULL(L.NoDaysTaken,0)),''))
 from @PopMessages where Page = 'Leave' AND Label = 'NEWLEAVEREQUEST'),
l.DateCreated,
Ap1.UserID
FROM Leave L
LEFT JOIN Users U
ON L.UserID = U.StaffID
LEFT join LeaveType LT
on L.LeaveTypeID = LT.LeaveTypeID
LEFT JOIN LeavePeriod LP
on L.PeriodTypeID = LP.LeavePeriodID
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap1
ON L.Appr1 = Ap1.StaffID
WHERE 
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND L.Appr1 is not null
AND (isnull(L.IsAppr1,0) = 0)
AND (L.DateCreated >= @PrevDate AND L.DateCreated < @Date)

UNION ALL

SELECT (select [Message] from @PopMessages where Page = 'Leave' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{staffname}',ISNULL(U.FirstName,'') +' '+ISNULL(U.Surname,'')),
'{actualleavedays}', ISNULL(L.NoDaysTaken,'')),
'{comments}',ISNULL(L.Comments,'')),
'{leavedurationtype}',ISNULL(LP.LeavePeriod,'')),
'{leavefrom}', convert(varchar,ISNULL(L.StartDate,''),0)),
'{leaveto}', convert(varchar,ISNULL(L.EndDate,''),0)),
'{leavetype}',ISNULL(LT.LeaveType,'')),
'{totaldays}',ISNULL(convert(varchar,ISNULL(L.NoDaysTaken,0)),''))
from @PopMessages where Page = 'Leave' AND Label = 'NEWLEAVEREQUEST'),
l.DateCreated,
Ap2.UserID
FROM Leave L
LEFT JOIN Users U
ON L.UserID = U.StaffID
LEFT join LeaveType LT
on L.LeaveTypeID = LT.LeaveTypeID
LEFT JOIN LeavePeriod LP
on L.PeriodTypeID = LP.LeavePeriodID
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap2
ON L.Appr2 = Ap2.StaffID
WHERE 
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND L.Appr2 is not null
AND (isnull(L.isAppr2,0) = 0)
AND (L.DateCreated >= @PrevDate AND L.DateCreated < @Date)

UNION ALL

SELECT (select [Message] from @PopMessages where Page = 'Leave' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{staffname}',ISNULL(U.FirstName,'') +' '+ISNULL(U.Surname,'')),
'{actualleavedays}', ISNULL(L.NoDaysTaken,'')),
'{comments}',ISNULL(L.Comments,'')),
'{leavedurationtype}',ISNULL(LP.LeavePeriod,'')),
'{leavefrom}', convert(varchar,ISNULL(L.StartDate,''),0)),
'{leaveto}', convert(varchar,ISNULL(L.EndDate,''),0)),
'{leavetype}',ISNULL(LT.LeaveType,'')),
'{totaldays}',ISNULL(convert(varchar,ISNULL(L.NoDaysTaken,0)),''))
 from @PopMessages where Page = 'Leave' AND Label = 'NEWLEAVEREQUEST'),
l.DateCreated,
Ap3.UserID
FROM Leave L
LEFT JOIN Users U
ON L.UserID = U.StaffID
LEFT join LeaveType LT
on L.LeaveTypeID = LT.LeaveTypeID
LEFT JOIN LeavePeriod LP
on L.PeriodTypeID = LP.LeavePeriodID
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap3
ON L.Appr3 = Ap3.StaffID
WHERE 
isnull(L.IsRejected,0) = 0 
AND isnull(L.IsGranted,0) = 0
AND L.Appr3 is not null
AND (isnull(L.isAppr3,0) = 0)
AND (L.DateCreated >= @PrevDate AND L.DateCreated < @Date)


/********************************************************************************************
EXPENSE CLAIM MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT (select [Message] from @PopMessages where Page = 'Claim' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{ActualClaimDate}',Convert(varchar,ISNULL(EM.ActualClaimDate,''),103)),
'{BillingStatus}', ISNULL(EM.BillingStatus,'')),
'{BusinessUnit}',ISNULL(EM.JobDepartmentName,'')),
'{Comments}',ISNULL(EM.Memo,'')),
'{Company}', ISNULL(EM.ClientName,'')),
'{CreatedDate}',Convert(varchar,ISNULL(EM.DateCreated,''),103)),
'{Description}',ISNULL(EM.StockDescription,'')),
'{Project}',ISNULL(EM.ProjectName,'')),
'{QTY}',ISNULL(convert(varchar,ISNULL(EM.Qty,0)),'')),
'{ROE}',ISNULL(convert(varchar,ISNULL(EM.ROE,0)),'')),
'{TotalCost}',ISNULL((ISNULL(EM.CostPriceEx,0) * ((100 + ISNULL(EM.Tax,0)) / 100)) * ISNULL(EM.Qty,0),'')),
'{UnitCost}',ISNULL(convert(varchar,ISNULL(EM.CostPriceEx,0)),''))
 from @PopMessages where Page = 'Claim' AND Label = 'NEWCLAIMREQUEST'),
EM.DateCreated,Ap1.UserID
FROM V_CLAIM_LIST EM
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap1
ON EM.Appr1 = Ap1.StaffID
WHERE DocType = 'Expense Claim' 
AND DocStatus = 'Pending'
AND EM.Appr1 is not null
AND (isnull(EM.isAppr1,0) = 0)
AND (EM.DateCreated >= @PrevDate AND EM.DateCreated < @Date)

UNION ALL

SELECT (select [Message] from @PopMessages where Page = 'Claim' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{ActualClaimDate}',Convert(varchar,ISNULL(EM.ActualClaimDate,''),103)),
'{BillingStatus}', ISNULL(EM.BillingStatus,'')),
'{BusinessUnit}',ISNULL(EM.JobDepartmentName,'')),
'{Comments}',ISNULL(EM.Memo,'')),
'{Company}', ISNULL(EM.ClientName,'')),
'{CreatedDate}',Convert(varchar,ISNULL(EM.DateCreated,''),103)),
'{Description}',ISNULL(EM.StockDescription,'')),
'{Project}',ISNULL(EM.ProjectName,'')),
'{QTY}',ISNULL(convert(varchar,ISNULL(EM.Qty,0)),'')),
'{ROE}',ISNULL(convert(varchar,ISNULL(EM.ROE,0)),'')),
'{TotalCost}',ISNULL((ISNULL(EM.CostPriceEx,0) * ((100 + ISNULL(EM.Tax,0)) / 100)) * ISNULL(EM.Qty,0),'')),
'{UnitCost}',ISNULL(convert(varchar,ISNULL(EM.CostPriceEx,0)),'')) 
from @PopMessages where Page = 'Claim' AND Label = 'NEWCLAIMREQUEST'),
EM.DateCreated,Ap2.UserID
FROM V_CLAIM_LIST EM
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap2
ON EM.Appr2 = Ap2.StaffID
WHERE DocType = 'Expense Claim' 
AND DocStatus = 'Pending'
AND EM.Appr2 is not null
AND (isnull(EM.isAppr2,0) = 0)
AND (EM.DateCreated >= @PrevDate AND EM.DateCreated < @Date)

UNION ALL

SELECT (select [Message] from @PopMessages where Page = 'Claim' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{ActualClaimDate}',Convert(varchar,ISNULL(EM.ActualClaimDate,''),103)),
'{BillingStatus}', ISNULL(EM.BillingStatus,'')),
'{BusinessUnit}',ISNULL(EM.JobDepartmentName,'')),
'{Comments}',ISNULL(EM.Memo,'')),
'{Company}', ISNULL(EM.ClientName,'')),
'{CreatedDate}',Convert(varchar,ISNULL(EM.DateCreated,''),103)),
'{Description}',ISNULL(EM.StockDescription,'')),
'{Project}',ISNULL(EM.ProjectName,'')),
'{QTY}',ISNULL(convert(varchar,ISNULL(EM.Qty,0)),'')),
'{ROE}',ISNULL(convert(varchar,ISNULL(EM.ROE,0)),'')),
'{TotalCost}',ISNULL((ISNULL(EM.CostPriceEx,0) * ((100 + ISNULL(EM.Tax,0)) / 100)) * ISNULL(EM.Qty,0) ,'')),
'{UnitCost}',ISNULL(convert(varchar,EM.CostPriceEx),''))
 from @PopMessages where Page = 'Claim' AND Label = 'NEWCLAIMREQUEST'),
EM.DateCreated,Ap3.UserID
FROM V_CLAIM_LIST EM
LEFT JOIN (SELECT UserID, StaffID FROM Users) Ap3
ON EM.Appr3 = Ap3.StaffID
WHERE DocType = 'Expense Claim' 
AND DocStatus = 'Pending'
AND EM.Appr3 is not null
AND (isnull(EM.isAppr3,0) = 0)
AND (EM.DateCreated >= @PrevDate AND EM.DateCreated < @Date)


/********************************************************************************************
LEADS AND DEALS MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Leads' AND Label = 'HEADER'), '',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message] COLLATE SQL_Latin1_General_CP1_CI_AS,'{Cell no}',ISNULL(EC.Phone1, ISNULL(e.Switchboard,''))),
'{Company Name}', ISNULL(e.Company,'')),
'{Contact name}',ISNULL(Ec.FirstName,'')+' '+ISNULL(Ec.Surname,'')),
'{Email}',ISNULL(Ec.Email,'')),
'{Job Title}', ISNULL(JD.Value,'')),
'{Lead From}', ISNULL(LF.Value,'')),
'{lead name}',ISNULL(LD.LeadName,'')),
'{Status}',ISNULL(L.Value,''))
 from @PopMessages where Page = 'Leads' AND Label = 'NEWLEAD'),
LD.DateCreated,U.UserID
FROM LeadDetails LD
JOIN Entity e on LD.EntityID = e.EntityID
LEFT JOIN Users U
ON LD.SalesConsID = U.StaffID
LEFT JOIN Lookup L
ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
WHERE isnull(LD.Converted,0) = 0
AND (isnull(L.Value ,'New') like '%new%' OR L.Value like '%open%')
AND  ISNULL(LD.isDeal,0) = 0
AND (LD.DateCreated >= @PrevDate AND LD.DateCreated < @Date)

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'Leads' AND Label = 'HEADER'), '',
(select
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message] COLLATE SQL_Latin1_General_CP1_CI_AS,'{Cell no}',ISNULL(EC.Phone1, ISNULL(e.Switchboard,''))),
'{Company Name}', ISNULL(e.Company,'')),
'{Contact name}',ISNULL(Ec.FirstName,'')+' '+ISNULL(Ec.Surname,'')),
'{Email}',ISNULL(Ec.Email,'')),
'{Job Title}', ISNULL(JD.Value,'')),
'{Lead From}', ISNULL(LF.Value,'')),
'{lead name}',ISNULL(LD.LeadName,'')),
'{Status}',ISNULL(L.Value,'')),
'{expiredate}',convert(varchar,DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]),0))

from @PopMessages where Page = 'Leads' AND Label = 'EXPIRELEAD'),
LD.DateCreated,
U.UserID
FROM LeadDetails LD
JOIN Entity e on LD.EntityID = e.EntityID
LEFT JOIN (SELECT LeadID,  max(LeadStatusLogID) as [LeadStatusLogID]  FROM LeadStatusLog GROUP BY LeadID) LSM
ON LD.LeadID = LSM.LeadID
LEFT JOIN (SELECT LeadStatusLogID, StatusID, [Date] FROM LeadStatusLog) LS
ON LSM.LeadStatusLogID= LS.LeadStatusLogID
LEFT JOIN Lookup L
ON LS.StatusID = L.LookupID
LEFT JOIN Users U
ON LD.SalesConsID = U.StaffID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
WHERE isnull(LD.Converted,0) = 0 AND
ISNULL(LD.isDeal,0) = 0 AND 
LD.SalesConsID is not null AND
 L.TimeToExpiry IS NOT NULL AND
(ISNULL(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]) >= @Date
AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]) < @NextDate)



INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Deals' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message] COLLATE SQL_Latin1_General_CP1_CI_AS,'{Cell no}',ISNULL(EC.Phone1, ISNULL(e.Switchboard,''))),
'{Company Name}', ISNULL(e.Company,'')),
'{Contact name}',ISNULL(Ec.FirstName,'')+' '+ISNULL(Ec.Surname,'')),
'{Email}',ISNULL(Ec.Email,'')),
'{Job Title}', ISNULL(JD.Value,'')),
'{Lead From}', ISNULL(LF.Value,'')),
'{deal name}',ISNULL(LD.LeadName,'')),
'{Status}',ISNULL(L.Value,''))
from @PopMessages where Page = 'Deals' AND Label = 'NEWDeal'),
LD.DateCreated,U.UserID
FROM LeadDetails LD
JOIN Entity e on LD.EntityID = e.EntityID
LEFT JOIN Users U
ON LD.SalesConsID = U.StaffID
LEFT JOIN Lookup L
ON LD.StatusID = L.LookupID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
WHERE ISNULL(LD.isDeal,0) = 1
AND LD.SalesConsID is not null
AND (isnull(L.Value ,'New') like '%new%' OR L.Value like '%open%')
AND (LD.DateCreated >= @PrevDate AND LD.DateCreated < @Date)

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'Deals' AND Label = 'HEADER'), '',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message] COLLATE SQL_Latin1_General_CP1_CI_AS,'{Cell no}',ISNULL(EC.Phone1, ISNULL(e.Switchboard,''))),
'{Company Name}', ISNULL(e.Company,'')),
'{Contact name}',ISNULL(Ec.FirstName,'')+' '+ISNULL(Ec.Surname,'')),
'{Email}',ISNULL(Ec.Email,'')),
'{Job Title}', ISNULL(JD.Value,'')),
'{Lead From}', ISNULL(LF.Value,'')),
'{lead name}',ISNULL(LD.LeadName,'')),
'{Status}',ISNULL(L.Value,'')),
'{expiredate}',convert(varchar,DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]),0))

 from @PopMessages where Page = 'Deals' AND Label = 'EXPIREDEAL'),
LD.DateCreated,U.UserID
FROM LeadDetails LD
JOIN Entity e on LD.EntityID = e.EntityID
LEFT JOIN Users U
ON LD.SalesConsID = U.StaffID
LEFT JOIN (SELECT LeadID,  max(LeadStatusLogID) as [LeadStatusLogID]  FROM LeadStatusLog GROUP BY LeadID) LSM
ON LD.LeadID = LSM.LeadID
LEFT JOIN (SELECT LeadStatusLogID, StatusID, [Date] FROM LeadStatusLog) LS
ON LSM.LeadStatusLogID= LS.LeadStatusLogID
LEFT JOIN Lookup L
ON LS.StatusID = L.LookupID
LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
WHERE ISNULL(LD.isDeal,0) = 1 AND
LD.SalesConsID is not null
AND L.TimeToExpiry IS NOT NULL
AND (ISNULL(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]) >= @Date
AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,LS.[Date]) < @NextDate)

/********************************************************************************************
OPPORTUNITY MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Opportunities' AND Label = 'HEADER'), '',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Company}',ISNULL(e.Company,'')),
'{CostPrice}', ISNULL(O.CostPrice,'')),
'{CreatedBy}',ISNULL(cb.FirstName,'')+' '+ISNULL(cb.Surname,'')),
'{GrossProfit}',ISNULL(O.GrossProfit,'')),
'{NextDate}', convert(varchar, ISNULL(O.NextDate,''),103)),
'{Notes}', ISNULL(O.Notes,'')),
'{Product}',ISNULL(O.Product,'')),
'{Qty}',ISNULL(convert(varchar,ISNULL(O.Qty,0)),'')),
'{SellingPrice}',ISNULL(convert(varchar,ISNULL(O.SellingPrice,0)),'')),
'{Settlement}',ISNULL(convert(varchar,ISNULL(O.Settlement,0)),'')),
'{Status}',ISNULL(L.Value,'')),
'{TotalCost}',ISNULL(convert(varchar,ISNULL(O.TotalCost,0)),'')),
'{expiredate}',convert(varchar,DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]),0))

 from @PopMessages where Page = 'Opportunities' AND Label = 'EXPIREOPPORTUNTIY'),
O.CreatedDate,U.UserID
FROM Opportunities O
JOIN Entity e on O.EntityID = e.EntityID
LEFT JOIN Users U
ON O.SalesConsID = U.UserID
LEFT JOIN (SELECT OppertunityID,  max(LogID) as [LogID]  FROM OppertunityStatusLog GROUP BY OppertunityID) OSM
ON O.OpportunityID = OSM.OppertunityID
LEFT JOIN (SELECT LogID, StatusID, [DateChanged] as [Date] FROM OppertunityStatusLog) OS
ON OSM.LogID= OS.LogID
LEFT JOIN (SELECT * FROM Lookup) L
ON OS.StatusID = L.LookupID
LEFT JOIN Users cb
ON O.CreatedBy = cb.UserID
WHERE 
L.TimeToExpiry IS NOT NULL AND
(ISNULL(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]) >= @Date
AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]) < @NextDate)


/********************************************************************************************
ACTION MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Action' AND Label = 'HEADER'), '',
(select
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{ActionGroup}',ISNULL(ag.Value,'')),
'{ActionStatus}', ISNULL(L.Value,'')),
'{ActionType}',ISNULL(ts.Value,'')),
'{AddedBy}',ISNULL(usr1.FirstName,'')+' '+ISNULL(usr1.Surname,'')),
'{Comments}', ISNULL(A.Comments,'')),
'{Company}', ISNULL(e.Company,'')),
'{ContactName}',ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{ReminderDate}',convert(varchar, ISNULL(A.DateAction,''),103)),
'{expiredate}',convert(varchar,DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date]),0))
 from @PopMessages where Page = 'Action' AND Label = 'EXPIREACTION'),
A.DateAdded,U.UserID
FROM Activity A
JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN (SELECT ActivityID,  max(ActivityOutcomeLogID) as [ActivityOutcomeLogID]  FROM ActivityOutcomeLog GROUP BY ActivityID) AOLM
ON A.ActivityID = AOLM.ActivityID
LEFT JOIN (SELECT ActivityOutcomeLogID, NewOutcomeID as [StatusID], [DateChanged] as [Date] FROM ActivityOutcomeLog) AOL
ON AOLM.ActivityOutcomeLogID= AOL.ActivityOutcomeLogID
LEFT JOIN (SELECT * FROM Lookup) L
ON AOL.StatusID = L.LookupID
LEFT JOIN (SELECT * FROM  ActivityAssignee) AA
ON A.ActivityID = AA.ActivityID
LEFT JOIN (SELECT * FROM  Users) U
ON AA.AssigneeID = U.UserID
left join EntityContact ec
on a.EntityContactID = ec.EntityContactID
left join Users usr1
on a.AddedByID = usr1.UserID
left join Lookup ts
on a.ActivityTypeID = ts.LookupID
left join  Lookup ag
on a.ActionSectionID = ag.LookupID
WHERE isnull(A.isComplete,0) = 0
AND AA.AssigneeID is not null
AND L.TimeToExpiry IS NOT NULL AND
(ISNULL(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date]) >= @Date
AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,AOL.[Date]) < @NextDate)

/********************************************************************************************
QUOTE MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Quote' AND Label = 'HEADER'), '',
(select
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{name}',ISNULL(CEM.Company,'')),
'{attention}',ISNULL(CEM.CFname,'') +' '+ISNULL(CEM.Surname,'')),
'{notes}',ISNULL(CEM.Descr,'')),
'{DocDate}', Convert(varchar,ISNULL(CEM.DateCreated,''),103)),
'{TotalExcl}', ISNULL(convert(varchar,ISNULL(CEM.TotalExcl,0)),'')),
'{TotalIncl}', ISNULL(convert(varchar,ISNULL(CEM.TotalIncl,0)),'')),
'{Status}', ISNULL(CEM.DocStatus,'')),
'{expiredate}',convert(varchar,DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]),0))
 from @PopMessages where Page = 'Quote' AND Label = 'EXPIREQUOTE'),
CEM.DateCreated,U.UserID
FROM V_QUOTE_LIST CEM
JOIN Users U
ON CEM.SalesRepID = U.UserID
LEFT JOIN (SELECT DocID,  max(COST_ESTIMATE_STATUS_LOG_ID) as [LogID]  FROM COST_ESTIMATE_STATUS_LOG GROUP BY DocID) OSM
ON CEM.DocID = OSM.DocID
LEFT JOIN (SELECT COST_ESTIMATE_STATUS_LOG_ID, NewDocStatus, [DateChanged] as [Date] FROM COST_ESTIMATE_STATUS_LOG) OS
ON OSM.LogID= OS.COST_ESTIMATE_STATUS_LOG_ID
LEFT JOIN (select * from Lookup where Class = 'quotestatus') L
ON OS.NewDocStatus = L.Value
WHERE L.TimeToExpiry IS NOT NULL AND
(ISNULL(L.TimeToExpiry,0) <> 0 AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]) >= @Date
AND DateAdd(hour,CASE WHEN isnull(L.ExpiryType,1) =1 THEN 1 ELSE 24 END * L.TimeToExpiry   ,OS.[Date]) < @NextDate)

/********************************************************************************************
STAFF REVIEW MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT
(select [Message] from @PopMessages where Page = 'Review' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{staffname}',ISNULL(s.Firstname,'') +' '+ISNULL(s.Surname,'')),
'{ReviewName}', ISNULL(R.ReviewName,'')),
'{ReviewPeriod}',ISNULL(l.Value,'')),
'{StartDate}',convert(varchar, ISNULL(R.StartDate,''),103)),
'{EndDate}', convert(varchar, ISNULL(R.EndDate,''),103))
 from @PopMessages where Page = 'Review' AND Label = 'REVIEWCOMPLETE'),
rs.StartDate, U.UserID
FROM ReviewReviewer RR
LEFT JOIN (SELECT ReviewMainID,ReviewName,StartDate,EndDate,ReviewPeriodID FROM Review) R
ON RR.ReviewID = R.ReviewMainID
LEFT JOIN Users U
ON RR.ReviewerID = U.StaffID
LEFT JOIN Staff s
ON RR.StaffID = s.StaffID
LEFT JOIN ReviewStaff rs
ON R.ReviewMainID = rs.ReviewID
LEFT JOIN Lookup l
ON R.ReviewPeriodID = l.LookupID
LEFT JOIN (SELECT * FROM ReviewStatus) RSS
ON RR.ReviewID = RSS.ReviewID  AND RR.StaffID = RSS.StaffID
WHERE isnull(rs.[Status],'') <> 'Completed'
AND (rs.StartDate >= @Date AND rs.StartDate < @NextDate)

/********************************************************************************************
PROJECT MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
(select [Message] from @PopMessages where Page = 'Project' AND Label = 'HEADER'),'',
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Company}',ISNULL(e.Company,'')),
'{ContactName}', ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{ProjectName}',ISNULL(P.ProjectName,'')),
'{ProjectNotes}',ISNULL(P.ProjectNotes,'')),
'{ProjectNum}', ISNULL(P.ProjectNum,'')),
'{Status}', ISNULL(Stat.Value,''))
 from @PopMessages where Page = 'Project' AND Label = 'ASSIGNEDPROJECTS'),
P.DateAdded,U.UserID
FROM Projects P 
JOIN Entity e on P.EntityID = e.EntityID
LEFT JOIN EntityContact ec on P.EntityContactID = ec.EntityContactID
LEFT JOIN (SELECT * FROM ProjectManagers) PM 
ON P.ProjectID = PM.ProjectID 
LEFT JOIN Users U
ON PM.StaffID = U.StaffID
LEFT JOIN Lookup Stat ON P.ProjectStateID = Stat.LookupID
WHERE PM.StaffID is not null AND U.UserID IS NOT NULL
AND isnull(P.IsComplete,0) = 0
AND (P.DateAdded >= @PrevDate AND P.DateAdded < @Date)

/********************************************************************************************
ACTIVITY REPORT MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])


SELECT 
(select [Message] from @PopMessages where Page = 'Appointment' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Company}',ISNULL(e.Company,'')),
'{ContactNo}', ISNULL(e.Switchboard,'')),
'{CreatedBy}',ISNULL(cb.FirstName,'') +' '+ISNULL(cb.Surname,'')),
'{EndDateTime}', Convert(varchar,ISNULL(A.ActualEndDate,''),0)),
'{Location}', ISNULL(A.Location,'')),
'{Notes}', ISNULL(A.Notes,'')),
'{StartDateTime}', Convert(varchar,ISNULL(A.ActualStartDate,''),0)),
'{Subject}', ISNULL(A.Subject,'')),
'{duedate}', Convert(varchar,ISNULL(A.[Date],''),0))
from @PopMessages where Page = 'Appointment' AND Label = 'APPOINTMENTDUE'),
A.[Date],U.UserID
FROM Appointment A
JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN Users U 
ON A.ForUserID = U.UserID
LEFT JOIN Users cb 
ON A.CreateUserID = cb.UserID
WHERE isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0
AND (A.[Date] >= @Date AND A.[Date] < @NextDate)

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'Appointment' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Company}',ISNULL(e.Company,'')),
'{ContactNo}', ISNULL(e.Switchboard,'')),
'{CreatedBy}',ISNULL(cb.FirstName,'') +' '+ISNULL(cb.Surname,'')),
'{EndDateTime}', Convert(varchar,ISNULL(A.ActualEndDate,''),0)),
'{Location}', ISNULL(A.Location,'')),
'{Notes}', ISNULL(A.Notes,'')),
'{StartDateTime}', Convert(varchar,ISNULL(A.ActualStartDate,''),0)),
'{Subject}', ISNULL(A.Subject,'')),
'{duedate}', Convert(varchar,ISNULL(A.[Date],''),0))
from @PopMessages where Page = 'Appointment' AND Label = 'NEWAPPOINTMENT'),
A.[Date],U.UserID
FROM Appointment A
JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN Users U 
ON A.ForUserID = U.UserID
LEFT JOIN Users cb 
ON A.CreateUserID = cb.UserID
WHERE isnull(Dismissed,0) = 0 AND Isnull(Held,0) = 0 AND isnull(NotHeld,0) = 0
AND (A.[Date] >= @PrevDate AND A.[Date] < @Date)

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'CallLog' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{CallDate}',Convert(varchar,ISNULL(CL.CallDate,''),0)),
'{CallDesc}', ISNULL(CL.CallDescription,'')),
'{CallDirection}',ISNULL(CL.CallDirection,'')),
'{CallSubject}', ISNULL(CL.CallSubject,'')),
'{ContactName}', ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{Notes}', ISNULL(CL.Notes,'')),
'{CallType}', ISNULL(l.Value,'')),
'{ReminderDate}', Convert(varchar,ISNULL(CL.ReminderDate,''),0)),
'{duedate}', Convert(varchar,ISNULL(CL.[Date],''),0))
from @PopMessages where Page = 'CallLog' AND Label = 'CALLLOGDUE'),
CL.[Date],U.UserID
FROM CallLog CL 
JOIN EntityContact ec on CL.EntityContactID = ec.EntityContactID
LEFT JOIN Users U 
ON CL.UserID = U.UserID
LEFT JOIN Lookup l 
ON CL.CallTypeID = l.LookupID
WHERE isnull(CL.IsComplete,0) = 0
AND (CL.[Date] >= @Date AND CL.[Date] < @NextDate)

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'CallLog' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{CallDate}',Convert(varchar,ISNULL(CL.CallDate,''),0)),
'{CallDesc}', ISNULL(CL.CallDescription,'')),
'{CallDirection}',ISNULL(CL.CallDirection,'')),
'{CallSubject}', ISNULL(CL.CallSubject,'')),
'{ContactName}', ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{Notes}', ISNULL(CL.Notes,'')),
'{CallType}', ISNULL(l.Value,'')),
'{ReminderDate}', Convert(varchar,ISNULL(CL.ReminderDate,''),0)),
'{duedate}', Convert(varchar,ISNULL(ISNULL(CL.[Date],''),''),0))
from @PopMessages where Page = 'CallLog' AND Label = 'NEWCALLLOG'),
CL.[Date],U.UserID
FROM CallLog CL 
JOIN EntityContact ec on CL.EntityContactID = ec.EntityContactID
LEFT JOIN Users U 
ON CL.UserID = U.UserID
LEFT JOIN Lookup l 
ON CL.CallTypeID = l.LookupID
WHERE isnull(CL.IsComplete,0) = 0
AND (CL.[CallDate] >= @PrevDate AND CL.[CallDate] < @Date)

UNION ALL

SELECT
(select [Message] from @PopMessages where Page = 'Action' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{ActionGroup}',ISNULL(ag.Value,'')),
'{ActionStatus}', ISNULL(L.Value,'')),
'{ActionType}',ISNULL(ts.Value,'')),
'{AddedBy}',ISNULL(usr1.FirstName,'')+' '+ISNULL(usr1.Surname,'')),
'{Comments}', ISNULL(A.Comments,'')),
'{Company}', ISNULL(e.Company,'')),
'{ContactName}',ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{ReminderDate}',convert(varchar, ISNULL(A.DateAction,''),103))
 from @PopMessages where Page = 'Action' AND Label = 'NEWACTION'),
A.[DateAdded], U.UserID
FROM Activity A
JOIN Entity e on A.EntityID = e.EntityID
LEFT JOIN (SELECT * FROM ActivityAssignee ) AA
ON A.ActivityID = AA.ActivityID
LEFT JOIN Users U
ON AA.AssigneeID = U.UserID
left join EntityContact ec
on a.EntityContactID = ec.EntityContactID
left join Users usr1
on a.AddedByID = usr1.UserID
left join Lookup ts
on a.ActivityTypeID = ts.LookupID
left join  Lookup ag
on a.ActionSectionID = ag.LookupID
LEFT JOIN Lookup L
ON A.ActivityOutcomeID = L.LookupID
WHERE isnull(A.IsComplete,0) = 0 AND U.UserID IS NOT NULL
AND (A.DateAdded >= @PrevDate AND A.DateAdded < @Date)

/********************************************************************************************
PAYROLL MESSAGES
********************************************************************************************/

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])

SELECT
(select [Message] from @PopMessages where Page = 'Pay' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{DatePaid}',convert(varchar, ISNULL(AP.DatePaid,''),103)),
'{jobtitle}',ISNULL(jt.Value,'')),
'{StaffName}', ISNULL(s.Firstname,'') +' '+ISNULL(s.Surname,'')),
'{StaffNum}',ISNULL(s.StaffNum,''))
 from @PopMessages where Page = 'Pay' AND Label = 'NEWPAYSLIP'),
AP.DatePaid,U.UserID
FROM AccPayroll AP
JOIN Staff s 
ON AP.StaffID = s.StaffID
LEFT JOIN Users U
ON AP.StaffID = U.StaffID
LEFT JOIN Lookup jt
ON s.StaffID = jt.LookupID
WHERE (AP.DatePaid >= @PrevDate AND AP.DatePaid < @Date)
AND DAY(GETDATE()) < 10


/********************************************************************************************
Ticket Messages
********************************************************************************************/
INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])

SELECT 
(select [Message] from @PopMessages where Page = 'Ticket' AND Label = 'HEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message] COLLATE SQL_Latin1_General_CP1_CI_AS,'{ContactEmail}',ISNULL(ec.Email,'')),
'{ContactName}',ISNULL(ec.FirstName,'') +' '+ISNULL(ec.Surname,'')),
'{Company}', ISNULL(e.Company,'')),
'{ContactTel}',ISNULL(ec.Phone1,'')),
'{DueDate}',convert(varchar, ISNULL(T.ReminderDateTime,''),103)),
'{ProblemType}',ISNULL(T.ProbType,'')),
'{TicketDesc}',ISNULL(T.tMessage,'')),
'{TicketStatus}',ISNULL(L.Value,'')),
'{TicketType}',ISNULL(tt.Value,''))
from @PopMessages where Page = 'TICKETS' AND Label = 'NEWTICKET'),
T.DateCaptured,U.UserID
FROM Tickets T
JOIN Entity e on T.EntityID = e.EntityID
Join TicketContacts tc on T.ticketID = tc.TicketID
Join EntityContact ec on tc.EntityContactID = ec.EntityContactID
Left Join TicketAssignee TA
ON T.ticketID = TA.TicketID
LEFT JOIN Staff s
ON TA.AssigneeID = s.StaffID
LEFT JOIN Users U
ON s.StaffID = U.StaffID
Left Join Lookup L
ON T.tStatus = L.LookupID
left join  Lookup tt
on T.TicketType = tt.LookupID
WHERE ISNULL(isComplete,0) = 0 AND U.UserID IS NOT NULL 
AND (T.DateCaptured >= @PrevDate AND T.DateCaptured < @Date)  


/********************************************************************************************
Performance Messages
********************************************************************************************/
INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGCONTRACTHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Pending'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Performance Contract')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGCONTRACT'),
pmc.CreateDate,U.UserID
FROM PerformanceMgmtComplete pmc
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'P'
AND pmc.Section = 1
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date)  

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGINTERIMHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Pending'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Interim')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGINTERIM'),
pmc.CreateDate,U.UserID
FROM PerformanceMgmtComplete pmc
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'P'
AND pmc.Section = 2
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date)  

UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGFINALHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Pending'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Final')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'PENDINGFINAL'),
pmc.CreateDate,U.UserID
FROM PerformanceMgmtComplete pmc
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'P'
AND pmc.Section = 3
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date) 


UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDCONTRACTHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Submitted'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Performance Contract')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDCONTRACT'),
pmc.CreateDate,pt.ProviderUserID
FROM PerformanceMgmtComplete pmc
join PerformanceMgmtTeam pt
ON pmc.UserId = pt.UserID
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'S'
AND pmc.Section = 1
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date) 


UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDINTERIMHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Submitted'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Interim')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDINTERIM'),
pmc.CreateDate,pt.ProviderUserID
FROM PerformanceMgmtComplete pmc
join PerformanceMgmtTeam pt
ON pmc.UserId = pt.UserID
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'S'
AND pmc.Section = 2
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date) 


UNION ALL

SELECT 
(select [Message] from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDFINALHEADER'), '', 
(select 
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
REPLACE(
[Message],'{Cycle}',(CONVERT(varchar(50),pmc.Year) + ' - ' + (CONVERT(varchar(50),pmc.Year + 1)))),
'{StaffName}',ISNULL(s.FirstName,'') +' '+ISNULL(s.Surname,'')),
'{Approver}', 
ISNULL(STUFF((SELECT ', ' + (pu.Firstname+' '+ pu.Surname) FROM Users pu join PerformanceMgmtTeam ptu on pu.UserID = ptu.ProviderUserID
			where ptu.UserID = u.UserID AND ISNULL(ptu.ModuleType,1) = 1
			order by ISNULL(ptu.Position,2147483647)
			FOR XML PATH ('')), 1, 1, ''),'')),
'{Status}','Submitted'),
'{CreatedDate}',convert(varchar, ISNULL(pmc.CreateDate,''),103)),
'{Type}','Final')
from @PopMessages where Page = 'PerformanceManagement' AND Label = 'SUBMITTEDFINAL'),
pmc.CreateDate,pt.ProviderUserID
FROM PerformanceMgmtComplete pmc
join PerformanceMgmtTeam pt
ON pmc.UserId = pt.UserID
join Users u on pmc.UserId = u.UserID
join Staff s on u.StaffID = s.StaffID
WHERE pmc.Action = 'S'
AND pmc.Section = 3
AND (pmc.CreateDate >= @PrevDate AND pmc.CreateDate < @Date) 



/********************************************************************************************
NEW APP MESSAGES
********************************************************************************************/

SELECT 
mp.MessageID,
mp.IsRepeatMessage,
mp.Interval,
mp.Title,
'' as SubTitle,
mp.Body,
--ISNULL(mp.NextDate,CAST(mp.SendDateTime as DATE) + CAST(mp.StartTime as datetime)) as NextDate, 
GETDATE() as NextDate, 
mp.ForUserID
into #mobilepush
FROM MobileAPP_PushMessages mp
WHERE ISNULL(mp.IsMailMessage,0) = 0 AND 
ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) IS NOT NULL 
AND ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) >= @Date
AND ISNULL(mp.NextDate,DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.SendDateTime)) < @NextDate

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
Title,
'' as SubTitle,
Body,
NextDate, 
ForUserID
from #mobilepush

UPDATE MobileAPP_PushMessages 
SET NextDate = (CASE WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Hourly' THEN DATEADD(hour, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Daily' THEN DATEADD(day, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Weekly' THEN DATEADD(week, 1, uv.NextDate)
ELSE uv.NextDate END)
FROM #mobilepush AS uv
join MobileAPP_PushMessages tc on uv.MessageID = tc.MessageID
where ISNULL(tc.IsMailMessage,0) = 0 AND uv.MessageID != 0 AND tc.MessageID = uv.MessageID

If (OBJECT_ID('tempdb..#mobilepush') Is Not Null)
Begin
Drop Table #mobilepush
End



/********************************************************************************************
APP MESSAGES
********************************************************************************************/

SELECT 
mp.NoticeID,
mp.IsRepeatMessage,
mp.Interval,
mp.Summary,
'' as SubTitle,
mp.Details,
--ISNULL(mp.NextDate,CAST(mp.StartDate as DATE) + CAST(mp.StartTime as datetime)) as NextDate, 
GETDATE() as NextDate, 
u.UserID
into #tmpnoticeboard
FROM NoticeBoard mp
join NoticeStaff s on mp.NoticeID = s.NoticeID
join Users u on s.StaffID = u.StaffID
WHERE DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.StartDate) IS NOT NULL
 AND DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.StartDate) >= @Date
 AND DATEADD(millisecond,DATEDIFF(millisecond, 0, ISNULL(mp.StartTime,'00:00:00')),mp.StartDate) < @NextDate

INSERT INTO @Notifications  ([Header],[SubTitle],[Content],[Date],[UserID])
SELECT 
Summary,
'' as SubTitle,
Details,
NextDate, 
UserID
from #tmpnoticeboard

UPDATE NoticeBoard 
SET NextDate = (CASE WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Hourly' THEN DATEADD(hour, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Daily' THEN DATEADD(day, 1, uv.NextDate)
WHEN uv.IsRepeatMessage = 1 AND uv.Interval = 'Weekly' THEN DATEADD(week, 1, uv.NextDate)
ELSE uv.NextDate END)
FROM #tmpnoticeboard AS uv
join NoticeBoard tc on uv.NoticeID = tc.NoticeID
where uv.NoticeID != 0 AND tc.NoticeID = uv.NoticeID

If (OBJECT_ID('tempdb..#tmpnoticeboard') Is Not Null)
Begin
Drop Table #tmpnoticeboard
End


SELECT [Header],[SubTitle],[Content],[Date],[UserID] FROM @Notifications
GO