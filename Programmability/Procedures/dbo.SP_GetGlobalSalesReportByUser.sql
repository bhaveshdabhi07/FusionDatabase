SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetGlobalSalesReportByUser]
@DateFrom datetime,
@DateTo datetime,
@UserID nvarchar(max)
AS

--Created By : Freddy Schlechter
--Create Date : 2020-05-13
--Modified By : Freddy Schlechter
--Modified Date : 2020-09-14
--Comments : Changed Logic of all Quotes total to only get latest revision


--DECLARE @DateFrom datetime = '2020-03-01'
--DECLARE @DateTo datetime = '2020-05-12'
--DECLARE @UserID nvarchar(max) = '1,23,34,26,30,31,32,35,36,49,51'

Select
'Totals: ' as [User],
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
AND CM.DocStatus = 'Accepted'
AND ISNULL(CM.SalesRepID,0) > 0
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)) QTS
LEFT JOIN (
SElect
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join (Select 
				MAX(DocID) as DocID,
				MAX(DocNo) as DocNo,
				MAX(DateCompleted) as DateCompleted,
				MAX(SalesRepID) as SalesRepID
			From V_QUOTE_LIST 
			Group By DocNo) CM
ON CD.DocID = CM.DocID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND ISNULL(CM.SalesRepID,0) > 0
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)) QTSALL
ON 1=1
LEFT JOIN
(SElect
COUNT(CM.DocID) as [TotalQuotes]
From COST_ESTIMATE_MASTER CM
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(CM.SalesRepID,0) > 0) QTS2
ON 1=1
LEFT JOIN
(Select
SUM(Round(ISNULL(LD.InitialAmount,0),2)) as [DealsValue],
SUM(ISNULL(LD.QTY,0)) AS [DealQTY],
COUNT(LD.LEadID) as [DealsWon]
From LeadDetails LD
Left Join (SElect MAX(LeadID) as LeadID, MAX([Date]) as [Date] From LeadStatusLog Where CurrentStatus LIKE '%Won%' Group By LeadID) LSL
ON LD.LeadID = LSL.LeadID
Left Join Users U
ON LD.SalesConsID = U.StaffID
Where LSL.Date BETWEEN @DateFrom AND DATEADD(day,1,@DateTo) AND LD.isDeal = 1
AND (CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(LD.SalesConsID,0) > 0) DLS
ON 1=1
LEFT JOIN
(Select
COUNT(LeadID) AS [LeadCount]
From LeadDetails LD
Left Join Users U
ON LD.SalesConsID = U.StaffID
Where DateCreated BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(LD.SalesConsID,0) > 0) LL
ON 1=1
LEFT JOIN
(Select
COUNT(AppointmentID) as [AppCount]
From Appointment A
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,A.userid) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(A.UserID,0) > 0) APP
ON 1=1
LEFT JOIN
(SElect
COUNT(CallLogID) as [CallCount]
From CallLog C
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,C.CreateByID) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(C.CreateByID,0) > 0) CAL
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
AND (CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By CAST(ClockIn as date),UserID) CL
Group By UserID) C) C
LEFT JOIN Users U
ON U.UserID = C.UserID
LEFT JOIN Staff S
ON S.StaffID = U.StaffID
WHERE ISNULL(S.isActive,0) = 1) CLO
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
Where lt.IsMoving = 1 AND lt.[TimeStamp] BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (CharIndex(',' + convert(varchar,uc.UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By lt.[User_clockInId]) L) LOC
ON 1=1
LEFT JOIN
(Select
COUNT(EntityID) as [CustomerCount]
From Entity
Where DateAdded BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (CharIndex(',' + convert(varchar,EntityCreatorID) +',' ,  ',' + @UserID + ',') > 0)
AND ISNULL(EntityCreatorID,0) > 0) ENT
ON 1=1

UNION ALL


Select
ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'') as [User],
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
From Staff S
LEFT JOIN
(SElect
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join COST_ESTIMATE_MASTER CM
ON CD.DocID = CM.DocID
Left Join Users U
ON CM.SalesRepID = U.UserID
Left Join Staff S
On U.StaffID = S.StaffID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)
AND CM.DocStatus = 'Accepted'
Group By S.StaffID) QTS
ON CAST(S.StaffID as varchar) = QTS.StaffID
LEFT JOIN (
SElect
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
Sum(round(PriceEx * Qty * ((100 - isnull(Discperc,0)) /100 )  * (1 + isnull(HandlingFeePerc,0)/100),2)) as [TotalSales]
From COST_ESTIMATE_DETAIL CD
Left Join (Select 
				MAX(DocID) as DocID,
				MAX(DocNo) as DocNo,
				MAX(DateCompleted) as DateCompleted,
				MAX(SalesRepID) as SalesRepID
			From V_QUOTE_LIST 
			Group By DocNo) CM
ON CD.DocID = CM.DocID
Left Join Users U
ON CM.SalesRepID = U.UserID
Left Join Staff S
On U.StaffID = S.StaffID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)
AND (CharIndex(',' + convert(varchar,CM.SalesRepID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID
) QTSALL
ON CAST(S.StaffID as varchar) = QTSALL.StaffID
LEFT JOIN
(SElect
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
COUNT(CM.DocID) as [TotalQuotes]
From COST_ESTIMATE_MASTER CM
Left Join Users U
ON CM.SalesRepID = U.UserID
Left Join Staff S
On U.StaffID = S.StaffID
Where CM.DateCompleted BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,CM.CreatedBy) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) QTS2
ON CAST(S.StaffID as varchar) = QTS2.StaffID
LEFT JOIN
(Select
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
SUM(Round(LD.InitialAmount,2)) as [DealsValue],
SUM(LD.QTY) AS [DealQTY],
ISNULL(COUNT(LD.LEadID),0) as [DealsWon]
From LeadDetails LD
Left Join (SElect MAX(LeadID) as LeadID, MAX([Date]) as [Date] From LeadStatusLog Where CurrentStatus LIKE '%Won%' Group By LeadID) LSL
ON LD.LeadID = LSL.LeadID
Left Join Staff S
ON LD.SalesConsID = S.StaffID
Left Join Users U
ON S.StaffID = U.StaffID
Where LSL.Date BETWEEN @DateFrom AND DATEADD(day,1,@DateTo) AND LD.IsDeal = 1
AND (CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) DLS
ON CAST(S.StaffID as varchar) = DLS.StaffID
LEFT JOIN
(Select
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
ISNULL(COUNT(LeadID),0) AS [LeadCount]
From LeadDetails LD
Left Join Staff S
ON LD.SalesConsID = S.StaffID
Left Join Users U
ON S.StaffID = U.StaffID
Where LD.DateCreated BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) LL
ON CAST(S.StaffID as varchar) = LL.StaffID
LEFT JOIN
(Select
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
COUNT(AppointmentID) as [AppCount]
From Appointment A
Left Join Users U
ON A.userid = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Where [Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,A.userid) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) APP
ON CAST(S.StaffID as varchar) = APP.StaffID
LEFT JOIN
(SElect
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
COUNT(CallLogID) as [CallCount]
From CallLog C
Left Join Users U
ON C.CreateByID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Where C.[Date] BETWEEN @DateFrom AND DATEADD(day,1,@DateTo)
AND (CharIndex(',' + convert(varchar,C.CreateByID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) CAL
ON CAST(S.StaffID as varchar) = CAL.StaffID
LEFT JOIN
(SELECT
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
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
AND (CharIndex(',' + convert(varchar,UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By CAST(ClockIn as date),UserID) CL
Group By UserID) C) C
LEFT JOIN Users U
ON U.UserID = C.UserID
LEFT JOIN Staff S
ON S.StaffID = U.StaffID
WHERE ISNULL(S.isActive,0) = 1
Group By S.StaffID) CLO
ON CAST(S.StaffID as varchar) = CLO.StaffID
LEFT JOIN
(SELECT
ISNULL(CAST(L.StaffID as varchar),'None') as [StaffID],
SUM(ROUND(([MAX]-[MIN])/1000,2)) AS [ODOReading]
FROM
(Select
MAX(Odometer) AS MAX,
MIN(Odometer) AS MIN,
--[User_clockInId],
S.StaffID
From LocationTracker LC
Left Join User_clockIn UC
ON LC.User_clockInId = UC.ID
Left Join USers U
ON UC.UserID = U.UserID
Left Join Staff S
ON U.StaffID = S.StaffID
Where IsMoving = 1 AND [TimeStamp] BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (CharIndex(',' + convert(varchar,UC.UserID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) L
Group By L.StaffID )LOC
ON CAST(S.StaffID as varchar) = LOC.StaffID
LEFT JOIN
(Select
ISNULL(CAST(S.StaffID as varchar),'None') as [StaffID],
COUNT(EntityID) as [CustomerCount]
From Entity E
Left Join Users U
ON E.EntityCreatorID = U.USerID
Left Join Staff S
ON U.StaffID = S.StaffID
Where DateAdded BETWEEN CAST(@DateFrom AS DATE) AND CAST(DATEADD(day,1,@DateTo) as date)
AND (CharIndex(',' + convert(varchar,E.EntityCreatorID) +',' ,  ',' + @UserID + ',') > 0)
Group By S.StaffID) ENT
ON CAST(S.StaffID as varchar) = ENT.StaffID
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