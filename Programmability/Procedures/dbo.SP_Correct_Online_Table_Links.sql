SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Correct_Online_Table_Links]
AS

DECLARE @MappingTable as TABLE
(
	OnlinePopupMessagesModuleName varchar(max),
	ModuleName varchar(max),
	ModuleID int
)

Insert Into @MappingTable (OnlinePopupMessagesModuleName)
Select Distinct
	OP.Module
From OnlinePopupMessages OP

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Left Join UserModule UM
ON M.OnlinePopupMessagesModuleName LIKE '%' + UM.ModuleName + '%'
Where UM.UserModuleId IS NOT NULL


Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'General') UM
Where M.OnlinePopupMessagesModuleName IN ('COMMON','LOGIN')


Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'Staff On Boarding') UM
Where M.OnlinePopupMessagesModuleName = 'Onboard'

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'TicketReport') UM
Where M.OnlinePopupMessagesModuleName IN ('Tickets','Ticket')

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'MiDeals') UM
Where M.OnlinePopupMessagesModuleName = 'Deal'

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'MiLeads') UM
Where M.OnlinePopupMessagesModuleName IN ('Lead','LeadDealCom')

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'Reports') UM
Where M.OnlinePopupMessagesModuleName IN ('Report')

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'MiReview') UM
Where M.OnlinePopupMessagesModuleName IN ('Review')

Update M
Set ModuleName = UM.ModuleName,
ModuleID = UM.UserModuleId
From @MappingTable M
Cross Join (Select * From UserModule Where ModuleName = 'MiShiftPlanner') UM
Where M.OnlinePopupMessagesModuleName IN ('Shift')

Update OP
Set UsermoduleID = M.ModuleID 
From OnlinePopupMessages OP
Left Join @MappingTable M
ON OP.Module = M.OnlinePopupMessagesModuleName
Where OP.UserModuleID IS NULL


DECLARE @LabelMapping AS TABLE
(
	OnlineLabelModuleName varchar(max),
	ModuleName varchar(max),
	ModuleID int
)

Insert Into @LabelMapping (OnlineLabelModuleName)
Select Distinct
OL.Module
From OnlineLabelSetup OL


Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Left Join UserModule M
ON L.OnlineLabelModuleName LIKE '%' + M.ModuleName + '%'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiDeals') M
Where L.OnlineLabelModuleName = 'DEAL'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'Staff On Boarding') M
Where L.OnlineLabelModuleName = 'Onboard'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'Process Flow') M
Where L.OnlineLabelModuleName = 'PROCESSFLOW'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiLeads') M
Where L.OnlineLabelModuleName = 'LEAD'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiDocuments') M
Where L.OnlineLabelModuleName = 'Document'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiReview') M
Where L.OnlineLabelModuleName = 'Review'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiCreditors') M
Where L.OnlineLabelModuleName = 'Creditor'


Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'MiActivities') M
Where L.OnlineLabelModuleName = 'ACTIVITY'

Update L
Set ModuleID = M.UserModuleID,
ModuleName = M.ModuleName
From @LabelMapping L
Cross Join (Select * From UserModule Where ModuleName = 'General') M
Where L.OnlineLabelModuleName = 'Reject Comment Popup'


Update OL
Set UserModuleID = L.ModuleID
From OnlineLabelSetup OL
Left Join @LabelMapping L
ON OL.Module = L.OnlineLabelModuleName
Where OL.UserModuleID IS NULL
GO