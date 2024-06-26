SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   VIEW [dbo].[V_OnlineCompaniesListView]
AS

--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
--Created By    : 
--Created Date  :
--Modified By   : Bhavesh Dabhi
--Modidied Date : 2024/06/26
--Comment		: Added MachineID and Machine column from new MachineLink table
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

SELECT
	E.EntityID,
	E.LegalName,
	E.IsSupplier, 
	E.Switchboard, 
	E.comptel, 
	E.website,
	E.Email, 
	ET.Value AS Type, 
	Buscat.Value AS Buscat, 
	E.entitysubtypeid, 
	EST.Value AS SubType, 
	E.accountnum AS AccountNo, 
	E.SalesConsID,
    SALREP.Firstname + ' ' + SALREP.Surname AS SalesCons,
	SALREP1.StaffPicture as SaleRepPicture,
    E.ABCCatID, 
    ABC.Value AS ABC,
    E.IndustryID,
    Ind.Value AS Industry, 
    Acc.Value AS AccountStatus, 
	Acc.Colour AS AccountStatusColor,
    E.Company, 
    E.EntityTypeID, 
    E.BusCatID,
    E.InActive AS Active,
    E.AlternateCompanyID, 
    HC.Company as AlternateCompany, 
    E.Fax,
    E.Comments,
    E.DateAdded,
    E.DateModified,
	E.SalesSolutionID,
	E.SalesTeleID,
	E.SalesValueID,
	VALUEADDREP.Firstname + ' ' + VALUEADDREP.Surname AS ValueAddRep, 
	VALUEADDREP1.StaffPicture as ValueAddPicture,
	TELESALESREP.Firstname + ' ' + TELESALESREP.Surname AS TeleSalesRep,
	TELESALESREP1.StaffPicture as TeleSalesPicture,
	SOLREP.Firstname + ' ' + SOLREP.Surname AS SolutionRep,
	SOLREP1.StaffPicture as SolRepPicture,
	STUFF((SELECT ', ' + cast(l.Value as varchar(200))
		FROM EntityDivision ed join Lookup l on ed.DivisionID = l.LookupID where ed.EntityID = E.EntityID
		FOR XML PATH ('')), 1, 1, '') as Divisions,
	ECT.FirstName + ' ' + ECT.Surname as DefaultContact,
	
	LPC.Value as DefaultPriceCategory,
	E.VATnum,
	ACT.TaxTypeName as TaxType,
	E.VATexemptNum,
	E.compregnum,
	Convert(varchar(50),E.CreditLimit) as CreditLimit,
	EC.FirstName + ' ' + EC.Surname as AccountTo,
	LPT.Value as PaymentTerms,
	E.DynamicsAccNo,
	E.DynamicsAccNo2,
	E.DynamicsAccNo3,
	E.DynamicsAccNo4,
	E.SalesRegionID,
	E.ReportCategoryID,
	RC.Value as ReportCategory,
	E.LastContactedDate,
	EAD.GPSDirection,
	E.AccStatID,
	E.EntityCreatorID,
	CT.Value as CompanyType,
	machineLink.MachineConfigID as MachineID,
	ISNULL(mchine.Serialno + ' - ','') + mchine.MachineDescription as Machine
FROM Entity AS E 
LEFT JOIN Lookup AS ET 
	ON E.EntityTypeID = ET.LookupID 
LEFT JOIN LinkLookup AS EST 
	ON E.entitysubtypeid = EST.LinkLookupID 
LEFT JOIN Lookup AS Buscat 
	ON E.BusCatID = Buscat.LookupID 
LEFT JOIN Lookup AS ABC 
	ON E.ABCCatID = ABC.LookupID 
LEFT JOIN Lookup AS Acc 
	ON E.AccStatID = Acc.LookupID 
LEFT JOIN Lookup AS Ind 
	ON E.IndustryID = Ind.LookupID 
	
--Dylan 2019/02/13 changed this to use staff ID (which is correct, if you want to chnage it, contact me first)

LEFT JOIN Users AS SALREP 
	ON E.SalesConsID = SALREP.StaffID 
LEFT JOIN Staff AS SALREP1 
	ON SALREP.StaffID = SALREP1.StaffID 
LEFT JOIN Users AS VALUEADDREP 
	ON E.SalesValueID = VALUEADDREP.StaffID 
LEFT JOIN Staff AS VALUEADDREP1 
	ON VALUEADDREP.StaffID = VALUEADDREP1.StaffID 
LEFT JOIN Users AS TELESALESREP 
	ON E.SalesTeleID = TELESALESREP.StaffID 
LEFT JOIN Staff AS TELESALESREP1 
	ON TELESALESREP.StaffID = TELESALESREP1.StaffID 
LEFT JOIN Users AS SOLREP 
	ON E.SalesSolutionID = SOLREP.StaffID
LEFT JOIN Staff AS SOLREP1 
	ON SOLREP.StaffID = SOLREP1.StaffID 
LEFT JOIN Entity AS HC 
	ON E.AlternateCompanyID = HC.EntityID
	
LEFT JOIN Lookup LPC
	ON LPC.LookupID = E.PriceListID
LEFT JOIN AccTaxType ACT
	ON ACT.TaxTypeID = E.TaxTypeID
LEFT JOIN EntityContact EC
	ON EC.EntityContactID = E.InvoiceTo
LEFT JOIN Lookup LPT
	ON LPT.LookupID = E.PaymentTerms
LEFT JOIN Lookup RC
	ON RC.LookupID = E.ReportCategoryID
LEFT JOIN Lookup CT
	ON E.TypeID = CT.LookupID
LEFT JOIN EntityContact ECT
	ON ECT.isDefaultContact = 1 AND ECT.EntityID = E.EntityID
LEFT JOIN MachineLink machineLink
	ON E.EntityID = machineLink.Entity_EntityID
LEFT JOIN MachineDetails mchine
	ON machineLink.MachineConfigID = mchine.MachineConfigID
LEFT JOIN (SELECT        
E.EntityID
,(select top 1 Address5 from EntityAddress a where (a.AddressType = 'GPS') and E.EntityID = a.EntityID) AS GPSDirection
FROM dbo.Entity AS E) EAD on E.EntityID = EAD.EntityID
WHERE (E.Company IS NOT NULL) AND (E.Company <> '')
GO

DECLARE @value SQL_VARIANT = CAST(N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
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
         Begin Table = "E"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ED"
            Begin Extent = 
               Top = 6
               Left = 280
               Bottom = 119
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ET"
            Begin Extent = 
               Top = 120
               Left = 280
               Bottom = 250
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "EST"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Buscat"
            Begin Extent = 
               Top = 252
               Left = 246
               Bottom = 382
               Right = 418
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Division"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 400
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ABC"
            Begin Extent = 
               Top = 384
               Left = 248
               Bottom = 514
               Right = 420
            End
            DisplayFlags = 280
            TopColumn =' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(3749))
EXEC sys.sp_addextendedproperty N'MS_DiagramPane1', @value, 'SCHEMA', N'dbo', 'VIEW', N'V_OnlineCompaniesListView'
GO

DECLARE @value SQL_VARIANT = CAST(N' 0
         End
         Begin Table = "Acc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 532
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SALREP"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 664
               Right = 361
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
      Begin ColumnWidths = 9
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(1294))
EXEC sys.sp_addextendedproperty N'MS_DiagramPane2', @value, 'SCHEMA', N'dbo', 'VIEW', N'V_OnlineCompaniesListView'
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPaneCount', 2, 'SCHEMA', N'dbo', 'VIEW', N'V_OnlineCompaniesListView'
GO

DECLARE @value SQL_VARIANT = CAST(N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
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
         Begin Table = "E"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ED"
            Begin Extent = 
               Top = 6
               Left = 280
               Bottom = 119
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ET"
            Begin Extent = 
               Top = 120
               Left = 280
               Bottom = 250
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "EST"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Buscat"
            Begin Extent = 
               Top = 252
               Left = 246
               Bottom = 382
               Right = 418
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Division"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 400
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ABC"
            Begin Extent = 
               Top = 384
               Left = 248
               Bottom = 514
               Right = 420
            End
            DisplayFlags = 280
            TopColumn =' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(3749))


DECLARE @value SQL_VARIANT = CAST(N' 0
         End
         Begin Table = "Acc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 532
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SALREP"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 664
               Right = 361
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
      Begin ColumnWidths = 9
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(1294))




DECLARE @value SQL_VARIANT = CAST(N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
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
         Begin Table = "E"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ED"
            Begin Extent = 
               Top = 6
               Left = 280
               Bottom = 119
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ET"
            Begin Extent = 
               Top = 120
               Left = 280
               Bottom = 250
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "EST"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Buscat"
            Begin Extent = 
               Top = 252
               Left = 246
               Bottom = 382
               Right = 418
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Division"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 400
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ABC"
            Begin Extent = 
               Top = 384
               Left = 248
               Bottom = 514
               Right = 420
            End
            DisplayFlags = 280
            TopColumn =' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(3749))


DECLARE @value SQL_VARIANT = CAST(N' 0
         End
         Begin Table = "Acc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 532
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SALREP"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 664
               Right = 361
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
      Begin ColumnWidths = 9
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(1294))




DECLARE @value SQL_VARIANT = CAST(N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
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
         Begin Table = "E"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 242
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ED"
            Begin Extent = 
               Top = 6
               Left = 280
               Bottom = 119
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ET"
            Begin Extent = 
               Top = 120
               Left = 280
               Bottom = 250
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "EST"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Buscat"
            Begin Extent = 
               Top = 252
               Left = 246
               Bottom = 382
               Right = 418
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "Division"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 400
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ABC"
            Begin Extent = 
               Top = 384
               Left = 248
               Bottom = 514
               Right = 420
            End
            DisplayFlags = 280
            TopColumn =' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(3749))


DECLARE @value SQL_VARIANT = CAST(N' 0
         End
         Begin Table = "Acc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 532
               Right = 210
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SALREP"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 664
               Right = 361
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
      Begin ColumnWidths = 9
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
' COLLATE SQL_Latin1_General_CP1_CI_AS AS nvarchar(1294))