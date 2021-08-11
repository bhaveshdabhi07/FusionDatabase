SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create VIEW [dbo].[V_ActivityActionTypeList]
AS
SELECT        
	aat.ActivityActionTypeId,
	l.Value AS GroupName, 
	la.Value as AcitonName, 
	las.Value as NewActionStatus, 
	aat.WarningPeriod, 
	aat.WarningType, 
	aat.IsSendToAssignee, 
	aat.IsSendToOriginator
FROM 
	dbo.ActivityActionType AS aat 
	LEFT JOIN dbo.Lookup AS la ON aat.ActionType = la.LookupID
	LEFT JOIN dbo.Lookup AS l ON aat.GroupId = l.LookupID
	LEFT JOIN dbo.Lookup AS las ON aat.NewActionStatus = las.LookupID
GO