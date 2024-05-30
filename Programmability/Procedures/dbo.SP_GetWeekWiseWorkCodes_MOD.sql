SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWeekWiseWorkCodes_MOD] (@StaffID INT,@FirstDate DateTime,@LastDate DateTime,@IsCheckModAssDate bit,@IsCheckModDate bit,@IsAdmin bit,@ProjectID int,@Type int,@Search varchar(100)
,@IsAll bit) AS

--Created by		:	Mubin saiyed
--Created date		:	2018/03/15 14:38
--Last modified by	:	Hal Fynn
--Last modified		:	2018/04/13 08:16
--Last modified by	:	Mubin saiyed
--Last modified		:	2018/04/16 12:35 pm IST

/*
DECLARE @StaffID as int
DECLARE @FirstDate as datetime
DECLARE @LastDate as datetime
DECLARE @IsCheckModAssDate as bit
DECLARE @IsCheckModDate as bit
DECLARE @IsAdmin as bit
DECLARE @ProjectID as int
DECLARE @Type as int
DECLARE @Search as varchar(max)
DECLARE @IsAll as bit


set @StaffID = 1
set @FirstDate = N'2018/09/17'
set @LastDate = N'2018/09/23'
set @IsCheckModAssDate = 0
set @IsCheckModDate = 0
set @IsAdmin = 1
set @ProjectID = 0
set @Type = 1
set @Search = ''
set @IsAll = 1

*/

declare @TotalCount bigint =  case when @IsAll=0 then 100 else  (select count(ModuleID) from V_MOD_MODAS) end;

SELECT Distinct  Top(@TotalCount) moda.ModuleID as ID, moda.ProjectID as ForeignID, 
(Case 
 when  IsNull(moda.UseDates,0) = 1 --and @IsAdmin = 0 
 then 
	(Case 
		when moda.MAStartDate is null and moda.StartDate is null then null 
		when moda.MAStartDate is null  then moda.StartDate 
		when moda.StartDate is null then moda.MAStartDate 
		Else 
			(Case 
				when  moda.StartDate > moda.MAStartDate then moda.StartDate Else moda.MAStartDate end)
		end)
 Else NULL end) as StartDate,
 (Case 
 when  IsNull(moda.UseDates,0) = 1 --and @IsAdmin = 0 
 then
 (Case 
		when moda.MAEndDate is null and moda.EndDate is null then null 
		when moda.MAEndDate is null then moda.EndDate 
		when moda.EndDate is null then moda.MAEndDate 
		Else 
			(Case 
				when  moda.EndDate < moda.MAEndDate then moda.EndDate Else moda.MAEndDate end)
		end)
 Else NULL end) as EndDate,
(
	CASE
	 WHEN @Type = 1
	 Then RTRIM(LTRIM(ISNULL(moda.ModuleName,'')))
	 WHEN @Type = 2
	 Then CONVERT(varchar, moda.ModuleID)+ '-'+ RTRIM(LTRIM(isnull(moda.ModuleName,'')))
	 End
) as Name,
moda.TMComRequired,
moda.TMrefRequired,
moda.DisableBillingStatus,
moda.BillingStatusID
FROM V_MOD_MODAS moda
WHERE 
((@IsAll=0 and moda.ProjectID=@ProjectID) or   @IsAll=1)
AND
(	
	--Shows all staff if this is an admin user
	moda.MAStaffID = @StaffID 
	--OR 
	--@IsAdmin = 1
)
AND
(
	--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)
	(moda.MAStartDate  is null AND moda.MAStaffID=@StaffID)
	OR
	(moda.MAStartDate  is not null and @IsCheckModAssDate = 1 AND moda.MAStaffID=@StaffID AND (@FirstDate >= moda.MAStartDate OR (moda.MAStartDate between @FirstDate and @LastDate)))
	OR
	@IsCheckModAssDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Uses the module assignee's start and end dates to filter (unless IsAdmin = true)
	(moda.MAEndDate is null AND moda.MAStaffID=@StaffID)
	OR
	(moda.MAEndDate  is not null and @IsCheckModAssDate = 1 AND moda.MAStaffID=@StaffID AND (@LastDate <= moda.MAEndDate OR (moda.MAEndDate between @FirstDate and @LastDate)))
	OR
	@IsCheckModAssDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Uses the module's start and end dates to filter
	( moda.StartDate  is null)
	OR
	(moda.StartDate  is not null and isnull(moda.UseDates,0) = 1 and @IsCheckModDate = 1 AND (@FirstDate >= moda.StartDate OR (moda.StartDate between @FirstDate and @LastDate)))
	OR
	(isnull(moda.UseDates,0) = 0)
	OR 
	@IsCheckModDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	--Uses the module's start and end dates to filter
	( moda.EndDate  is null)
	OR
	(moda.EndDate  is not null and isnull(moda.UseDates,0) = 1 and @IsCheckModDate = 1 AND ( @LastDate <= moda.EndDate OR (moda.EndDate between @FirstDate and @LastDate)))
	OR
	(isnull(moda.UseDates,0) = 0)
	OR 
	@IsCheckModDate = 0
	--OR
	--@IsAdmin = 1
)
AND
(
	(@Type=1 and moda.ModuleName like '%'+@Search+'%') 
	OR
	(@Type=2 and (CONVERT(varchar, moda.ModuleID)+ '-'+ isnull(moda.ModuleName,'')) like '%'+@Search+'%') 
)
ORDER BY Name
GO