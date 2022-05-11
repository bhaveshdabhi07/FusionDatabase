SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Fix_Online_Jobs_LabelSetup]
AS

Insert Into OnlineLabelSetup (LabelName, Description, Position, Page, Module, isMandaory, isRequired, IsVisible, IsDisabled, UserModuleID)
Select
J.LabelName,
J.Description,
J.Position,
NP.NewPage,
J.Module,
J.isMandaory,
J.isRequired,
J.IsVisible,
J.IsDisabled,
J.UserModuleID
From 
	(Select OL.* From OnlineLabelSetup OL
	Left Join UserModule UM
	ON OL.UserModuleID = UM.UserModuleId
	Where UM.ModuleName = 'Jobs'
	AND OL.Page = 'NEW') J
Cross Join (Select 'EDIT JOB' as [NewPage]
			UNION ALL 
			Select 'JOB MANAGER' 
			UNION ALL 
			Select 'JOB PIPELINE' 
			UNION ALL 
			Select 'NEW JOB' 
			UNION ALL 
			Select 'SCHEDULE JOB') NP
Left Join OnlineLabelSetup DUP
	ON J.Description = DUP.Description 
	AND NP.NewPage = DUP.Page 
	AND J.Module = DUP.Module
Where DUP.LabelID IS NULL

Delete OL From OnlineLabelSetupPermission OL
Left Join OnlineLabelSetup SS
On OL.LabelID = SS.LabelID
Where SS.LabelID IS NULL

Insert Into OnlineLabelSetupPermission (LabelID, UserLevelID, LableDescription, IsVisible, IsDisable, IsRequired, Color, TypeID)
Select Distinct
NOL.LabelID,
OPS.UserLevelID,
OPS.LableDescription,
OPS.IsVisible,
OPS.IsDisable,
OPS.IsRequired,
OPS.Color,
OPS.TypeID
From OnlineLabelSetupPermission OPS
Left Join OnlineLabelSetup OS
ON OPS.LabelID = OS.LabelID	
Left Join (Select OL.* From OnlineLabelSetup OL
			Left Join UserModule UM
			ON OL.UserModuleID = UM.UserModuleId
			Where UM.ModuleName = 'Jobs'
			AND OL.Page IN ('EDIT JOB','JOB MANAGER','JOB PIPELINE','NEW JOB','SCHEDULE JOB')) NOL
ON OS.Description = NOL.Description AND OS.Module = NOL.Module
Left Join OnlineLabelSetupPermission COL
ON NOL.LabelID = COL.LabelID
Where OS.Module = 'Jobs'
AND OS.Page = 'New'
AND COL.LabelPermissionId IS NULL
GO