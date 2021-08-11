SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_TaskListItem]
AS
SELECT 
	ci.ClientActivityListItemID
	,ci.ClientActivityListID
	,ci.ModuleID
	,m.ModuleName
	,ci.FName
	,ci.[Description]
	,ci.Reason
	,ci.ChangeTypeID
	,l.Value as ChangeType
	,ci.EstimatedHours
	,ci.AssignedTo as AssignedToID
	,ua.Firstname + ' ' + ua.Surname as  AssignedTo
	,ci.DateAdded
	,cu.Firstname + ' ' + cu.Surname as  CreatedBy
	,ci.DateModified
	,mu.FirstName + ' ' + mu.Surname as ModifiedBy
	,ci.IsComplete
	,ci.IsCancelled
	,CASE WHEN ISNULL(IsComplete, 0) <> 0 THEN 'Completed'
	WHEN ISNULL(IsCancelled, 0) <> 0 THEN 'Cancelled'
	ELSE 'Open' END AS [Status]
FROM  dbo.ClientActivityListItem ci 
left  join  dbo.Modules m  on m.ModuleID= ci.ModuleID 
left join dbo.Users ua on ua.UserID= ci.AssignedTo
left join dbo.Users cu on cu.UserID= ci.CreatedBy
left join dbo.Users mu on mu.UserID= ci.ModifiedUserID
left join dbo.Lookup l  on l.LookupID=  ci.ChangeTypeID
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPane1', N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[40] 4[20] 2[20] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "ClientActivityListItem"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 126
               Right = 239
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 900
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
', 'SCHEMA', N'dbo', 'VIEW', N'V_TaskListItem'
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPaneCount', 1, 'SCHEMA', N'dbo', 'VIEW', N'V_TaskListItem'
GO