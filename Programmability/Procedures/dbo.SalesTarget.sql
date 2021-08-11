SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE procedure [dbo].[SalesTarget] (@StartDate datetime, @EndDate datetime, @DivisionId INT = 0, @SalesRepId INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME
As

--Modified by	:	Bhavesh Dabhi
--Last modified	:	2017/08/23 1:00 PM
--Comments      :   Solve UserIds Issue.

Begin

SET  ARITHABORT ON
DECLARE @Target decimal
DECLARE @NoSales decimal

DECLARE @mondiff int

Set @mondiff = DATEDIFF(MONTH,@StartDate,@EndDate) + 1


select @Target =  Sum(isnull(Quantity,0)* @mondiff ) from UserTargets ut
left join (select UserID,StaffID from Users) U
	ON ut.UserID = U.UserID
	left join Staff s ON s.StaffID = U.StaffID
 where (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
  And Activity = 'Number Of Quotes' 


-- sales targets
SELECT @NoSales =  isnull(Count(docID),0)
	FROM Cost_Estimate_Master A
	left join (select UserID,StaffID from Users) U
	ON A.SalesRepID = U.UserID
	left join Staff s ON s.StaffID = U.StaffID
	where isnull(RevisedToDoc,0) = 0  
	AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
	AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
	AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
	AND CAST(A.DateCreated as Date) Between CAST(@StartDate as Date) AND CAST(@EndDate as Date)
	Select @Target as Target , @NoSales as NoOfSales,(@NoSales/@Target)*100  as Avg
End
GO