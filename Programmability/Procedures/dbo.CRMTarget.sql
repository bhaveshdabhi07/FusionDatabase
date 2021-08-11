SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE procedure [dbo].[CRMTarget] (@DivisionId nvarchar(max) = null,@BusinessUnit nvarchar(max) = null, @SalesRepId nvarchar(max) = null, @StartDate DATETIME, @EndDate DATETIME, @ReportCategoryID nvarchar(max) = null)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME
AS

--Modified by : Bhavesh Dabhi
--Last modified : 2017/08/25 12:00 PM
--Comments      :   Solve UserIds Issue.

begin

-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET  ARITHABORT ON
DECLARE @mondiff int
Set @mondiff = DATEDIFF(MONTH,@StartDate,@EndDate) + 1

DECLARE @weekdiff int
Set @weekdiff = DATEDIFF(WEEK,@StartDate,@EndDate) + 1

DECLARE @daydiff int
Set @daydiff = DATEDIFF(WEEKDAY,@StartDate,@EndDate) + 1

print @mondiff
print @weekdiff
print @daydiff

DECLARE @Customer_Temp TABLE
(
UserId int NOT NULL,
Activity varchar(100),
Period varchar(50),
Target float,
Actual float
)

insert into @customer_temp (UserId, Activity, Period,Target,Actual)
SELECT isnull(A.UserID,UT.UserID) as [UserID], isnull(A.Activity,UT.Activity) as [Activity],isnull(A.PeriodType,UT.PeriodType) as Period,
[Target] =isnull((CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN
A.Target*@daydiff
WHEN 'Weekly' THEN
A.Target*@weekdiff
WHEN 'Monthly' THEN
A.Target*@mondiff
END),
isnull((CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN
UT.Quantity*@daydiff
WHEN 'Weekly' THEN
UT.Quantity*@weekdiff
WHEN 'Monthly' THEN
UT.Quantity*@mondiff
END),0)),
  [Actual]=
  (cast(isnull(CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN
A.Quantity*@daydiff
WHEN 'Weekly' THEN
A.Quantity*@weekdiff
WHEN 'Monthly' THEN
A.Quantity*@mondiff
END,0) as float))
FROM
(
--Calls

SELECT  [UserID], Sum(Quantity) as [Quantity], [Activity],
  [PeriodType],  [Target],Weight

from
(
SELECT CallCreatorID as [UserID], Count(CallLogID) as [Quantity], 'Calls' as [Activity],
isnull(UT.PeriodType,'Monthly') as [PeriodType],UT.Quantity as [Target],UT.Weight
FROM CallLog C
LEFT JOIN (SELECT * FROM UserTargets) UT ON C.CallCreatorID = UT.UserID AND 'Calls' = UT.Activity
where [CallDate] between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
Group by CallCreatorID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL

--Canvas Calls Log
SELECT CallCreatorID as [UserID], Count(CallLogID) as [Quantity], 'Calls' as [Activity],
isnull(UT.PeriodType,'Monthly') as [PeriodType],UT.Quantity as [Target],UT.Weight
FROM CanvasCallLog B
LEFT JOIN (SELECT * FROM UserTargets) UT ON B.CallCreatorID = UT.UserID AND 'Calls' = UT.Activity
where [CallDate] between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
Group by CallCreatorID,UT.PeriodType,UT.Quantity,UT.Weight
)
A
group by UserID,Activity,PeriodType ,Target  ,Weight

UNION ALL
--Appointments
SELECT ForUserID as [UserID], count(AppointmentID), 'Appointments' + ' - ' + ISNULL(O.OptVal,''),
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Appointment A
LEFT JOIN (SELECT * FROM Options) O ON O.OptNumVal = A.CalColour
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.ForUserID = UT.UserID AND 'Appointments' = UT.Activity AND ApptType = O.OptVal
where [Date] between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
                    WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
                    WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
                    WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
                    WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
                    WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
                END
and isnull(Held,0) = 1
Group by ForUserID,UT.PeriodType,UT.Quantity,UT.Weight, O.OptVal

UNION ALL

--Actions
SELECT A.AddedByID as [UserID], count(A.ActivityID), 'Actions' + ' - ' + ISNULL(l.Value,''),
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Activity A
LEFT JOIN Lookup l on A.ActivityTypeID = l.LookupID
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.AddedByID = UT.UserID AND 'Actions' = UT.Activity AND ApptType = l.Value
where [A].DateAction between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
                    WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
                    WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
                    WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
                    WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
                    WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
                END
Group by A.AddedByID,UT.PeriodType,UT.Quantity,UT.Weight, l.Value

UNION ALL
--Modules
SELECT U.UserID, count(M.moduleID), 'Modules',
isnull(UT.PeriodType,'Monthly') as [PeriodType],UT.Quantity as Target,UT.Weight
FROM Modules M
LEFT JOIN (SELECT * FROM ModuleAssignees) MA ON M.ModuleID =MA.ModuleID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U ON MA.StaffID = U.Staffid
LEFT JOIN (SELECT * FROM UserTargets) UT ON U.UserID = UT.UserID AND 'Modules' = UT.Activity
where M.EndDate between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
AND Progress = 100
AND U.UserID is not null
GROUP BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL
--Number of Quotes
SELECT CreatedBy, Count(docID), 'Number Of Quotes',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Cost_Estimate_Master A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.CreatedBy = UT.UserID AND 'Number Of Quotes' = UT.Activity
where isnull(RevisedToDoc,0) = 0
AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
AND A.DateCreated Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by CreatedBy,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL
--Value of Quotes
SELECT UT.UserID, cast(round(round(sum(isnull(Value,0)),3),2) as money), 'Value Of Quotes',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Cost_Estimate_Master CEM
LEFT JOIN (SELECT DocID, sum(isnull(Qty,0) * isnull(PriceEx,0) * ((100 - isnull(discperc,0))/100 )) as [Value] FROM Cost_Estimate_Detail WHERE isnull(ComponentOfLineID,0) = 0 Group by DocID) CED ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E ON CEM.Entityid = E.Entityid
LEFT JOIN (SELECT LookupID, Value  as [UserName] FROM Lookup) L ON E.SalesConsID= L.LookupID
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(surname,'') as [UserName] FROM Users) SU ON ltrim(rtrim(L.UserName)) like ltrim(rtrim(SU.UserName))
LEFT JOIN (SELECT * FROM UserTargets) UT ON isnull(SU.UserID,CEM.CreatedBy) = UT.UserID AND 'Value Of Quotes' = UT.Activity
where isnull(RevisedToDoc,0) = 0
AND CEM.DocStatus in ('Accepted', 'Completed'/*,open*/)
AND CEM.DateCreated Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by UT.UserID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL

--Number of Orders

SELECT CreatedBy,count(docID), 'Number Of Orders',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM DEBTOR_Master A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.CreatedBy = UT.UserID AND 'Number Of Orders' = UT.Activity
WHERE
DocType in ('Sales Order', 'Quote')
AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
AND A.DateCreated Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by CreatedBy,UT.PeriodType,UT.Quantity,UT.Weight


UNION ALL

--Value of Orders
SELECT UT.UserID, cast(round(round(sum(isnull(Value,0)),3),2) as money), 'Value Of Orders',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM DEBTOR_Master CEM
LEFT JOIN (SELECT DocID, sum(isnull(Qty,0) * isnull(PriceEx,0) * ((100 - isnull(discperc,0))/100 )) as [Value] FROM DEBTOR_Detail WHERE isnull(ComponentOfLineID,0) = 0 Group by DocID) CED ON CEM.DocID = CED.DocID
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E ON CEM.Entityid = E.Entityid
LEFT JOIN (SELECT LookupID, Value  as [UserName] FROM Lookup) L ON E.SalesConsID = L.LookupID
LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(surname,'') as [UserName] FROM Users) SU ON ltrim(rtrim(L.UserName)) like ltrim(rtrim(SU.UserName ))
LEFT JOIN (SELECT * FROM UserTargets) UT ON isnull(SU.UserID,CEM.CreatedBy) = UT.UserID AND 'Value Of Orders' = UT.Activity
where Docstatus in ('Completed', 'Accepted'/*,open*/)
AND CEM.DateCreated Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by UT.UserID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL
--Timesheet hours
SELECT DeveloperID, Sum(HoursDone), 'Timesheet Hours',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight  
FROM Timesheet A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.DeveloperID = UT.UserID AND 'Timesheet Hours' = UT.Activity
where A.TimesheetDate between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
Group By DeveloperID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL
--New Clients
SELECT EntityCreatorID, Count(EntityID), 'New Clients',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Entity A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.EntityCreatorID = UT.UserID AND 'New Clients' = UT.Activity
where A.DateAdded between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
Group BY EntityCreatorID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL

--Updated Contacts
SELECT U.UserID as EntityCreatorID,Count(EntityContactID), 'Contact Updates',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM EntityContact EC
LEFT JOIN (SELECT * FROM Users) U on U.Username = EC.modifiedby
LEFT JOIN (SELECT * FROM UserTargets) UT ON U.userID = UT.UserID AND 'Contact Updates' = UT.Activity
where EC.DateModified between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
                    WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
                    WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
                    WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
                    WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
                    WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
                END
Group BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight


UNION ALL
--updated Clients
SELECT EntityUpdaterID, Count(EntityID), 'Client Updates',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM Entity A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.EntityUpdaterID = UT.UserID AND 'Client Updates' = UT.Activity
where A.datemodified between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
END
Group BY EntityUpdaterID,UT.PeriodType,UT.Quantity,UT.Weight


UNION ALL

--Added Contacts
SELECT U.UserID as EntityCreatorID,Count(EntityContactID), 'New Contacts',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM EntityContact EC
LEFT JOIN (SELECT * FROM Users) U on U.Username = EC.modifiedby
LEFT JOIN (SELECT * FROM UserTargets) UT ON U.userID = UT.UserID AND 'New Contacts' = UT.Activity
where EC.Dateadded between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
                    WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
                    WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
                    WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
                    WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
                    WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
                END
Group BY U.UserID,UT.PeriodType,UT.Quantity,UT.Weight

UNION ALL

--Project Details Updates
SELECT u.UserID, COUNT(pm.ModifiedBy), 'Project Details Updates',
ISNULL(UT.PeriodType, 'Monthly'), UT.Quantity as Target, UT.Weight
FROM Projects p
LEFT JOIN ProjectModified pm on pm.ProjectID = p.ProjectID
LEFT JOIN Users u ON u.UserID = pm.ModifiedBy
LEFT JOIN (SELECT * FROM UserTargets) UT ON U.userID = UT.UserID AND 'Project Details Updates' = UT.Activity
where pm.DateModified between Cast(@StartDate as Date) AND CASE  isnull(UT.PeriodType,'Monthly')
                    WHEN 'Daily' THEN Cast(DateAdd(HH, 23,@StartDate) as Date)
                    WHEN 'Weekly' THEN Cast(DateAdd(d, 7,@StartDate) as Date)
                    WHEN 'Monthly' THEN Cast(DateAdd(m, 1,@StartDate) as Date)
                    WHEN 'Biannually' THEN Cast(DateAdd(m, 6,@StartDate) as Date)
                    WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1,@StartDate) as Date)
                END

GROUP BY u.UserID,UT.PeriodType, UT.Quantity, UT.Weight

UNION ALL
--GP Details Updates
SELECT SalesRepID,Round(sum(price)-sum(cost),2)  , 'Gross Profit',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM DEBTOR_Master A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.CreatedBy = UT.UserID and  'Gross Profit' = UT.Activity
Left Join (select DocID,Sum(PriceEx) as price,Sum(CostPriceEx) as Cost from  DEBTOR_Detail group by DocID ) AB on AB.DocID=A.DocID
WHERE
DocType in ('Invoice')
AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
AND A.DateCompleted Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight

-- GP Percentage
UNION ALL
SELECT SalesRepID,CASE WHEN sum(price) = 0 THEN Round((((sum(price)-sum(cost))/1)*100),2) ELSE Round((((sum(price)-sum(cost))/sum(price))*100),2) END  , 'Gross Profit Percentage',
isnull(UT.PeriodType,'Monthly'),UT.Quantity as Target,UT.Weight
FROM DEBTOR_Master A
LEFT JOIN (SELECT * FROM UserTargets) UT ON A.CreatedBy = UT.UserID and  'Gross Profit Percentage' = UT.Activity
Left Join (select DocID,Sum(PriceEx) as price,Sum(CostPriceEx) as Cost from  DEBTOR_Detail group by DocID ) AB on AB.DocID=A.DocID
WHERE
DocType in ('Invoice')
AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
AND A.DateCompleted Between Cast(@StartDate as Date) AND
(SELECT CASE  isnull(UT.PeriodType,'Monthly')
WHEN 'Daily' THEN Cast(DateAdd(HH, 23, @StartDate ) as Date)
WHEN 'Weekly' THEN Cast(DateAdd(d, 7, @StartDate ) as Date)
WHEN 'Monthly' THEN Cast(DateAdd(m, 1, @StartDate ) as Date)
WHEN 'Biannually' THEN Cast(DateAdd(m, 6, @StartDate ) as Date)
WHEN 'Annually' THEN Cast(DateAdd(yyyy, 1, @StartDate ) as Date)
END)
Group by SalesRepID,UT.PeriodType,UT.Quantity,UT.Weight

) A
FULL OUTER JOIN (SELECT UserTargetID, UserID,CASE WHEN ISNULL(ApptType,'') = '' THEN Activity ELSE ISNULL(Activity,'') + ' - ' + ISNULL(ApptType,'') END AS Activity, Quantity,Weight,PeriodType,ApptType FROM UserTargets) UT ON A.UserID = UT.UserID AND A.Activity = UT.Activity AND A.PeriodType = UT.PeriodType
LEFT JOIN (SELECT UserId, isnull(Firstname, '') + ' ' + isnull(Surname,'') as [User] FROM Users) U ON isnull(A.UserID,UT.UserID) = U.UserID

left join (select UserID,StaffID from Users) UU
ON U.UserID = UU.UserID
left join Staff s ON s.StaffID = UU.StaffID
Left Join UserReportCategories UR on U.UserID = UR.UserID

WHERE u.UserId is not null AND UT.UserTargetID is Not Null

AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)

Order BY Target desc


SELECT top 5 *
  FROM
    (SELECT p.Activity,
           p.Target,
           p.Actual,
           ROW_NUMBER() OVER(PARTITION BY p.activity
                                 ORDER BY p.target DESC) AS rk
      FROM @Customer_Temp p)s
  
WHERE s.rk = 1
order by Target desc

END
GO