SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_OnBoarding_WorkCode_Allocation]
(
	@ProjectID int,
	@ReviewTemplateID int = NULL,
	@InterviewTemplateID int = NULL,
	@Description varchar(max)
)

AS

--Test Params
/*
DECLARE @ProjectID int = 4213
DECLARE @ReviewTemplateID int = 17
DECLARE @InterviewTemplateID int = 24
*/

Insert Into OnboardJobDeparment (DepartmentName, Description, IsActive, DivisionID, EntityId, ProjectID, ModuleID)
Select
	@Description, 
	@Description,
	1,
	P.DivID,
	P.EntityID,
	P.ProjectId,
	M.ModuleId
From Projects P
Left Join Modules M
ON P.ProjectID = M.ProjectID
Where P.ProjectID = @ProjectID


Insert Into StaffOnboardPositions (PositionName, Description, ReviewTemplateID, IsActive, DepartmentID, InterviewTemplateID, JobCode)
Select
	@Description,
	@Description,
	@ReviewTemplateID,
	1,
	OD.OnboardJobDepID,
	@InterviewTemplateID,
	P.ProjectNum
From OnboardJobDeparment OD
Left Join Projects P
ON OD.ProjectID = P.ProjectID
Where OD.ProjectID = @ProjectID

Insert Into OnboardSiteManager (StaffID, DepartmentID)
Select
	PM.StaffID,
	OD.OnboardJobDepID
From OnboardJobDeparment OD
Left Join ProjectManagers PM
ON OD.ProjectID = PM.ProjectID
Where OD.ProjectID = @ProjectID
GO