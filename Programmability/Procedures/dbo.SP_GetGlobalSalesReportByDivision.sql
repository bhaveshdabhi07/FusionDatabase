SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetGlobalSalesReportByDivision]
@DateFrom datetime,
@DateTo datetime,
@DivisionID NVARCHAR(MAX)
AS

--Created By : Freddy Schlechter
--Create Date : 2020-05-13
--Modified By : Freddy Schlechter
--Modified Date : 2020-09-14
--Comments : Changed All Quotes Total to just get Latest Revision 


--DECLARE @DateFrom datetime = '2020-08-01'
--DECLARE @DateTo datetime = '2020-08-31'
--DECLARE @DivisionID nvarchar(max) = '23040'

Select
'Totals: ' as Division,
ISNULL(QTS.[TotalSales],0) as TotalSales,
ISNULL(QTSALL.TotalSales,0) as [AllQuotesTotals],
ISNULL(DLS.DealsValue,0) as [ValueofDeals],
ISNULL(QTS2.[TotalQuotes],0) as [QuotesCreated],
ISNULL(DLS.DealQTY,0) as [QTYfromDeals],
ISNULL(LL.LeadCount,0) as [LeadsAssigned],
ISNULL(DLS.DealsWon,0) as [WonDeals],
CASE WHEN ISNULL(LL.LeadCount,0) = 0 THEN 0 ELSE ISNULL(ROUND(((CONVERT(float,DLS.DealsWon)/CONVERT(float,LL.LeadCount)) * 100),2),0) END AS [HitWinConversionRatio],
ISNULL(APP.AppCount,0) as [Appointments],
ISNULL(CAL.CallCount,0) as [CallsLogged],
ISNULL(CLO.TotalHours,0) as [HoursLogged],
ISNULL(LOC.[ODOReading],0) as [KMsLogged],
ISNULL(ENT.CustomerCount,0) AS [NewCustomers]
From (
SElect
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join COST_ESTIMATE_MASTER CM
ON CD.DocID = CM.DocID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CM.DocStatus = 'Accepted'
AND ISNULL(CM.DivisionID,0) > 0) QTS
LEFT JOIN (
SElect
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join (Select 
				MAX(DocID) as DocID,
				MAX(DocNo) as DocNo,
				MAX(DateCompleted) as DateCompleted,
				MAX(SalesRepID) as SalesRepID,
				MAX(DivisionID) as DivisionId
			From V_QUOTE_LIST 
			Group By DocNo) CM
ON CD.DocID = CM.DocID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(CM.DivisionID,0) > 0
) QTSALL
ON 1=1

LEFT JOIN
(SElect
COUNT(CM.DocID) as [TotalQuotes]
From COST_ESTIMATE_MASTER CM
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(CM.DivisionID,0) > 0) QTS2
ON 1=1
LEFT JOIN
(Select
SUM(Round(ISNULL(LD.InitialAmount,0),2)) as [DealsValue],
SUM(ISNULL(LD.QTY,0)) AS [DealQTY],
COUNT(LD.LEadID) as [DealsWon]
From LeadDetails LD
Left Join (SElect MAX(LeadID) as LeadID, MAX([Date]) as [Date] From LeadStatusLog Where CurrentStatus LIKE '%Won%' Group By LeadID) LSL
ON LD.LeadID = LSL.LeadID
Where LSL.Date BETWEEN @DateFrom AND DATEADD(day,1,@DateTo) AND LD.isDeal = 1
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(LD.DivisionID,0) > 0) DLS
ON 1=1
LEFT JOIN
(Select
COUNT(LeadID) AS [LeadCount]
From LeadDetails LD
Where DateCreated BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(LD.DivisionID,0) > 0) LL
ON 1=1
LEFT JOIN
(Select
COUNT(AppointmentID) as [AppCount]
From Appointment A
Left Join Users U
ON A.userid = U.UserID
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(U.DefaultdivisionID,0) > 0) APP
ON 1=1
LEFT JOIN
(SElect
COUNT(CallLogID) as [CallCount]
From CallLog C
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,C.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(C.DivID,0) > 0) CAL
ON 1=1
LEFT JOIN
(SELECT
SUM(CAST(C.TotalHours as float)) as TotalHours
FROM (Select
C.UserID,
[TotalHours]
FROM
(Select
SUM(CL.[Hours]) as [TotalHours],
CL.UserID
From(
Select
SUM(DATEDIFF(HOUR,ClockIN,ClockOUT)) as [Hours],
CAST(ClockIn as date) as [Date],
UserID as [UserID]
From User_clockIn
Where CAST(ClockIn AS DATE) between CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) AS DATE)
Group By CAST(ClockIn as date),UserID) CL
Group By UserID) C) C
LEFT JOIN Users U
ON U.UserID = C.UserID
LEFT JOIN Staff S
ON S.StaffID = U.StaffID
WHERE ISNULL(S.isActive,0) = 1
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(U.DefaultdivisionID,0) > 0) CLO
ON 1=1
LEFT JOIN
(SELECT
SUM(ROUND(([MAX]-[MIN])/1000,2)) AS [ODOReading]
FROM
(Select
MAX(lt.Odometer) AS MAX,
MIN(lt.Odometer) AS MIN,
lt.[User_clockInId]
From LocationTracker lt
Join User_clockIn uc on lt.User_clockInId = uc.ID
Join Users u on uc.UserID = u.UserID
Where lt.IsMoving = 1 AND lt.[TimeStamp] BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,u.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By lt.[User_clockInId]) L) LOC
ON 1=1
LEFT JOIN
(Select
COUNT(EntityID) as [CustomerCount]
From Entity
left Join Users u on EntityCreatorID = u.UserID
Where DateAdded BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(EntityCreatorID,0) > 0) ENT
ON 1=1

UNION ALL


Select
ISNULL(S.Value,'none') as Division,
ISNULL(QTS.[TotalSales],0) as TotalSales,
ISNULL(QTSALL.TotalSales,0) as [AllQuotesTotals],
ISNULL(DLS.DealsValue,0) as [ValueofDeals],
ISNULL(QTS2.[TotalQuotes],0) as [QuotesCreated],
ISNULL(DLS.DealQTY,0) as [QTYfromDeals],
ISNULL(LL.LeadCount,0) as [LeadsAssigned],
ISNULL(DLS.DealsWon,0) as [WonDeals],
CASE WHEN ISNULL(LL.LeadCount,0) = 0 THEN 0 ELSE ISNULL(ROUND(((CONVERT(float,DLS.DealsWon)/CONVERT(float,LL.LeadCount)) * 100),2),0) END AS [HitWinConversionRatio],
ISNULL(APP.AppCount,0) as [Appointments],
ISNULL(CAL.CallCount,0) as [CallsLogged],
ISNULL(CLO.TotalHours,0) as [HoursLogged],
ISNULL(LOC.[ODOReading],0) as [KMsLogged],
ISNULL(ENT.CustomerCount,0) AS [NewCustomers]
From (Select * From Lookup where Class = 'Divisions') S
LEFT JOIN
(SElect
ISNULL(CAST(L.LookupID as varchar),'None') as [DivisionID],
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join COST_ESTIMATE_MASTER CM
ON CD.DocID = CM.DocID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON CM.DivisionID = L.LookupID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND CM.DocStatus = 'Accepted'
Group By L.LookupID) QTS
ON CAST(S.LookupID as varchar) = QTS.[DivisionID]
LEFT JOIN (
SElect
ISNULL(CAST(L.LookupID as varchar),'None') as [DivisionID],
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join (Select 
				MAX(DocID) as DocID,
				MAX(DocNo) as DocNo,
				MAX(DateCompleted) as DateCompleted,
				MAX(SalesRepID) as SalesRepID,
				MAX(DivisionID) as DivisionID
			From V_QUOTE_LIST 
			Group By DocNo) CM
ON CD.DocID = CM.DocID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON CM.DivisionID = L.LookupID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND ISNULL(CM.DivisionID,0) > 0
Group By L.LookupID
) QTSALL
ON CAST(S.LookupID as varchar) = QTSALL.[DivisionID]
LEFT JOIN
(SElect
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
COUNT(CM.DocID) as [TotalQuotes]
From COST_ESTIMATE_MASTER CM
Left Join (Select * From Lookup where Class = 'Divisions') L
ON CM.DivisionID = L.LookupID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,CM.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) QTS2
ON CAST(S.LookupID as varchar) = QTS2.Division
LEFT JOIN
(Select
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
SUM(Round(LD.InitialAmount,2)) as [DealsValue],
SUM(LD.QTY) AS [DealQTY],
ISNULL(COUNT(LD.LEadID),0) as [DealsWon]
From LeadDetails LD
Left Join (SElect MAX(LeadID) as LeadID, MAX([Date]) as [Date] From LeadStatusLog Where CurrentStatus LIKE '%Won%' Group By LeadID) LSL
ON LD.LeadID = LSL.LeadID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON LD.DivisionID = L.LookupID
Where LSL.Date BETWEEN @DateFrom AND DATEADD(day,1,@DateTo) AND LD.IsDeal = 1
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) DLS
ON CAST(S.LookupID as varchar) = DLS.Division
LEFT JOIN
(Select
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
ISNULL(COUNT(LeadID),0) AS [LeadCount]
From LeadDetails LD
Left Join (Select * From Lookup where Class = 'Divisions') L
ON LD.DivisionID = L.LookupID
Where LD.DateCreated BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,LD.DivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) LL
ON CAST(S.LookupID as varchar) = LL.Division
LEFT JOIN
(Select
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
COUNT(AppointmentID) as [AppCount]
From Appointment A
Left Join Users U
ON A.userid = U.UserID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON U.DefaultdivisionID = L.LookupID
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) APP
ON CAST(S.LookupID as varchar) = APP.Division
LEFT JOIN
(SElect
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
COUNT(CallLogID) as [CallCount]
From CallLog C
Left Join (Select * From Lookup where Class = 'Divisions') L
ON C.DivID = L.LookupID
Where C.[Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,C.DivID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) CAL
ON CAST(S.LookupID as varchar) = CAL.Division
LEFT JOIN
(SELECT
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
SUM(CAST(C.TotalHours as float)) as TotalHours
FROM (Select
C.UserID,
[TotalHours]
FROM
(Select
SUM(CL.[Hours]) as [TotalHours],
CL.UserID
From(
Select
SUM(DATEDIFF(HOUR,ClockIN,ClockOUT)) as [Hours],
CAST(ClockIn as date) as [Date],
UserID as [UserID]
From User_clockIn
Where CAST(ClockIn AS DATE) between CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) AS DATE)
Group By CAST(ClockIn as date),UserID) CL
Group By UserID) C) C
LEFT JOIN Users U
ON U.UserID = C.UserID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON U.DefaultdivisionID = L.LookupID
WHERE (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) CLO
ON CAST(S.LookupID as varchar) = CLO.Division
LEFT JOIN
(SELECT
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
SUM(ROUND(([MAX]-[MIN])/1000,2)) AS [ODOReading]
FROM
(Select
MAX(Odometer) AS MAX,
MIN(Odometer) AS MIN,
[User_clockInId],
L.LookupID
From LocationTracker LC
Left Join User_clockIn UC
ON LC.User_clockInId = UC.ID
Left Join USers U
ON UC.UserID = U.UserID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON U.DefaultdivisionID = L.LookupID
Where IsMoving = 1 AND [TimeStamp] BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
AND UC.ID IS NOT NULL
Group By L.LookupID,[User_clockInId]) L
Group By L.LookupID )LOC
ON CAST(S.LookupID as varchar) = LOC.Division
LEFT JOIN
(Select
ISNULL(CAST(L.LookupID as varchar),'None') as Division,
COUNT(EntityID) as [CustomerCount]
From Entity E
Left Join Users U
ON E.EntityCreatorID = U.UserID
Left Join (Select * From Lookup where Class = 'Divisions') L
ON U.DefaultdivisionID = L.LookupID
Where DateAdded BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (@DivisionID IS NULL OR CharIndex(',' + convert(varchar,U.DefaultdivisionID) +',' ,  ',' + @DivisionID + ',') > 0)
Group By L.LookupID) ENT
ON CAST(S.LookupID as varchar) = ENT.Division
WHERE QTS.[TotalSales] > 0 OR
DLS.DealsValue > 0 OR
QTS2.[TotalQuotes] > 0 OR
DLS.DealQTY > 0 OR
LL.LeadCount > 0 OR
DLS.DealsWon > 0 OR
(DLS.DealsWon/LL.LeadCount) * 100 > 0 OR
APP.AppCount > 0 OR
CAL.CallCount > 0 OR
CLO.TotalHours > 0 OR
LOC.[ODOReading] > 0 OR
ENT.CustomerCount > 0
GO