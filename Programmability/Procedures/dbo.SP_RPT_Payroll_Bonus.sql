SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_RPT_Payroll_Bonus] (@StartDate DateTime, @EndDate DateTime, @StaffIDArray varchar(8000), @JobDepartmentIDArray varchar(8000), @DivisionIDArray varchar(8000))  
AS  
  
--Created by  : Hal Fynn  
--Created date  : 2017/10/25 16:53  
--Last modified by : Bhavesh Dabhi  
--Last modified  : 2020/07/14 19:08  
--Comments   : resolved issue of date filter  
  

DECLARE @StartDateLoc as DateTime = @StartDate
DECLARE @EndDateLoc as DateTime  = @EndDate
DECLARE @StaffIDArrayLoc varchar(8000) = @StaffIDArray 
DECLARE @JobDepartmentIDArrayLoc as varchar(8000) = @JobDepartmentIDArray  
DECLARE @DivisionIDArrayLoc as varchar(8000) = @DivisionIDArray
--SET @StartDateLoc ='2021-03-01 00:00:00' --{startdate}  
--SET @EndDateLoc = '2021-05-12 00:00:00' --{enddate}  
--SET @StaffIDArrayLoc = N'0'
--SET @JobDepartmentIDArrayLoc = N'0'
--SET @DivisionIDArrayLoc =N'0'
 
  
DECLARE @Count as int  
DECLARE @SSQL as varchar(8000)  
  
SET ANSI_WARNINGS OFF  
SET NOCOUNT ON   
  
SET @EndDate = convert(varchar,@EndDate,111) + ' 23:59:59'  
  
IF OBJECT_ID(N'tempdb..#BSTemp', N'U') IS NOT NULL   
BEGIN  
 DROP TABLE #BSTemp  
END  
  
SET @Count = 0  
CREATE TABLE #BSTemp   
(  
[ID] varchar(500),  
[StaffID] Int,  
[DivisionID] Int,  
[JobDepartmentID] Int,  
[Staff No.] Varchar(500),  
[Staff Name] varchar(1000),  
[Division] varchar(4000),  
[Paying Business Unit] varchar(4000),  
[Current Business Unit] varchar(4000)  
)  
  
  
WHILE @Count < datediff(month, @StartDateLoc ,@EndDateLoc ) +1  
BEGIN  
 SET @SSQL =   
 (SELECT ' ALTER  TABLE #BSTemp ADD [' +  CASE Month(dateadd(Month,@Count,@StartDateLoc))   
 WHEN 1 THEN 'Jan'  
 WHEN 2 THEN 'Feb'  
 WHEN 3 THEN 'Mar'  
 WHEN 4 THEN 'Apr'  
 WHEN 5 THEN 'May'  
 WHEN 6 THEN 'Jun'  
 WHEN 7 THEN 'Jul'  
 WHEN 8 THEN 'Aug'  
 WHEN 9 THEN 'Sep'  
 WHEN 10 THEN 'Oct'  
 WHEN 11 THEN 'Nov'  
 WHEN 12 THEN 'Dec'  
 END + ' ' + convert(varchar,Year(dateadd(Month,@Count,@StartDateLoc )))  + '] money')  
 EXEC (@SSQL)  
 SET @Count = @Count + 1  
END  
  
DECLARE @Data as Table  
(  
ID INT identity (1,1),  
[StaffID] int,  
[DivisionID] int,  
[JobDepartmentID] int,  
[Staff No.] Varchar(500),  
[Staff Name] varchar(1000),  
[Division] varchar(4000),  
[Paying Business Unit] varchar(4000),  
[Current Business Unit] varchar(4000),  
[BonusAmt] money,  
[Date Paid] datetime  
)  
  
  
INSERT INTO @Data (Staffid, [JobDepartmentID], [DivisionID], [Staff No.], [Staff Name] ,[Division], [Paying Business Unit],[Current Business Unit] , BonusAmt, [Date Paid] )  
SELECT  P.StaffID , isnull(JD.LookupID,0) as [JobDeptID],isnull(P.DivisionID,0)  ,S.StaffNum, S.Staffname, isnull(LD.Value,'None'), isnull(JD.Value,'Not set'),isnull(JCD.Value,'Not set'), sum(isnull(PE.Amount,0)) , convert(varchar,year(P.DatePaid)) +'/' +
  convert(varchar,month(P.DatePaid)) +'/15'  
FROM AccPayrollEarnings PE  
LEFT JOIN (SELECT * FROM AccPayrollItem) I   
 ON PE.StockID = I.PayrollItemID   
LEFT JOIN (SELECT * FROM AccPayroll ) P  
 ON PE.DocID = P.DocID   
LEFT JOIN (SELECT StaffID, StaffNum, isnull(Firstname,'') + ' ' +isnull(Surname,'') as [Staffname], Jobdepartment  FROM Staff) S  
 ON P.StaffID = S.StaffID   
LEFT JOIN Lookup JD  
 ON (I.JobDepartmentID = JD.LookupID ) OR (ISNULL(I.JobDepartmentID,0) = 0 AND P.BusinessUnitID = JD.LookupID )  
LEFT JOIN Lookup JCD  
 ON S.JobDepartment = JCD.LookupID   
LEFT JOIN Lookup LD  
 ON P.DivisionID = LD.LookupID  
WHERE I.ItemDescription like '%Bonus%'  
AND isnull(PE.Amount,0) <> 0  
AND CAST(P.DatePaid as DATE) between CAST(@StartDateLoc as DATE) AND CAST(@EndDateLoc as DATE)   
AND (isnull(@StaffIDArrayLoc,'') = '' OR @StaffIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,S.StaffID) +',' ,  ',' + @StaffIDArrayLoc + ',') > 0  )  
AND (isnull(@JobDepartmentIDArrayLoc,'') = '' OR @JobDepartmentIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,JD.LookupID ) +',' ,  ',' + @JobDepartmentIDArrayLoc + ',') > 0 OR  CharIndex( ',' + convert(varchar,JCD.LookupID ) +',' ,  ',' + @JobDepartmentIDArrayLoc + ',') > 0)  
AND (isnull(@DivisionIDArrayLoc,'') = '' OR @DivisionIDArrayLoc = '0' OR  CharIndex( ',' + convert(varchar,P.DivisionID) +',' ,  ',' + @DivisionIDArrayLoc + ',') > 0)  
GROUP BY  P.StaffID , JD.LookupId,isnull(P.DivisionID,0),S.StaffNum, S.Staffname, isnull(LD.Value,'None'),isnull(JD.Value,'Not set'),isnull(JCD.Value,'Not set'), convert(varchar,year(P.DatePaid)) +'/' +  convert(varchar,month(P.DatePaid)) +'/15'  
ORDER BY Staffname , isnull(JD.Value,'Not set')  
  
  
--Populate y-axis of report table  
INSERT INTO #BSTemp ([ID], [StaffID], [DivisionID], [JobDepartmentID]  ,[Staff No.],[Staff Name],[Division], [Paying Business Unit], [Current Business Unit])  
SELECT distinct convert(varchar,[StaffID]) + '#' + convert(varchar,[JobDepartmentID]) as [ID], [StaffID],[DivisionID], [JobDepartmentID],[Staff No.],[Staff Name],[Division],[Paying Business Unit], [Current Business Unit] FROM @Data  
ORDER BY [Staff Name],[Paying Business Unit]  
  
  
SET @Count = 0  
WHILE @Count < (SELECT isnull(Max(ID),0) FROM @Data )  
BEGIN  
 SET @Count = @Count + 1  
 SET @SSQL = ( SELECT ' UPDATE #BSTemp SET [' +    
     CASE Month([Date Paid])    
     WHEN 1 THEN 'Jan'  
     WHEN 2 THEN 'Feb'  
     WHEN 3 THEN 'Mar'  
     WHEN 4 THEN 'Apr'  
     WHEN 5 THEN 'May'  
     WHEN 6 THEN 'Jun'  
     WHEN 7 THEN 'Jul'  
     WHEN 8 THEN 'Aug'  
     WHEN 9 THEN 'Sep'  
     WHEN 10 THEN 'Oct'  
     WHEN 11 THEN 'Nov'  
     WHEN 12 THEN 'Dec'  
     END + ' '  + convert(varchar,Year([Date Paid])) + ']  = ' + convert(varchar, isnull([BonusAmt],0)) +   
     ' WHERE DivisionID = ' + convert(varchar,DivisionID )  + '  AND JobDepartmentID = ' + convert(varchar,JobDepartmentID )  + '   AND StaffID = ' + convert(varchar,isnull(StaffID,0) )    
     FROM @Data where ID = @Count)  
 EXEC  (@SSQL)  
END  
  
ALTER TABLE #BSTemp  DROP Column staffID, JobDepartmentID, DivisionID  
  
SELECT * FROM #BSTemp   
ORDER BY [Staff Name]  
  
DROP TABLE #BSTemp   
  
SET ANSI_WARNINGS ON  
SET NOCOUNT OFF
GO