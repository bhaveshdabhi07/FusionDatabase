SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ONBOARDING_DROPDOWNS]
@DivisionID int = null,
@ProjectID int = null,
@ModuleID int = null
AS

/***************************************************************************
Created by : someone who doesnt like boiler plates
Created date : fuck knows
Last modified by: dylan
Last modified : 2023/04/03 17:00

made not shit.
***************************************************************************/

SELECT 
	* 
FROM 
(
	select
	l.LookupID as ID,
	l.Value as Name
	from Lookup l
	join OnboardJobDeparment jd on l.LookupID = jd.DivisionID
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
		AND @DivisionID IS NULL AND @ProjectID IS NULL AND @ModuleID IS NULL
	group by l.LookupID,l.Value

	UNION ALL

	select
	p.ProjectID as ID,
	p.ProjectName as Name
	from Projects p
	join OnboardJobDeparment jd on p.ProjectID = jd.ProjectID
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
	AND jd.DivisionID = @DivisionID
		AND @DivisionID IS NOT NULL AND @ProjectID IS NULL AND @ModuleID IS NULL
	group by p.ProjectID,p.ProjectName
	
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
	group by m.ModuleID,m.ModuleName
	
	UNION ALL

	select
	jd.OnboardJobDepID as ID,
	jd.DepartmentName as Name
	from OnboardJobDeparment jd
	join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
	where jd.IsActive = 1 AND sop.IsActive = 1
	AND jd.DivisionID = @DivisionID AND jd.ProjectID = @ProjectID AND jd.ModuleID = @ModuleID
		AND @DivisionID IS NOT NULL AND @ProjectID IS NOT NULL AND @ModuleID IS NOT NULL
	group by jd.OnboardJobDepID,jd.DepartmentName
)A
ORDER BY [Name]
GO