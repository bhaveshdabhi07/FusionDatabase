SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ONBOARDING_DROPDOWNS]
@DivisionID int = null,
@ProjectID int = null,
@ModuleID int = null,
@IsDepartment bit = 0,
@IsOnlyDivision bit = 0
AS

/***************************************************************************
Created by : someone who doesnt like boiler plates
Created date : fuck knows
Last modified by: dylan
Last modified : 2023/05/02 13:00

removed useless group by's
***************************************************************************/

SELECT 
	* 
FROM 
(
	select DISTINCT
	l.LookupID as ID,
	l.Value as Name
	from Lookup l
	left join (select * from OnboardJobDeparment where IsActive = 1) jd on l.LookupID = jd.DivisionID
	left join (select * from StaffOnboardPositions where IsActive = 1) sop on jd.OnboardJobDepID = sop.DepartmentID
	where (@IsOnlyDivision = 1 OR (@IsOnlyDivision = 0 AND jd.OnboardJobDepID IS NOT NULL AND sop.OnboardPositionID IS NOT NULL)) AND @DivisionID IS NULL AND @ProjectID IS NULL AND @ModuleID IS NULL
		AND @IsDepartment = 0 AND l.Class = 'divisions'

	UNION ALL

	select DISTINCT
	p.ProjectID as ID,
	p.ProjectName as Name
	from Projects p
	join OnboardJobDeparment jd on p.ProjectID = jd.ProjectID
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
	AND jd.DivisionID = @DivisionID
		AND @DivisionID IS NOT NULL AND @ProjectID IS NULL AND @ModuleID IS NULL
		AND @IsDepartment = 0
	
	UNION ALL

	select
	m.ModuleID as ID,
	m.ModuleName as Name
	from Modules m
	join OnboardJobDeparment jd on m.ModuleID = jd.ModuleID
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
	AND jd.DivisionID = @DivisionID AND jd.ProjectID = @ProjectID
		AND @DivisionID IS NOT NULL AND @ProjectID IS NOT NULL AND @ModuleID IS NULL
		AND @IsDepartment = 0
	
	UNION ALL

	select
	jd.OnboardJobDepID as ID,
	jd.DepartmentName as Name
	from OnboardJobDeparment jd
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
	AND jd.DivisionID = @DivisionID AND jd.ProjectID = @ProjectID AND jd.ModuleID = @ModuleID
		AND @DivisionID IS NOT NULL AND @ProjectID IS NOT NULL AND @ModuleID IS NOT NULL
		AND @IsDepartment = 0

	UNION ALL

	select DISTINCT
	jd.OnboardJobDepID as ID,
	jd.DepartmentName as Name
	from OnboardJobDeparment jd
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
		AND @DivisionID IS NULL AND @ProjectID IS NULL AND @ModuleID IS NULL
		AND @IsDepartment = 1
)A
ORDER BY [Name]
GO