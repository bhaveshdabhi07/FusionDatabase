SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetProjectWorkCode]
	@ProjectId Int
AS
BEGIN
	SELECT md.ModuleID, md.ModuleName, md.StartDate, md.EndDate, md.ActHours, md.EstHours, dbo.FN_Color_Time_Per_WorkCode(@ProjectId, md.ModuleID) as StatusColor
	from Modules md
	where md.ProjectID = @ProjectId;
END
GO