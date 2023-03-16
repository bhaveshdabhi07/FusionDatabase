SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ONBOARDING_DROPDOWNS]
@DivisionID int = null,
@ProjectID int = null,
@ModuleID int = null
AS

IF(@DivisionID IS NULL AND @ProjectID IS NULL AND @ModuleID IS NULL)
BEGIN
select 
l.LookupID as ID,
l.Value as Name
from Lookup l
join OnboardJobDeparment jd on l.LookupID = jd.DivisionID
join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
where jd.IsActive = 1 AND sop.IsActive = 1
group by l.LookupID,l.Value
order by l.Value
END
ELSE IF(@DivisionID IS NOT NULL AND @ProjectID IS NULL AND @ModuleID IS NULL)
BEGIN
select 
p.ProjectID as ID,
p.ProjectName as Name
from Projects p
join OnboardJobDeparment jd on p.ProjectID = jd.ProjectID
join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
where jd.IsActive = 1 AND sop.IsActive = 1
AND jd.DivisionID = @DivisionID
group by p.ProjectID,p.ProjectName
order by p.ProjectName
END
ELSE IF(@DivisionID IS NOT NULL AND @ProjectID IS NOT NULL AND @ModuleID IS NULL)
BEGIN
select 
m.ModuleID as ID,
m.ModuleName as Name
from Modules m
join OnboardJobDeparment jd on m.ModuleID = jd.ModuleID
join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
where jd.IsActive = 1 AND sop.IsActive = 1
AND jd.DivisionID = @DivisionID AND jd.ProjectID = @ProjectID
group by m.ModuleID,m.ModuleName
order by m.ModuleName
END
ELSE IF(@DivisionID IS NOT NULL AND @ProjectID IS NOT NULL AND @ModuleID IS NOT NULL)
BEGIN
select 
jd.OnboardJobDepID as ID,
jd.DepartmentName as Name
from OnboardJobDeparment jd
join StaffOnboardPositions sop on jd.OnboardJobDepID = sop.DepartmentID
where jd.IsActive = 1 AND sop.IsActive = 1
AND jd.DivisionID = @DivisionID AND jd.ProjectID = @ProjectID AND jd.ModuleID = @ModuleID
group by jd.OnboardJobDepID,jd.DepartmentName
order by jd.DepartmentName
END
GO