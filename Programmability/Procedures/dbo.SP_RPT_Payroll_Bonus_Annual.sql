SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_RPT_Payroll_Bonus_Annual] (@StartDate DateTime, @EndDate DateTime, @StaffIDArray varchar(8000), @JobDepartmentIDArray varchar(8000), @DivisionIDArray varchar(8000))
AS

--Created by : Hal Fynn
--Created date : 2017/11/03 15:23
--Last modified by : Bhavesh Dabhi
--Last modified : 2020/07/14 19:08
--Comments : resolved issue of date filter


DECLARE @StartDateLoc as DateTime = @StartDate
DECLARE @EndDateLoc as DateTime = @EndDate
DECLARE @StaffIDArrayLoc as varchar(8000) = @StaffIDArray
DECLARE @JobDepartmentIDArrayLoc as varchar(8000) = @JobDepartmentIDArray
DECLARE @DivisionIDArrayLoc as varchar(8000) = @DivisionIDArray
--SET @StartDate ='2020-03-01 00:00:00' --{startdate}
--SET @EndDate = '2020-09-09 00:00:00' --{enddate}
--SET @StaffIDArray = '0'
--SET @JobDepartmentIDArray = '0'
--SET @DivisionIDArray = '0'


DECLARE @Count as bigint
DECLARE @SSQL as varchar(8000)
DECLARE @FinStartMonth as varchar(2)
DECLARE @FinStartDay as varchar(2)

SET ANSI_WARNINGS OFF
SET NOCOUNT ON

SET @FinStartMonth = (SELECT Top 1 CONVERT(varchar,Month(isnull(custvalue, GETDATE() ))) FROM CRMSetup where [Description] like 'GenAccSettings' AND [Variable] like 'FinStartDate')
SET @FinStartDay = (SELECT Top 1 CONVERT(varchar,day(isnull(custvalue, GETDATE() ))) FROM CRMSetup where [Description] like 'GenAccSettings' AND [Variable] like 'FinStartDate')
SET @StartDateLoc = CONVERT(varchar, year(@StartDateLoc)) + '/' + @FinStartMonth + '/'+ @FinStartDay
IF CONVERT(varchar, year(@EndDateLoc)) + '/' + @FinStartMonth + '/'+ @FinStartDay < @EndDateLoc
BEGIN
SET @EndDateLoc  = CONVERT(varchar, year(@EndDateLoc) +1 ) + '/' + @FinStartMonth + '/'+ @FinStartDay
END
ELSE
SET @EndDateLoc  = CONVERT(varchar, year(@EndDateLoc)) + '/' + @FinStartMonth + '/'+ @FinStartDay



IF OBJECT_ID(N'tempdb..#BSTemp', N'U') IS NOT NULL
BEGIN
DROP TABLE #BSTemp
END

SET @Count = 0
CREATE TABLE #BSTemp
(
[ID] varchar(8000),
[StaffID] Int,
[DivisionID] Int,
[JobDepartmentID] Int,
[Staff No.] Varchar(500),
[Staff Name] varchar(1000),
[Division] varchar(4000),
[Business Unit] varchar(4000)
)

WHILE @Count < datediff(year, @StartDateLoc ,@EndDateLoc)
BEGIN
SET @SSQL = (SELECT ' ALTER  TABLE #BSTemp ADD ['  + convert(varchar,Year(dateadd(year,@Count,@StartDateLoc )))  + '] money')
EXEC (@SSQL)
SET @Count = @Count + 1
END

DECLARE @Data as Table
(
ID INT identity (1,1),
[StaffID] bigint,
[DivisionID] bigint,
[JobDepartmentID] bigint,
[Staff No.] Varchar(500),
[Staff Name] varchar(1000),
[Division] varchar(4000),
[Business Unit] varchar(4000),
[BonusAmt] money,
[Date Paid] datetime
)

INSERT INTO @Data (Staffid, [JobDepartmentID], [DivisionID], [Staff No.], [Staff Name] ,[Division], [Business Unit] , BonusAmt, [Date Paid] )
SELECT  P.StaffID , isnull(JD.LookupID,0) ,isnull(P.DivisionID,0)  ,S.StaffNum, S.Staffname, isnull(LD.Value,'None'), isnull(JD.Value,'None'), sum(isnull(PE.Amount,0)) , convert(varchar,year(P.DatePaid)) +'/' +  convert(varchar,month(P.DatePaid)) +'/15'
FROM AccPayrollEarnings PE
LEFT JOIN AccPayrollItem I
ON PE.StockID = I.PayrollItemID
LEFT JOIN (SELECT * FROM AccPayroll ) P
ON PE.DocID = P.DocID
LEFT JOIN (SELECT StaffID, StaffNum, isnull(Firstname,'') + ' ' +isnull(Surname,'') as [Staffname] FROM Staff) S
ON P.StaffID = S.StaffID
LEFT JOIN Lookup JD
ON P.BusinessUnitID = JD.LookupID
LEFT JOIN Lookup LD
ON P.DivisionID = LD.LookupID
WHERE I.ItemDescription like '%Bonus%'
AND isnull(PE.Amount,0) <> 0
AND CAST(P.DatePaid as DATE) between CAST(@StartDateLoc as DATE) AND CAST(@EndDateLoc as DATE)
AND (isnull(@StaffIDArrayLoc,0) = '' OR @StaffIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffIDArrayLoc + ',') > 0  )
AND (isnull(@JobDepartmentIDArrayLoc,'') = '' OR @JobDepartmentIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,isnull(I.JobDepartmentID,P.BusinessUnitID )) +',' ,  ',' + @JobDepartmentIDArrayLoc + ',') > 0)
AND (isnull(@DivisionIDArrayLoc,'') = '' OR @DivisionIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,P.DivisionID) +',' ,  ',' + @DivisionIDArrayLoc + ',') > 0)
GROUP BY  P.StaffID , JD.LookupID,isnull(P.DivisionID,0),S.StaffNum, S.Staffname, isnull(LD.Value,'None'),isnull(JD.Value,'None'), convert(varchar,year(P.DatePaid)) +'/' +  convert(varchar,month(P.DatePaid)) +'/15'
ORDER BY Staffname , isnull(JD.Value,'None')

--Populate y-axis of report table
INSERT INTO #BSTemp ([ID], [StaffID], [DivisionID], [JobDepartmentID]  ,[Staff No.],[Staff Name],[Division], [Business Unit])
SELECT distinct convert(varchar,[StaffID]) + '#' + convert(varchar,isnull([JobDepartmentID],0)) as [ID], [StaffID],[DivisionID], [JobDepartmentID],[Staff No.],[Staff Name],[Division],[Business Unit] FROM @Data
ORDER BY [Staff Name],[Business Unit]

SET @Count = 0
WHILE @Count < (SELECT isnull(Max(ID),0) FROM @Data )
BEGIN
SET @Count = @Count + 1
SET @SSQL = ( SELECT ' UPDATE #BSTemp SET ['  + convert(varchar,year(Dateadd(year, Floor(datediff(month,@StartDateLoc, [Date Paid]) /12.0), @StartdateLoc)))  + ']  =   isnull(['  + + convert(varchar,year(Dateadd(year, Floor(datediff(month,@StartDateLoc,[Date paid]) /12.0), @StartdateLoc)))  + '],0)  + (' +  convert(varchar(100),isnull([BonusAmt],0)) + ') ' +
' WHERE DivisionID = ' + convert(varchar,DivisionID )  + '  AND JobDepartmentID = ' + convert(varchar,JobDepartmentID )  + ' AND StaffID = ' + convert(varchar,isnull(StaffID,0) )  
FROM @Data where ID = @Count)

EXEC    (@SSQL)
END

ALTER TABLE #BSTemp  DROP Column staffID, JobDepartmentID, DivisionID

SELECT * FROM #BSTemp
ORDER BY [Staff Name]

DROP TABLE #BSTemp

SET ANSI_WARNINGS ON
SET NOCOUNT OFF
GO