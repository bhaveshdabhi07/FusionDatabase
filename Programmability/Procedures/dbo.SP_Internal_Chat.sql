SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_Internal_Chat] (
@DocID bigint = null,
@EntityID int = null,
@EntityContactID int = null,
@Module varchar(5000) = null,
@Filter int = null,
@Description varchar(5000) = null,
@FromDate datetime = null,
@ToDate datetime = null,
@Sections nvarchar(max) = null,
@start INT = null,
@end INT = null,
@UserID INT = null
)
AS
/***************************************************************************
Created by        :		Bhavesh Dabhi
Created date      :     2019/11/07
Last modified by  :     Bhavesh Dabhi
Last modified     :     2019/12/23
Note			  :		Changed Pagination to start at 1
***************************************************************************/
Begin


Declare @RowCount int
IF OBJECT_ID('tempdb.dbo.#TEMP', 'U') IS NOT NULL
  DROP TABLE #TEMP;

--temp table to store pre filtered data
CREATE TABLE #TEMP 
(     
       [RowNumber] INT,
       [RowCount] INT,
       ChatID INT,
       EntityID int,
       Company VARCHAR(4000),
       EntityContactID Int,
       Contact VARCHAR(4000),
       ChatTo int,
       DocID bigint,
       ChatToImage VARCHAR(4000),
       ChatToName VARCHAR(4000),
       LinkToSection VARCHAR(4000),
	   ChatDescription nvarchar(max),
       ChatBy int,
       ChatByName VARCHAR(4000),
       ChatDate Datetime,
       ChatByImage VARCHAR(4000),
       StartDate Datetime,
       ReplyChatID int,
	   ReplyChatDate datetime,
	   ReplyChatDescription nvarchar(max)
)

INSERT INTO #TEMP
select
null,
null,
ic.ChatID,
ic.EntityID,
e.Company,
ic.EntityContactID,
ec.FirstName +' '+ec.Surname as Contact,
ic.ChatTo,
ic.DocID,
ss.StaffPicture as ChatToImage,
uu.Firstname +' '+uu.Surname as ChatToName,
ic.LinkToSection,
ic.ChatDescription,
ic.ChatBy,
u.FirstName +' '+u.Surname as ChatByName,
ic.ChatDate,
s.StaffPicture as ChatByImage,
ic.ChatDate as StartDate,
ic.ReplyChatID,
(select ChatDate from InternalChat where ChatID = ic.ReplyChatID) as ReplyChatDate,
(select ChatDescription from InternalChat where ChatID = ic.ReplyChatID) as ReplyChatDescription
from InternalChat ic
join Users u on ic.ChatBy = u.UserID
join Staff s on u.StaffID = s.StaffID
left join Entity e on ic.EntityID = e.EntityID
left join EntityContact ec on ic.EntityContactID = ec.EntityContactID
left join Users uu on ic.ChatTo = uu.UserID
left join Staff ss on uu.StaffID = ss.StaffID
where (@Module is null OR ic.LinkToSection = @Module)
AND (@DocID is null OR ic.DocID = @DocID)
AND (@EntityID is null OR ic.EntityID = @EntityID)
AND (@EntityContactID is null OR ic.EntityContactID = @EntityContactID)
AND (@FromDate is null OR CAST(ic.ChatDate as DATE) >= CAST(@FromDate as DATE))
AND (@ToDate is null OR CAST(ic.ChatDate as DATE) <= CAST(@ToDate as DATE))
AND (@Description is null OR ic.ChatDescription LIKE '%'+@Description+'%' OR e.Company LIKE '%'+@Description+'%'
	OR (ec.FirstName +' '+ec.Surname) LIKE '%'+@Description+'%' OR ic.LinkToSection LIKE '%'+@Description+'%'
	OR (uu.Firstname +' '+uu.Surname) LIKE '%'+@Description+'%' OR (u.FirstName +' '+u.Surname) LIKE '%'+@Description+'%'
	OR Convert(varchar(100),ic.DocID) LIKE '%'+@Description+'%')
AND (@ToDate is null OR CAST(ic.ChatDate as DATE) <= CAST(@ToDate as DATE))
AND (@Filter IS NULL OR @Filter = 0 OR ic.ChatDate >= DATEADD(day, -@Filter, GetDate()))
AND (@Sections IS NULL OR CharIndex(',' + convert(varchar,ic.LinkToSection) +',' ,  ',' + @Sections + ',') > 0)
AND (@UserID IS NULL OR ic.ChatBy = @UserID OR ic.ChatTo = @UserID)

SET @RowCount = (SELECT count(*) FROM #TEMP)

UPDATE #Temp Set [Rowcount] = @RowCount

DECLARE @DynamicSQL AS NVARCHAR (1000)
SET @DynamicSQL = 'UPDATE #TEMP SET [RowNumber] = R FROM(SELECT ChatID, ROW_NUMBER() OVER (ORDER BY ChatDate desc) AS R FROM #TEMP) AS A WHERE A.ChatID = #TEMP.ChatID'

EXEC sp_executesql @DynamicSQL

SELECT * FROM #Temp
WHERE RowNumber >= @start AND (@end IS NULL OR (RowNumber <= (@end + @Start)))
ORDER BY [RowNumber]
End
GO