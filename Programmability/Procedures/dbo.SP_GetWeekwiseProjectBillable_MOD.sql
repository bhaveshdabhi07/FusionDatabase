SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWeekwiseProjectBillable_MOD] (
@StaffID INT = null,
@FirstDate DateTime,
@LastDate DateTime,
@IsCheckModAssDate bit,
@IsCheckModDate bit,
@IsAdmin bit,
@IsActiveCheck bit,
@Type int,
@Search varchar(100),
@IsAll bit,
@EntityID INT = null,
@IsRequiredBillable bit) AS

--Created by : Mubin Said
--Created date : 2018/03/15 14:38
--Last modified by : Bhavesh Dabhi
--Last modified : 2020/03/04 16:36
--Comments		: Added the EntityID filter for getting the project based on entity

/*
DECLARE @StaffID as int
DECLARE @FirstDate as datetime
DECLARE @LastDate as datetime
DECLARE @IsCheckModAssDate as bit
DECLARE @IsCheckModDate as bit
DECLARE @IsAdmin as bit
DECLARE @Type as int
DECLARE @IsActiveCheck as bit
DECLARE @Search as  varchar(100)

SET @StaffID = 199820
SET @FirstDate = '2018/04/01'
SET @LastDate = '2018/04/30'
SET @IsCheckModAssDate = 1
SET @IsCheckModDate = 0
SET @IsAdmin = 0
SET @Type = 4
SET @IsActiveCheck = 0
SET @Search = ''
*/

declare @TotalCount bigint =  case when @IsAll=0 then 100 else  (select count(ProjectID) from Projects) end;

DECLARE @ExcludeStatus varchar(max) = (select SettingValue from SystemSetting where SettingName = 'EXCLUDE_PROJECT_STATUS_FROM_TICKETS_TIMESHEETS')

SELECT DISTINCT  Top(@TotalCount)
P.ProjectID as [ID],
Cast(IIF(@IsRequiredBillable = 1,1,ISNULL(P.isBillable,0)) as bit) as [isBillable],
P.BillingStatusID as [BillingStatusID],
CASE @Type WHEN 1 THEN P.ProjectName WHEN 2 THEN P.ProjectNum WHEN 3 THEN isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'') WHEN 4 THEN CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'') END as [Name]
FROM Projects P
LEFT JOIN (SELECT ModuleID, ProjectID FROM Modules) M
ON P.ProjectID = M.ProjectID
LEFT JOIN (SELECT ModuleID, StaffID, StartDate, EndDate FROM ModuleAssignees WHERE StaffID = @StaffID) MA
ON M.ModuleID = MA.ModuleID
WHERE ISNULL(P.isJob,0) = 0 AND
(ISNULL(@ExcludeStatus,'') = '' OR CharIndex(',' + convert(varchar,P.ProjectStateID) +',' ,  ',' + @ExcludeStatus + ',') = 0)
AND
(
	--Shows all Projects if this is an admin user
	@StaffID IS NULL OR MA.StaffID = @StaffID
	--OR
	--@IsAdmin = 1
)
AND
(
	--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)
	(@StaffID IS NULL OR (MA.StartDate  is null AND MA.StaffID=@StaffID))
	OR
	(@StaffID IS NULL OR (MA.StartDate  is not null and @IsCheckModAssDate = 1 AND MA.StaffID=@StaffID AND (@FirstDate >= MA.StartDate OR (MA.StartDate between @FirstDate and @LastDate))))
	OR
	@IsCheckModAssDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)
	(@StaffID IS NULL OR (MA.EndDate is null AND MA.StaffID=@StaffID))
	OR
	(@StaffID IS NULL OR (MA.EndDate  is not null and @IsCheckModAssDate = 1 AND MA.StaffID=@StaffID AND (@LastDate <= MA.EndDate OR (MA.EndDate between @FirstDate and @LastDate))))
	OR
	@IsCheckModAssDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Check is  the projects are active or not
	(P.DateStart  is null)
	OR
	(P.DateStart  is not null and isnull(P.UseDates,0) = 1 and @IsCheckModDate = 1 AND (@FirstDate >= P.DateStart OR (P.DateStart between @FirstDate and @LastDate)))
	OR
	(isnull(P.UseDates,0) = 0 AND Isnull(IsComplete,0) = 0)
	OR
	@IsCheckModDate = 0
	--OR
	--@IsActiveCheck = 0
	--OR
	--@IsAdmin = 1
 ) 
AND
(
	--Check is  the projects are active or not
	(P.DateEnd  is null)
	OR
	(P.DateEnd  is not null and isnull(P.UseDates,0) = 1 and @IsCheckModDate = 1 AND (@LastDate <= P.DateEnd OR (P.DateEnd between @FirstDate and @LastDate)))
	OR
	(isnull(P.UseDates,0) = 0 AND Isnull(IsComplete,0) = 0)
	OR
	@IsCheckModDate = 0
	--OR
	--@IsActiveCheck = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Use the @Search parameter as a wildcard search on project names and numbers
	(@Type=1 and P.ProjectName like '%'+@Search+'%')
	OR
	(@Type=2 and P.ProjectNum like '%'+@Search+'%')
	OR
	(@Type=3 and (isnull(P.ProjectNum+ '-','')+ isnull(P.ProjectName,'')) like '%'+@Search+'%')
	OR
	(@Type=4 and (CONVERT(varchar, P.ProjectID)+ '-'+ isnull(P.ProjectName,'')) like '%'+@Search+'%')
)
AND
(
	(@IsActiveCheck = 1 AND (P.IsInActive !=1 or P.IsInActive is null) )
	OR
	(@IsActiveCheck = 0)
)
AND
(@EntityID IS NULL OR P.EntityID = @EntityID)
ORDER BY Name
GO