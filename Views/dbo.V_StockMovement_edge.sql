SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_StockMovement_edge]
AS

SELECT 
A.[PartNo]
,A.[StockDescription]
,A.[QTY]
,A.[EntityID]
,A.[Customer]
,A.[DateCreated]
,A.[DateCompleted]
,A.[Contact]
,A.[DocumentStatus]
,A.[DocumentType]
,A.[StockTypeID]
,A.[StockSubTypeID]
,A.[ReportCategory]
FROM
(
SELECT 
CD.StockCode AS [PartNo]
,CD.StockDescription AS [StockDescription]
,SUM(QTY) AS [QTY]
,E.EntityID
,E.Company AS [Customer]
,CM.DateCreated AS [DateCreated] 
,CM.DateCompleted AS [DateCompleted]
,isnull(EC.FirstName ,'') + ' ' + ISNULL(EC.Surname ,'') AS [Contact]
,CM.DocStatus AS [DocumentStatus]
,CM.DocType AS [DocumentType]
,ST.StockType AS [StockTypeID]
,ST.SubTypeID AS [StockSubTypeID]
,ST.ReportCategory
FROM DEBTOR_DETAIL CD
LEFT JOIN DEBTOR_MASTER CM  ON CM.DocID=CD.DocID
LEFT JOIN Entity E ON E.EntityID =CM.EntityID 
LEFT JOIN EntityContact EC ON EC.EntityContactID=CM.AttentionOf 
LEFT JOIN AccStock ST ON ST.StockID = CD.StockID
WHERE CM.DocType='Dispatch Note' AND DocStatus = 'Completed'
GROUP BY CD.StockCode,CD.StockDescription,E.Company,CD.ETADate,CM.DateCreated,CM.DateCompleted,isnull(EC.FirstName ,'') + ' ' + ISNULL(EC.Surname ,''),CM.DocStatus,CM.DocType,ST.StockType,ST.SubTypeID,E.EntityID,ST.ReportCategory

UNION ALL

SELECT 
CD.StockCode AS [PartNo]
,CD.StockDescription AS [StockDescription]
,SUM(QTY) AS [QTY]
,E.EntityID
,E.Company AS [Customer]
,CM.DateCreated AS [DateCreated] 
,CM.DateCompleted AS [DateCompleted]
,isnull(EC.FirstName ,'') + ' ' + ISNULL(EC.Surname ,'') AS [Contact]
,CM.DocStatus AS [DocumentStatus]
,CM.DocType AS [DocumentType]
,ST.StockType AS [StockTypeID]
,ST.SubTypeID AS [StockSubTypeID]
,ST.ReportCategory
FROM CREDITOR_DETAIL CD
LEFT JOIN CREDITOR_MASTER CM  ON CM.DocID=CD.DocID
LEFT JOIN Entity E ON E.EntityID =CM.EntityID 
LEFT JOIN EntityContact EC ON EC.EntityContactID=CM.AttentionOf 
LEFT JOIN AccStock ST ON ST.StockID = CD.StockID
WHERE CM.DocType='Goods Received Note' AND DocStatus = 'Completed'
GROUP BY CD.StockCode ,CD.StockDescription ,E.Company,CD.ETADate,CM.DateCreated,CM.DateCompleted,isnull(EC.FirstName ,'') + ' ' + ISNULL(EC.Surname ,''),CM.DocStatus,CM.DocType,ST.StockType,ST.SubTypeID,E.EntityID,ST.ReportCategory
)A

GO