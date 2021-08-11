SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
/*DECLARE @Date as Datetime*/
CREATE VIEW [dbo].[Stock_Sales_Report_View]
AS
SELECT DISTINCT 
                         TOP (100) PERCENT STK.StockID, ST.Value AS Type, STK.StockCode AS Code, STK.StockDescription AS Description, CAST(ISNULL(SC.[Qty In Container], 0) AS bigint) AS [Units on Hand], CAST(ISNULL(SO.Qty, 0) 
                         - ISNULL(DN.Qty, 0) AS bigint) AS [Sales Order], CAST((ISNULL(PO.Qty, 0) - ISNULL(GRN.Qty, 0)) * STK.SoldByToPurchasedByRatio AS bigint) AS [Purchase Order], dbo.fn_StockSoldQTYDaily(STK.StockID) 
                         AS [Today Sales], dbo.fn_StockSoldQTWeek(STK.StockID) AS [Week Sales], dbo.fn_StockSoldQTMonth(STK.StockID) AS [Month Sales], dbo.fn_StockSoldQTY('1900/01/01', STK.StockID) AS [All Time Sales], 
                         CAST(dbo.fn_AllTimeSales('1900/01/01', CONVERT(Varchar, GETDATE(), 111), STK.StockID) AS numeric(18, 2)) AS [All Time Sales Value], CAST
                             ((SELECT        MAX(CostPriceEx) AS Expr1
                                 FROM            dbo.AccStockPrice
                                 WHERE        (StockId = STK.StockID)) AS numeric(18, 2)) AS CostPriceEx,
                             (SELECT        ISNULL(Company, LegalName) AS Expr1
                               FROM            dbo.Entity
                               WHERE        (EntityID = ASP.SupplierID)) AS Supplier
FROM            dbo.AccStock AS STK CROSS JOIN
                             (SELECT        LinkLookupID, Value, class, LinkedTo, Comments, LocationID, InActive, IsActive
                               FROM            dbo.LinkLookup
                               WHERE        (class LIKE 'StockContainer')) AS LL LEFT OUTER JOIN
                             (SELECT        LookupID, Class, Value, IsAllDiv, TempID, Colour, info, value2, Hierarchy, IsDefault, IsOnlineLookup, TimeToExpiry
                               FROM            dbo.Lookup) AS LU ON STK.SoldBy = LU.LookupID LEFT OUTER JOIN
                             (SELECT        LookupID, Class, Value, IsAllDiv, TempID, Colour, info, value2, Hierarchy, IsDefault, IsOnlineLookup, TimeToExpiry
                               FROM            dbo.Lookup AS Lookup_1
                               WHERE        (Class LIKE 'StockType')) AS ST ON STK.StockType = ST.LookupID LEFT OUTER JOIN
                             (SELECT        LinkLookupID, Value, class, LinkedTo, Comments, LocationID, InActive, IsActive
                               FROM            dbo.LinkLookup AS LinkLookup_1
                               WHERE        (class LIKE 'StockSubType')) AS SST ON STK.SubTypeID = SST.LinkLookupID LEFT OUTER JOIN
                             (SELECT        StockID, ContainerID, SUM(Qty * Ratio) AS [Qty In Container], StockBatchID
                               FROM            dbo.AccStockControl
                               WHERE        (AdjustDate <= CONVERT(varchar, GETDATE(), 111))
                               GROUP BY StockID, ContainerID, StockBatchID) AS SC ON STK.StockID = SC.StockID AND LL.LinkLookupID = SC.ContainerID LEFT OUTER JOIN
                             (SELECT        DD.StockID, DD.ContainerID, SUM(DD.Qty * ISNULL(DDM.Qty, 1)) AS Qty, DD.StockBatchID
                               FROM            dbo.DEBTOR_DETAIL AS DD LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, DateCompleted
                                                               FROM            dbo.DEBTOR_MASTER
                                                               WHERE        (DocStatus = 'Accepted')) AS DM ON DD.DocID = DM.DocID LEFT OUTER JOIN
                                                             (SELECT        LineID, Qty
                                                               FROM            dbo.DEBTOR_DETAIL) AS DDM ON DD.ComponentOfLineID = DDM.LineID
                               WHERE        (DM.DocType IN ('Sales Order', 'Quote')) AND (DM.DateCompleted <= CONVERT(varchar, GETDATE(), 111))
                               GROUP BY DD.StockID, DD.ContainerID, DD.StockBatchID) AS SO ON STK.StockID = SO.StockID AND LL.LinkLookupID = SO.ContainerID AND ISNULL(SC.StockBatchID, 0) = ISNULL(SO.StockBatchID, 0) 
                         LEFT OUTER JOIN
                             (SELECT        DD.StockID, DD.ContainerID, SUM(DD.Qty * ISNULL(DDM_1.Qty, 1)) AS Qty, DD.StockBatchID
                               FROM            dbo.DEBTOR_DETAIL AS DD LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, DateCompleted, PreviousDocID
                                                               FROM            dbo.DEBTOR_MASTER AS DEBTOR_MASTER_3
                                                               WHERE        (DocStatus <> 'Rejected')) AS DM_1 ON DD.DocID = DM_1.DocID LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, PreviousDocID
                                                               FROM            dbo.DEBTOR_MASTER AS DEBTOR_MASTER_2) AS DMi ON DM_1.PreviousDocID = DMi.DocID LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, PreviousDocID
                                                               FROM            dbo.DEBTOR_MASTER AS DEBTOR_MASTER_1) AS DMii ON DMi.PreviousDocID = DMii.DocID LEFT OUTER JOIN
                                                             (SELECT        LineID, Qty
                                                               FROM            dbo.DEBTOR_DETAIL AS DEBTOR_DETAIL_1) AS DDM_1 ON ISNULL(DD.ComponentOfLineID, 0) = DDM_1.LineID
                               WHERE        (DM_1.DocType = 'Dispatch Note') AND (DM_1.PreviousDocID IS NOT NULL) AND (DMi.DocType = 'Sales Order') AND (DM_1.DateCompleted <= CONVERT(varchar, GETDATE(), 111)) OR
                                                         (DM_1.DocType = 'Dispatch Note') AND (DM_1.PreviousDocID IS NOT NULL) AND (DM_1.DateCompleted <= CONVERT(varchar, GETDATE(), 111)) AND (DMii.DocType = 'Sales Order')
                               GROUP BY DD.StockID, DD.ContainerID, DD.StockBatchID) AS DN ON STK.StockID = DN.StockID AND LL.LinkLookupID = DN.ContainerID AND ISNULL(SC.StockBatchID, 0) = ISNULL(DN.StockBatchID, 0) 
                         LEFT OUTER JOIN
                             (SELECT        CD.StockID, CD.ContainerID, SUM(CD.Qty) AS Qty, CD.StockBatchID
                               FROM            dbo.CREDITOR_DETAIL AS CD LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, DateCompleted
                                                               FROM            dbo.CREDITOR_MASTER
                                                               WHERE        (DocStatus = 'Completed')) AS CM ON CD.DocID = CM.DocID
                               WHERE        (CM.DocType = 'Purchase Order') AND (CM.DateCompleted <= CONVERT(varchar, GETDATE(), 111))
                               GROUP BY CD.StockID, CD.ContainerID, CD.StockBatchID) AS PO ON STK.StockID = PO.StockID AND LL.LinkLookupID = PO.ContainerID AND ISNULL(SC.StockBatchID, 0) = ISNULL(PO.StockBatchID, 0) 
                         LEFT OUTER JOIN
                             (SELECT        CD.StockID, CD.ContainerID, SUM(CD.Qty) AS Qty, CD.StockBatchID
                               FROM            dbo.CREDITOR_DETAIL AS CD LEFT OUTER JOIN
                                                             (SELECT        DocID, DocType, DateCompleted, PreviousDocID
                                                               FROM            dbo.CREDITOR_MASTER AS CREDITOR_MASTER_1
                                                               WHERE        (DocStatus <> 'Rejected')) AS CM_1 ON CD.DocID = CM_1.DocID
                               WHERE        (CM_1.DocType = 'Goods Received Note') AND (CM_1.DateCompleted <= CONVERT(varchar, GETDATE(), 111)) AND (CM_1.PreviousDocID IS NOT NULL)
                               GROUP BY CD.StockID, CD.ContainerID, CD.StockBatchID) AS GRN ON STK.StockID = GRN.StockID AND LL.LinkLookupID = GRN.ContainerID AND ISNULL(SC.StockBatchID, 0) = ISNULL(GRN.StockBatchID, 0) 
                         LEFT OUTER JOIN
                             (SELECT        MD.StockID, MD.ContainerID, SUM(MD.Qty) AS Qty, MD.StockBatchID
                               FROM            dbo.AccMANUFACTURE_DETAIL AS MD LEFT OUTER JOIN
                                                             (SELECT        DocID, IsComplete, RaisedByDocType, DateCompleted
                                                               FROM            dbo.AccMANUFACTURE) AS MM ON MD.DocID = MM.DocID
                               WHERE        (ISNULL(MM.IsComplete, 0) = 0) AND (MM.DateCompleted <= CONVERT(varchar, GETDATE(), 111)) AND (MM.RaisedByDocType <> 'Sales Order')
                               GROUP BY MD.StockID, MD.ContainerID, MD.StockBatchID) AS MC ON STK.StockID = MC.StockID AND LL.LinkLookupID = MC.ContainerID AND ISNULL(SC.StockBatchID, 0) = ISNULL(MC.StockBatchID, 0) 
                         LEFT OUTER JOIN
                             (SELECT        MO.StockID, MO.ContainerID, SUM(MO.Qty) AS Qty, MO.StockBatchID
                               FROM            dbo.AccMANUFACTURE_OUTPUT AS MO LEFT OUTER JOIN
                                                             (SELECT        DocID, IsComplete, RaisedByDocType
                                                               FROM            dbo.AccMANUFACTURE AS AccMANUFACTURE_1) AS MM_1 ON MO.DocID = MM_1.DocID
                               WHERE        (ISNULL(MM_1.IsComplete, 0) = 0)
                               GROUP BY MO.StockID, MO.ContainerID, MO.StockBatchID) AS MO_1 ON STK.StockID = MO_1.StockID AND LL.LinkLookupID = MO_1.ContainerID AND ISNULL(SC.StockBatchID, 0) 
                         = ISNULL(MO_1.StockBatchID, 0) LEFT OUTER JOIN
                             (SELECT        StockId, SupplierID, DivisionId, PriceCategoryID, MAX(CostPriceEx) AS CostPriceEx, MAX(SellingPriceEx) AS SellingPriceEx
                               FROM            dbo.AccStockPrice AS AccStockPrice_1
                               WHERE        (CONVERT(varchar, GETDATE(), 111) BETWEEN ValidFrom AND ValidTo)
                               GROUP BY SupplierID, StockId, DivisionId, PriceCategoryID) AS ASP ON STK.StockID = ASP.StockId AND ASP.DivisionId = LL.LinkedTo LEFT OUTER JOIN
                             (SELECT        StockBatchID, StockID, BatchNumber, ManufacturedDate, BestBeforeDate, ExpiryDate, DateCreated, CreatedBy
                               FROM            dbo.AccStockBatch) AS SB ON ISNULL(SC.StockBatchID, 0) = SB.StockBatchID
WHERE        (ISNULL(STK.IsTangible, 0) = 1) AND (SC.ContainerID IS NOT NULL)
GROUP BY ST.Value, STK.StockCode, STK.StockDescription, SC.[Qty In Container], SO.Qty, DN.Qty, PO.Qty, GRN.Qty, STK.SoldByToPurchasedByRatio, STK.StockID, ASP.CostPriceEx, ASP.SupplierID, ST.Value
ORDER BY Type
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
         Begin Table = "STK"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 136
               Right = 288
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "LL"
            Begin Extent = 
               Top = 6
               Left = 326
               Bottom = 136
               Right = 512
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "LU"
            Begin Extent = 
               Top = 6
               Left = 550
               Bottom = 136
               Right = 738
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ST"
            Begin Extent = 
               Top = 6
               Left = 776
               Bottom = 136
               Right = 964
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SST"
            Begin Extent = 
               Top = 6
               Left = 1002
               Bottom = 136
               Right = 1188
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SC"
            Begin Extent = 
               Top = 6
               Left = 1226
               Bottom = 136
               Right = 1418
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SO"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 268
               Right = 224
            End
            DisplayFlags = 280
            TopColumn = 0
        ', 'SCHEMA', N'dbo', 'VIEW', N'Stock_Sales_Report_View'
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPane2', N' End
         Begin Table = "DN"
            Begin Extent = 
               Top = 138
               Left = 262
               Bottom = 268
               Right = 448
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "PO"
            Begin Extent = 
               Top = 138
               Left = 486
               Bottom = 268
               Right = 672
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "GRN"
            Begin Extent = 
               Top = 138
               Left = 710
               Bottom = 268
               Right = 896
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "MC"
            Begin Extent = 
               Top = 138
               Left = 934
               Bottom = 268
               Right = 1120
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "MO_1"
            Begin Extent = 
               Top = 138
               Left = 1158
               Bottom = 268
               Right = 1344
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ASP"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 400
               Right = 228
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "SB"
            Begin Extent = 
               Top = 270
               Left = 266
               Bottom = 400
               Right = 470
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
      Begin ColumnWidths = 12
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
', 'SCHEMA', N'dbo', 'VIEW', N'Stock_Sales_Report_View'
GO

EXEC sys.sp_addextendedproperty N'MS_DiagramPaneCount', 2, 'SCHEMA', N'dbo', 'VIEW', N'Stock_Sales_Report_View'
GO