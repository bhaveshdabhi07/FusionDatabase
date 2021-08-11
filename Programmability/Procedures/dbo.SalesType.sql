SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SalesType] (@StartDate datetime, @EndDate datetime, @DivisionId INT = 0, @SalesRepId INT = 0)
--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME

AS

--Modified by : Bhavesh Dabhi
--Last modified : 2017/08/23 11:00 AM
--Comments      :   Solve UserIds Issue.(Get all UserIds in comma seperated string which was stored in varchar(max).But varchar(max) not allow more than 8000 character))  

declare @NewLeads decimal
declare @TotalLeadValue decimal
declare @ColdQuotes decimal
declare @CompletedQuoteValue decimal

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET  ARITHABORT ON


--New leads
select
@NewLeads = ISNULL(count(*),0)
From V_OnlineLeadDetails LD

LEFT JOIN (select UserID,StaffID from Users) U
ON LD.SalesRepID = U.StaffID
LEFT JOIN Staff s ON s.StaffID = LD.SalesRepID
where Status = 'NEW LEAD'
and CAST(LD.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
--group by LD.SalesRepID

-- Total Leads value
select
@TotalLeadValue = ISNULL(sum(Value),0)
From V_OnlineLeadDetails LD
LEFT JOIN (select UserID,StaffID from Users) U
ON LD.SalesRepID = U.StaffID
LEFT JOIN Staff s ON s.StaffID = LD.SalesRepID
where Status = 'NEW LEAD'
AND CAST(LD.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
--group by LD.SalesRepID

-- Completed Quotes
select
@ColdQuotes = ISNULL(count(*),0)
From V_QUOTE_LIST QL
left join (select UserID,StaffID from Users) U
ON QL.SalesRepID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
where Docstatus='Completed'
AND CAST(QL.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)  
AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
--group by SalesRepID

-- Completed Quote Value
select
@CompletedQuoteValue = ISNULL(sum(TotalExcl),0)
From V_QUOTE_LIST QL
left join (select UserID,StaffID from Users) U
ON QL.SalesRepID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
where Docstatus='Completed'
AND CAST(QL.DateCreated as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)  
AND (U.UserID  = @SalesRepId OR @SalesRepId = 0)
AND (s.JobDepartment  = @DivisionId OR @DivisionId = 0)
--group by SalesRepID



select isnull(@CompletedQuoteValue,0) as CompletedQuoteValue,isnull(@TotalLeadValue,0) as TotalLeadValue,isnull(@ColdQuotes,0) as CompletedQuotes,isnull(@NewLeads,0) as NewLeads

END
GO