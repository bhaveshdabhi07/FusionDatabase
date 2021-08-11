SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



Create Procedure [dbo].[SP_GetStoreQmanAverageTime]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@RegionID int,
@Store varchar(500),
@Type int,
@StartDate datetime,
@EndDate datetime
AS
BEGIN

IF(@Type = 1)
BEGIN
	SELECT * 
	FROM(
		SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.AverageTime END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.AverageTime END desc
									  ) AS 'RowNumber',  * 
		FROM(
			SELECT 
				(RIGHT('0' + CAST(
				(SUM(((LEFT(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(WaitingTime)),
				 CHARINDEX(':',SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(pt.WaitingTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.WaitingTime), CHARINDEX(':',REVERSE(pt.WaitingTime))-1)))) / Count(*))
				 / 3600 AS VARCHAR),2) + ':' + 
				RIGHT('0' + CAST((
				(SUM(((LEFT(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(pt.WaitingTime)),
				 CHARINDEX(':',SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(pt.WaitingTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.WaitingTime), CHARINDEX(':',REVERSE(pt.WaitingTime))-1)))) / Count(*))
				 / 60) % 60 AS VARCHAR),2)+ ':' + 
				RIGHT('0' + CAST(
				(SUM(((LEFT(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(pt.WaitingTime)),
				 CHARINDEX(':',SUBSTRING(pt.WaitingTime, CHARINDEX(':',pt.WaitingTime)+1,LEN(pt.WaitingTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.WaitingTime), CHARINDEX(':',REVERSE(pt.WaitingTime))-1)))) / Count(*))
				 % 60 AS VARCHAR),2)) as AverageTime,
				pt.Store
				from Perx_Tickets pt
				JOIN Lookup l on pt.Store = l.Value and l.Class = 'jobdepartment'
				JOIN Lookup ll on l.TempID = ll.LookupID
				where 
				(@RegionID is null OR ll.LookupID = @RegionID) AND
				(@Store is null OR pt.Store = @Store) AND
				(@StartDate is null OR Convert(date,TransactionDate) >= Convert(date,@StartDate)) AND (@EndDate is null OR Convert(date,TransactionDate) <= Convert(date,@EndDate))
				group by ll.Value,ll.LookupID,pt.Store

			) B
		)C
		
		WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)


END
ELSE
BEGIN
	SELECT * 
	FROM(
		SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.AverageTime END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.AverageTime END desc
									  ) AS 'RowNumber',  * 
		FROM(
			SELECT 
				(RIGHT('0' + CAST(
				(SUM(((LEFT(pt.ServeTime, CHARINDEX(':',pt.ServeTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(ServeTime)),
				 CHARINDEX(':',SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(pt.ServeTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.ServeTime), CHARINDEX(':',REVERSE(pt.ServeTime))-1)))) / Count(*))
				 / 3600 AS VARCHAR),2) + ':' + 
				RIGHT('0' + CAST((
				(SUM(((LEFT(pt.ServeTime, CHARINDEX(':',pt.ServeTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(pt.ServeTime)),
				 CHARINDEX(':',SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(pt.ServeTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.ServeTime), CHARINDEX(':',REVERSE(pt.ServeTime))-1)))) / Count(*))
				 / 60) % 60 AS VARCHAR),2)+ ':' + 
				RIGHT('0' + CAST(
				(SUM(((LEFT(pt.ServeTime, CHARINDEX(':',pt.ServeTime)-1)) * 60 * 60) + 
				((LEFT(SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(pt.ServeTime)),
				 CHARINDEX(':',SUBSTRING(pt.ServeTime, CHARINDEX(':',pt.ServeTime)+1,LEN(pt.ServeTime)))-1)) * 60)
				  + (REVERSE(LEFT(REVERSE(pt.ServeTime), CHARINDEX(':',REVERSE(pt.ServeTime))-1)))) / Count(*))
				 % 60 AS VARCHAR),2)) as AverageTime,
				pt.Store
				from Perx_Tickets pt
				JOIN Lookup l on pt.Store = l.Value and l.Class = 'jobdepartment'
				JOIN Lookup ll on l.TempID = ll.LookupID
				where 
				(@RegionID is null OR ll.LookupID = @RegionID) AND
				(@Store is null OR pt.Store = @Store) AND
				(@StartDate is null OR Convert(date,TransactionDate) >= Convert(date,@StartDate)) AND (@EndDate is null OR Convert(date,TransactionDate) <= Convert(date,@EndDate))
				group by ll.Value,ll.LookupID,pt.Store

			) B
		)C
		
		WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)
END
END
GO