SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[CRMCount] (@DivisionId nvarchar(max) = null,@BusinessUnit nvarchar(max) = null, @SalesRepId nvarchar(max) = null, @StartDate datetime, @EndDate datetime, @ReportCategoryID nvarchar(max) = null)

--@userID INT,
--@isAdmin BIT,
--@DivisionId INT = NULL,
--@SalesRepId INT = NULL,
--@StartDate DATETIME,
--@EndDate DATETIME


AS

--Modified by : Freddy Schlechter
--Last modified : 2020/06/29
--Comments      :  Added ReportCategory Filters

declare @NewLeads decimal
declare @NewDeals decimal
declare @Meetings decimal
declare @Actions decimal
declare @Calls decimal

declare @NewLeadStatus int
declare @NewDealStatus int
set @NewLeadStatus = (select TOP 1 LookupID from Lookup where Class = 'leadstatus' AND Value LIKE '%new%')
set @NewDealStatus = (select TOP 1 LookupID from Lookup where Class = 'dealstatus' AND Value LIKE '%new%')

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
SET  ARITHABORT ON

--Total Calls
SELECT @Calls =COUNT(*)
FROM
(
  SELECT
    CL.CallCreatorID AS [UserID],
    CL.CallDate AS [Date],
    CL.DivID AS [DivisionID]
  FROM CallLog CL
) A
left join (select UserID,StaffID from Users) U
ON A.UserID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)

--Total meetings
SELECT @Meetings =COUNT(*)
FROM
(
  SELECT
    A.ForUserID AS [UserID],
    A.[Date] AS [Date]
  FROM Appointment A
) A
left join (select UserID,StaffID from Users) U
ON A.UserID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)


--Total Actions
SELECT @Actions =COUNT(*)
FROM
(
  SELECT
    A.AddedByID AS [UserID],
    A.DateAdded AS [Date]
  FROM Activity A
) A
left join (select UserID,StaffID from Users) U
ON A.UserID = U.UserID
left join Staff s ON s.StaffID = U.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)

--Total New Leads
SELECT @NewLeads =COUNT(*)
FROM
(
  SELECT
    LD.SalesConsID AS [StaffID],
    LD.DateCreated AS [Date],
    LD.DivisionID AS [DivisionID]
  FROM LeadDetails LD
  where LD.isDeal is null
  AND LD.StatusID = @NewLeadStatus
) A
left join (select UserID,StaffID from Users) U
ON A.StaffID = U.StaffID
left join Staff s ON s.StaffID = A.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where 
CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)


--Total New Deals
SELECT @NewDeals =COUNT(*)
FROM
(
  SELECT
    LD.SalesConsID AS [StaffID],
    LD.DateCreated AS [Date],
    LD.DivisionID AS [DivisionID]
  FROM LeadDetails LD
  where LD.isDeal = 1
   AND LD.StatusID = @NewDealStatus
) A
left join (select UserID,StaffID from Users) U
ON A.StaffID = U.StaffID
left join Staff s ON s.StaffID = A.StaffID
Left Join UserReportCategories UR ON U.USerID = UR.UserID
where CAST(A.Date as Date) between CAST(@StartDate as Date) and CAST(@EndDate as Date)
AND (CharIndex(',' + convert(varchar, U.UserID) +',' ,  ',' + @SalesRepId + ',') > 0 OR @SalesRepId is null)
AND (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0 OR @BusinessUnit is null)
AND (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @DivisionId + ',') > 0 OR @DivisionId is null)
AND (CharIndex(',' + convert(varchar, UR.ReportCategoryID) +',' ,  ',' + @ReportCategoryID + ',') > 0 OR @ReportCategoryID is null)

select isnull(@Actions,0) as Actions,isnull(@Meetings,0) as Meetings,isnull(@Calls,0) as Calls,isnull(@NewLeads,0) as NewLeads,isnull(@NewDeals,0) as NewDeals

END
GO