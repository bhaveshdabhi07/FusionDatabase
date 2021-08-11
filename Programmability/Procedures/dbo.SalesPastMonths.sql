SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SalesPastMonths] (@DivisionId INT = 0, @SalesRepId INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL
As

--Modified by	:	Bhavesh Dabhi
--Last modified	:	2017/08/22 05:00 PM
--Comments      :   Remove UserIds Issue.(Get all UserIds in comma seperated string which was stored in varchar(max).But varchar(max) not allow more than 8000 character))  


Begin

SET  ARITHABORT ON
--DECLARE @UserIds varchar(max),@BusinessIds nvarchar(max)
DECLARE @Target int
DECLARE @Month1 int
DECLARE @Month2 int
DECLARE @Month3 int
DECLARE @Count decimal

-- sales targets

select @Target =  ISNULL(Sum(isnull(Quantity,0)* 1 ),0) from UserTargets ut
left join (select UserID,StaffID from Users) U
ON ut.UserID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
 where (U.UserID  = @SalesRepId OR @SalesRepId = 0)
 AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0) And Activity = 'Number Of Quotes' 


 SELECT @Month3 = isnull(Count(docID),0)
	FROM Cost_Estimate_Master A
	left join (select UserID,StaffID from Users) U
	ON A.SalesRepID = U.UserID
	left join Staff s ON s.StaffID = U.StaffID
	where isnull(RevisedToDoc,0) = 0 
	AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
	AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
	AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
	AND DATEPART(yy,A.DateCreated) = DATEPART(yy, DATEADD(mm, -2, getdate())) AND DATEPART(mm,A.DateCreated) = DATEPART(mm, DATEADD(mm, -2, getdate()))

	 SELECT @Month2 =  isnull(Count(docID),0)
	FROM Cost_Estimate_Master A
	left join (select UserID,StaffID from Users) U
	ON A.SalesRepID = U.UserID
	left join Staff s ON s.StaffID = U.StaffID
	where isnull(RevisedToDoc,0) = 0  
	AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
	AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
	AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
	AND DATEPART(yy,A.DateCreated) = DATEPART(yy, DATEADD(mm, -1, getdate())) AND DATEPART(mm,A.DateCreated) = DATEPART(mm, DATEADD(mm, -1, getdate()))

	 SELECT @Month1 = isnull(Count(docID),0)
	FROM Cost_Estimate_Master A
	left join (select UserID,StaffID from Users) U
	ON A.SalesRepID = U.UserID
	left join Staff s ON s.StaffID = U.StaffID
	where isnull(RevisedToDoc,0) = 0 
	AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
	AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
	AND A.DocStatus in ('Accepted', 'Completed'/*,open*/)
	AND DATEPART(yy,A.DateCreated) = DATEPART(yy,GETDATE()) AND DATEPART(mm,A.DateCreated) = DATEPART(mm,GETDATE())

	select @Target as Target, @Month1 as Month1 , @Month2 as Month2, @Month3 as Month3

End
GO