SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE VIEW [dbo].[V_OnlineLeadDetails]
AS

SELECT
	ROW_NUMBER() OVER (ORDER BY LD.LeadID) AS [Key], 
	LD.LeadID AS LeadID,
	 EN.Company, 
	 EC.FirstName AS Firstname, 
	 EC.Surname, 
	 LD.DateCreated, 
	 L.Value AS Status, 
	 Probability.Value AS Probability, 
	LD.InitialAmount AS Value, 
	EN.EntityID AS EntityID, 
	EC.EntityContactID AS EntityContactID, 
	L.LookupID AS StatusID, 
	Probability.LookupID AS ProbabilityID, 
	LD.LeadFromID AS LeadFromID, 
	LF.Value AS LeadFromName, 
	LD.SalesConsID AS SalesRepID, 
	SALREP.FirstName + ' ' + SALREP.Surname AS SalesRepname, 
	EC.JobTitle AS JobTitle, 
	JD.Value AS JobTileName, 
	EC.Email AS Email, 
	LD.DivisionID AS DivisionID, 
	EC.IndustryID AS IndustryID, 
	IND.Value AS IndustryName, 
	EC.Cell AS Cell, 
	ISNULL(EC.Phone1, EN.Switchboard) AS Tel, 
	CONVERT(bit, 'false') AS isExpired, 
	LD.Sales_Region AS Region, 
	LD.ProductTypes AS ProductType, 
	LD.Products AS Products, 
	REG.Value AS RegionName, 
	CONVERT(bit, 'false') AS isNoteCaptured, 
	LD.EntityTypeID, 
	LD.EntitySubTypeID, 
	LD.ABCCatID, 
	LD.LeadName,
	DATEDIFF(day, ISNULL
    ((SELECT        TOP 1 [Date]
        FROM            LeadStatusLog ls
        WHERE        ls.LeadID = LD.LeadID
        ORDER BY [Date] DESC), GetDate()), GetDate()) AS DaysInStatus,
    (SELECT        STUFF
                                    ((SELECT DISTINCT ', ' + StockDescription
                                        FROM            AccStock
                                        WHERE        StockID IN
                                                                     (SELECT        Split.a.value('.', 'VARCHAR(100)') AS CVS
                                                                       FROM            (SELECT        CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.', 'NVARCHAR(MAX)'),
                                                                  1, 2, '')) ProductList,
	LD.SalesPresalesID, 
	LD.SaleLeadID, 
	LD.SalesTeleID,
	EN.Email as CompanyEmail,
	LD.ExpectedCloseDate,
	LD.Notes
    FROM
		dbo.LeadDetails AS LD 
		LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID 
		LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID 
		LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID 
		LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID 
		LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID 
		LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID 
		LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID 
		LEFT OUTER JOIN dbo.Lookup AS REG ON LD.Sales_Region = REG.LookupID 
		LEFT OUTER JOIN dbo.Lookup AS JD ON EC.JobTitle = JD.LookupID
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
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
      Begin ColumnWidths = 32
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
', 'SCHEMA', N'dbo', 'VIEW', N'V_OnlineLeadDetails'
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPaneCount', 1, 'SCHEMA', N'dbo', 'VIEW', N'V_OnlineLeadDetails'
GO