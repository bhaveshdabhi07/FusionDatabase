SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_GetTimeAllocation_Module]
(@ModuleID  int,
@StartDate datetime)
as
BEGIN 
	Select ModuleID,SkillID,StartDate,EndDate,Hours from SkillTimeAllocation where ModuleID=@ModuleID and StartDate=@StartDate
END
GO