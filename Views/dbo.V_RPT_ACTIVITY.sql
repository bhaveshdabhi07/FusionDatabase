SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_RPT_ACTIVITY]
AS

SELECT
[Added By],
[Company],
[Contact],
[Activity Type],
[Assigned To],
[Description],
[Created Date],
[Created Time],
[Doc. Date],
[Doc. Time],
[Priority],
[Visit Report],
[Percentage Complete],
[Modified By],
[Doc No],
[Revision],
[Division],
[Quoted Value],
[Invoiced Value],
[Lead Probability],
[Lead Amount],
[Status],
[Lead From],
[Lead Contact Date],
[Last Note Added],
[Industry],
[Region],
[Deal Type],
[Complete],
[Year],
[Month Num],
[Month],
[Last Contact Year],
[Last Contact Month Num],
[Last Contact Month],
[Next Contact Year],
[Next Contact Month Num],
[Next Contact Month],
[Created Year],
[Created Month Num],
[Created Month],
[Doc. Year],
[Doc. Month Num],
[Doc. Month],
[Count],
[Sales Consultant],
[Call Type],
[Meeting Held],
(SELECT TOP 1 Comments FROM dbo.V_LastClientActitvity WHERE EntityID = X.EntityID ORDER BY DateAdded DESC) AS [Last Activity]
FROM (
--Activities
SELECT top 100 Percent
E.EntityID,
AssignedTo as [Added By],  
e.Company,
case isnull(ec.firstname, ' ') + ' ' + isnull(ec.surname, ' ') when '' then 'No Client Selected' 
else isnull(ec.firstname, ' ') + ' ' + isnull(ec.surname, ' ') end as [Contact],
Type as [Activity Type], 
isnull(assignedTo,'') as [Assigned To], 
isnull([desc],' ') as [Description], 
Convert(Varchar,[date],111) as [Created Date],
Convert(Varchar,[date],108) as [Created Time],
null as [Doc. Date],
null as [Doc. Time],
Priority, 
[Visit Report],
[Percentage Complete],
null as [Modified By],
null as [Doc No],
null as [Revision],
Div.Value as [Division],
null as [Quoted Value],
null as [Invoiced Value],
null as [Lead Probability],
NULL as [Lead Amount],
null as [Status],
null as [Lead From],
null as [Lead Contact Date],
null as [Last Note Added],
null as [Industry],
null as [Region],
null as [Deal Type],
CASE WHEN [Percentage Complete] = '100 %' THEN 'Yes' ELSE 'No' END as [Complete],
CASE WHEN YEAR([date]) < 2009 THEN 2009 ELSE YEAR([date]) END as [Year],
MONTH([date]) as [Month Num],
DATENAME(MONTH ,[date]) as [Month],
NULL as [Last Contact Year],
NULL as [Last Contact Month Num],
NULL as [Last Contact Month],
NULL as [Next Contact Year],
NULL as [Next Contact Month Num],
NULL as [Next Contact Month],
NULL as [Created Year],
NULL as [Created Month Num],
NULL as [Created Month],
NULL as [Doc. Year],
NULL as [Doc. Month Num],
NULL as [Doc. Month],
1 as [Count],
null as [Sales Consultant],
[Call Type],
[Meeting Held]
FROM (
--Actions
select 'ac' + cast(activityid as varchar) as 'ID',entitycontactid as 'ContactID',AddedByID as 'UserID','Action' AS 'Type', 
ISNULL(U.Firstname, '') + ' ' + ISNULL(U.Surname, '') as 'AssignedTo'
, Comments as 'Desc',dateadded as 'Date',activity.DivID, '' as "Priority", 
case (lu.value) when 'Complete' then '100 %' else '0 %' end as [Percentage Complete], '' as [Visit Report], Entityid as [Entityid] , Null as [Call Type]
,null as [Meeting Held]
from activity WITH(NOLOCK)
LEFT JOIN Lookup lu WITH(NOLOCK) on activityoutcomeid = lu.lookupid
LEFT JOIN users u WITH(NOLOCK) on u.userid = activity.userid

union all

--Appointments
select 'ap' + cast(appointmentid as varchar) as [ID],
AC.EntityContactID as [ContactID],
createUserID as 'UserID','Appointment' AS [Type], 
Case when foruserid = 0 then 'Unassigned' else ISNULL(U.Firstname, '') + ' ' + ISNULL(U.Surname, '') end as 'AssignedTo', subject as [Desc],[date] as [Date],0 as DivID, '' as "Priority", 
Case WHEN isnull(Held,0) = 1 OR isnull(NotHeld,0) =1 then '100 %' ELSE '0 %' END  as [Percentage Complete],
Actions as [Visit Report], A.Entityid as [Entityid], Null as [Call Type],
case when isnull(Held,0) = 1 then 'Yes' else 'No' end as [Meeting Held]
from appointment A WITH(NOLOCK)
LEFT JOIN users u WITH(NOLOCK) on u.userid = A.foruserid
LEFT JOIN (SELECT Max(EntityContactID) as [EntityContactID], ApptID FROM AppointmentContacts WITH(NOLOCK) Group by ApptID) AC ON A.AppointmentID = AC.Apptid
--WHERE  isnull(NotHeld,0) = 0

union all

--Reminders
select 'tr' + cast(taskreminder.taskreminderid as varchar) as 'ID',entitycontactid as 'ContactID',ownerID as 'UserID','Task Reminder' AS 'Type',
dbo.GetTaskAssignedUsers('tr' + cast(taskreminder.taskreminderid as varchar)) as 'AssignedTo', 
isnull(TaskName,' ') + '  -  ' + isnull(additionalinfo, ' ') as 'Desc',taskdate as 'Date',taskreminder.DivID, isnull(lu.[value],'') as "Priority", 
case (select count(*) from actions a where a.taskreminderid = taskreminder.taskreminderid) 
when 0 then convert(varchar, percentageid) + ' %' 
else convert(varchar, (Select AVG(PercentageID) from actions a where a.taskreminderid = taskreminder.taskreminderid)) + ' %' end as [Percentage Complete],
'' as [Visit Report] , null as [Entityid], Null as [Call Type],null as [Meeting Held]
from taskreminder WITH(NOLOCK)
LEFT JOIN lookup lu WITH(NOLOCK) on lu.lookupid = taskreminder.priorityid

union all

--Calls
select 
'cl' + cast(calllogid as varchar) as 'ID', 
calllog.entitycontactid as 'ContactID', 
callcreatorid as 'UserID',
CASE WHEN ISNULL(LeadID,0) = 0 THEN
	case isnull(advCall, 0) when 0 then 
		'Call' 
	else 
		'Advanced Call' 
	end  
ELSE
	case isnull(advCall, 0) when 0 then 
		'Lead Call' 
	else 
		'Advanced Lead Call' 
	end  
END as 'Type', 
ISNULL(U.Firstname, '') + ' ' + ISNULL(U.Surname, '') as 'AssignedTo', 
CallDescription as 'Description', 
calldate as 'Date',
DivID, '' as "Priority", 
case when isnull(iscomplete,0) = 0  then '0 %' else '100 %' END as [Percentage Complete], 
'' as [Visit Report],
EC.EntityID as [Entityid],
L.Value as [Call Type]
,null as [Meeting Held]
from calllog WITH(NOLOCK)
LEFT JOIN EntityContact EC WITH(NOLOCK) ON EC.EntityContactID = calllog.EntityContactID
LEFT JOIN Lookup L WITH(NOLOCK) ON L.LookupID = calllog.calltypeID
LEFT JOIN users u WITH(NOLOCK) on u.userid = calllog.userid

union all

--Sub Tasks
select 'at' + cast(actionid as varchar) as 'ID',entitycontactid as 'ContactID',ownerID as 'UserID','Sub Task' AS 'Type', dbo.GetTaskAssignedUsers('at' + cast(actionid as varchar)) as 'AssignedTo', comments as 'Desc',taskdate as 'Date',t.DivID, isnull(lu.[value],'') as "Priority", convert(varchar, a.percentageid) + ' %' as [Percentage Complete], '' as [Visit Report], null as [Entityid], Null as [Call Type]
,null as [Meeting Held]
from actions a WITH(NOLOCK)
INNER JOIN taskreminder t WITH(NOLOCK) ON t.taskreminderid = a.taskreminderid
LEFT JOIN lookup lu WITH(NOLOCK) on lu.lookupid = a.priorityid
) A
LEFT JOIN (Select UserID,Username From  users WITH(NOLOCK)) u on u.userid = a.userid
LEFT JOIN (Select EntityContactId,EntityId,firstname,surname FROM entitycontact WITH(NOLOCK)) ec on ec.entitycontactid = a.contactid
LEFT JOIN (SELECT Entityid, Company FROM entity WITH(NOLOCK)) e on isnull(ec.entityid,A.EntityID) = e.entityid
LEFT JOIN lookup Div WITH(NOLOCK) ON a.divid = div.lookupid

UNION ALL


SELECT Distinct
NULL as [EntityID],
NULL as [Added By], 
Company, 
[First Name] + ' ' + [Surname] as [Client],
'Lead' as [Activity Type],
[Sales Consultant],
NULL as [Description],
CONVERT(VARCHAR, [Created], 111) as [Date],
CONVERT(VARCHAR, [Created], 108) as [Time],
null as [Doc. Date],
null as [Doc. Time],
NULL as [Priority],
NULL as [Visit Report],
NULL as [Percentage Complete] ,
[Modified By],
NULL as [Doc No],
NULL as [Revision],
[Division],
NULL as [Total Ex Vat],
null as [Inv],
[Probability], 
[Amount],
[Status], 
[From], 
CONVERT(VARCHAR, [Last Contact Date], 111) as [Last Contact Date],
[LastNoteAdded], 
[Industry],
[Region],
[Deal Type],
NULL as [Complete],
[Created Year] as [Year],
[Created Month Num] as [Month Num],
[Created Month] as [Month],
[Last Contact Year] ,
[Last Contact Month Num],
[Last Contact Month],
[Next Contact Year],
[Next Contact Month Num],
[Next Contact Month],
[Created Year],
[Created Month Num],
[Created Month],
NULL as [Doc. Year],
NULL as [Doc. Month Num],
NULL as [Doc. Month],
1 as [Count],
[SalesCons], 
Null as [Call Type]
,Null as [Meeting Held]
FROM 
(   
SELECT 
LDiv.Value as [Division],
L.LeadID, 
L.Company, 
L.Firstname as [First Name], 
L.UserID, 
L.LastName as [Surname],
U.[Modified By], 
L.Phone1, 
L.Phone2,
L.Email, 
L.Possibilty as [Probability],
isnull(L.Amount,0) as [Amount], 
convert(varchar,cast((isnull(L.ReoccurringAmount,0)) as money),1) as [Reoccuring Amount],
LS.Value as [Status],
LastDate As [Last Contact Date],
NextDate As [Next Contact Date],
LP.ProductID, 
L.LeadFromID,  
LF.Value as [From],
L.LeadStatus, 
DateCreated as [Created], 
DateModified as [Modified],
L.PositionID,
LK.Value as [Position],
L.IndustryID,
LJ.Value as [Industry],
L.RegionID,
LR.Value as [Region],
L.DealTypeID,
LDT.Value as [Deal Type],
K.[Sales Consultant], 
SK.[Sub Sales Consultant], 
L.AgentID, 
L.SubSalesConsultantID,
dbo.LastLeadNote(L.LeadID) as [LastNoteAdded],
YEAR(LastDate) as [Last Contact Year],
MONTH(LastDate) as [Last Contact Month Num],
DATENAME(MONTH, LastDate) as [Last Contact Month],
YEAR(NextDate) as [Next Contact Year],
MONTH(NextDate) as [Next Contact Month Num],
DATENAME(MONTH, NextDate) as [Next Contact Month],
YEAR(DateCreated) as [Created Year],
MONTH(DateCreated) as [Created Month Num],
DATENAME(MONTH, DateCreated) as [Created Month],
YEAR(DateModified) as [Modified Year],
MONTH(DateModified) as [Modified Month Num],
DATENAME(MONTH, DateModified) as [Modified Month],
NULL as [Doc Year],
NULL as [Doc Month Num],
NULL as [Doc Month],
K.[Sales Consultant] as [SalesCons]
FROM Lead L WITH(NOLOCK)
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Modified By] FROM Users WITH(NOLOCK)) U
ON L.UserID = U.UserID
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Sales Consultant] FROM Users WITH(NOLOCK)) K
ON L.AgentID = K.UserID
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Sub Sales Consultant] FROM Users WITH(NOLOCK)) SK
ON L.SubSalesConsultantID = SK.UserID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LS
ON L.LeadStatus = LS.LookupID
LEFT JOIN (SELECT * FROM LeadProduct WITH(NOLOCK)) LP
ON L.LeadID = LP.LeadID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LF
ON L.LeadFromID = LF.LookupID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LK
ON L.PositionID = LK.LookupID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LJ
ON L.IndustryID = LJ.LookupID
LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LR
ON L.RegionID = LR.LookupID
  LEFT JOIN (SELECT LookupID, Value FROM Lookup WITH(NOLOCK)) LDT
ON L.DealTypeID = LDT.LookupID
LEFT JOIN Lookup LDiv ON LDiv.LookupID = L.DivisionID 
    
) A

UNION ALL

SELECT
[EntityID],
[Created By],
[Client],
[Attn.],
[Activity Type],
[Sales Consultant],
[Description],
[Date],
[Time],
[Doc. Date],
[Doc. Time],
null, null, null,null,
[Doc. No.],
[Revision],
[Division],
[Quoted],
SUM([Invoiced]), null, null,
[Status], null,null,null,null,null,null,
[Complete],
[Year],
[Month Num],
[Month],null,null,null,null,null,null,null,null,null,
[Doc. Year],
[Doc. Month num],
[Doc. Month],
[count], 
[Sales Consultant], 
Null as [Call Type]
,Null as [Meeting Held]
FROM (
SELECT Distinct 
U.[Created By],
CEM.EntityID,
case isnull(CEM.UseEC, 0) When 1 then EC.Client ELSE E.Company END as [Client], 
Att.[Attn.],
'Quote' as [Activity Type],
US.[Sales Consultant],
CEM.Descr as [Description],
Convert(Varchar, CEM.DateCreated,111) as [Date],
Convert(Varchar, CEM.DateCreated,108) as [Time],
Convert(Varchar, CEM.StartDate,111) as [Doc. Date],
Convert(Varchar, CEM.StartDate,108) as [Doc. Time],
left('00000000', 8- len(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + 
convert(varchar,CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [Doc. No.],
CEM.Revision,
D.Value as [Division],
CED.[Total Ex. VAT] as [Quoted],
DD.[Total Ex. VAT] as [Invoiced],
CEM.DocStatus as [Status],
CASE WHEN CEM.DocStatus IN ('Accepted', 'Completed') THEN 'Yes' ELSE 'No' END as [Complete],
YEAR(CEM.DateCreated) as [Year],
MONTH(CEM.DateCreated) as [Month num],
DATENAME(MONTH, CEM.DateCreated) as [Month], 
YEAR(CEM.StartDate) as [Doc. Year],
MONTH(CEM.StartDate) as [Doc. Month num],
DATENAME(MONTH, CEM.StartDate) as [Doc. Month],
1 as [Count]
FROM Cost_Estimate_Master CEM WITH(NOLOCK)
LEFT JOIN Lookup D  WITH(NOLOCK)
ON CEM.DivisionID = D.LookupID
LEFT JOIN (SELECT Company, EntityID, salesconsid, AccountNum FROM Entity WITH(NOLOCK)) E
ON CEM.Entityid = E.Entityid AND isnull(CEM.UseEC,0) = 0
LEFT JOIN (SELECT isnull(Firstname,'') + ' ' + isnull(surname,'') as [Client], EntityContactID,SalesConsID, AccountNum FROM EntityContact WITH(NOLOCK)) EC
ON CEM.Entityid = EC.EntityContactid AND isnull(CEM.UseEC,0) = 1
LEFT JOIN (SELECT isnull(firstname,'') + ' ' + isnull(surname,'') as [Created By], UserID From Users WITH(NOLOCK)) U
ON CEM.CreatedBy = U.UserID
LEFT JOIN (SELECT userid, Isnull(Firstname,'') +  ' ' + isnull(Surname,'') as [Sales Consultant] FROM USERS  WITH(NOLOCK)) US
ON CEM.SalesRepID = US.UserID
LEFT JOIN (SELECT DocID, Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Total Ex. VAT]/*, Sum(totalIncl * ((100 - isnull(discperc,0)) /100)) as [Total Incl. VAT]*/ FROM Cost_Estimate_Detail  WITH(NOLOCK) WHERE isnull(componentOfLineID,0) = 0 Group By DocID) CED
ON CEM.DocID = CED.DocID
left join (SELECT Entitycontactid, isnull(firstname,'') + ' ' + isnull(Surname,'') as [Attn.], Email FROM EntityContact WITH(NOLOCK)) Att on Att.EntityContactid = CEM.AttentionOf
Left join (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Staff WITH(NOLOCK)) ConEC on  EC.SalesConsID= ConEC.StaffID
Left join (SELECT StaffID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [Consultant] FROM Staff WITH(NOLOCK)) ConE on E.salesconsid =ConE.StaffID
Left join EntityGroup g on g.EntityID = E.EntityID
LEFT JOIN (SELECT * FROM Debtor_Master WITH(NOLOCK) WHERE DocType = 'Invoice') DM ON DM.CEDOCID = CEM.DocID
LEFT JOIN (SELECT DocID, Sum(CostPriceEx * Qty ) as [Est. Cost], sum(PriceEx * qty * ((100 - isnull(discperc,0)) /100)) as [Total Ex. VAT]/*, Sum(totalIncl * ((100 - isnull(discperc,0)) /100)) as [Total Incl. VAT]*/ FROM Debtor_Detail  WITH(NOLOCK) WHERE isnull(componentOfLineID,0) = 0 Group By DocID) DD
ON DD.DocID in (SELECT DocID FROM Debtor_MAster WITH(NOLOCK) WHERE DocType = 'Invoice' AND CEDocID = CEM.DocID)
--WHERE CEM.DocID = 1753
--GROUP BY  CEM.DocID,CEM.DateCreated, U.[Created By], EC.Client, CEM.UseEC, E.Company, Att.[Attn.], US.[Sales Consultant],
-- CEM.Descr, CEM.StartDate, CEM.PreviousDocID, CEM.Revision, D.Value, CED.[Total Ex. VAT], CEM.DocStatus
) A

GROUP BY [Created By],[Client],[Attn.],[Activity Type],[Sales Consultant],[Description],[Date],[Time],[Doc. Date],[Doc. Time],[Doc. No.],
[Revision],[Division],[Quoted],[Status],[Complete],[Year],[Month Num],[Month],[Doc. Year],[Doc. Month num],[Doc. Month],[count], EntityID

) X




GO