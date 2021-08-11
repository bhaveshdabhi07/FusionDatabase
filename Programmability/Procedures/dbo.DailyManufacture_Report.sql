SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



Create Proc [dbo].[DailyManufacture_Report]
@year as integer

as

SET NOCOUNT ON;
SELECT DISTINCT 
    StockID
    , [Stock Code]
    , [Stock Description]
    , [Sold In] as [Unit]
    , [Year]
    , SUM([May Incoming]) as [May In], SUM([May Outgoing]) as [May Out], SUM([Jun Incoming]) as [Jun In], SUM([Jun Outgoing]) as [Jun Out], SUM([Jul Incoming]) as [Jul In], SUM([Jul Outgoing]) as [Jul Out], SUM([Aug Incoming]) as [Aug In], SUM([Aug Outgoing]) as [Aug Out], SUM([Sep Incoming]) as [Sep In], SUM([Sep Outgoing]) as [Sep Out], SUM([Oct Incoming]) as [Oct In], SUM([Oct Outgoing]) as [Oct Out],CASE (Case when SUM([May Incoming]) >0 then 1 else 0 end + Case when SUM([Jun Incoming]) >0 then 1 else 0 end + Case when SUM([Jul Incoming]) >0 then 1 else 0 end + Case when SUM([Aug Incoming]) >0 then 1 else 0 end + Case when SUM([Sep Incoming]) >0 then 1 else 0 end + Case when SUM([Oct Incoming]) >0 then 1 else 0 end) WHEN 0 THEN 0 ELSE CAST(((SUM([May Incoming]) + SUM([Jun Incoming]) + SUM([Jul Incoming]) + SUM([Aug Incoming]) + SUM([Sep Incoming]) + SUM([Oct Incoming])) / (Case when SUM([May Incoming]) >0 then 1 else 0 end + Case when SUM([Jun Incoming]) >0 then 1 else 0 end + Case when SUM([Jul Incoming]) >0 then 1 else 0 end + Case when SUM([Aug Incoming]) >0 then 1 else 0 end + Case when SUM([Sep Incoming]) >0 then 1 else 0 end + Case when SUM([Oct Incoming]) >0 then 1 else 0 end)) AS DECIMAL(12,2)) END as [Average In],CASE (Case when SUM([May Outgoing]) >0 then 1 else 0 end + Case when SUM([Jun Outgoing]) >0 then 1 else 0 end + Case when SUM([Jul Outgoing]) >0 then 1 else 0 end + Case when SUM([Aug Outgoing]) >0 then 1 else 0 end + Case when SUM([Sep Outgoing]) >0 then 1 else 0 end + Case when SUM([Oct Outgoing]) >0 then 1 else 0 end) WHEN 0 THEN 0 ELSE CAST(((SUM([May Outgoing]) + SUM([Jun Outgoing]) + SUM([Jul Outgoing]) + SUM([Aug Outgoing]) + SUM([Sep Outgoing]) + SUM([Oct Outgoing])) / (Case when SUM([May Outgoing]) >0 then 1 else 0 end + Case when SUM([Jun Outgoing]) >0 then 1 else 0 end + Case when SUM([Jul Outgoing]) >0 then 1 else 0 end + Case when SUM([Aug Outgoing]) >0 then 1 else 0 end + Case when SUM([Sep Outgoing]) >0 then 1 else 0 end + Case when SUM([Oct Outgoing]) >0 then 1 else 0 end))
 AS DECIMAL(12,2)) END as [Average Out]
FROM (
SELECT 
    StockID
    ,[Stock Code]
    , [Stock Description]
    , [Sold In]
    , [Year]
    
    
    ,ISNULL(CASE WHEN AdjustMonth = 1 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jan Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 1 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jan Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 2 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Feb Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 2 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Feb Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 3 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Mar Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 3 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Mar Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 4 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Apr Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 4 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Apr Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 5 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [May Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 5 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [May Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 6 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jun Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 6 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jun Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 7 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jul Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 7 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Jul Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 8 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Aug Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 8 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Aug Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 9 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Sep Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 9 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Sep Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 10 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Oct Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 10 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Oct Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 11 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Nov Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 11 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Nov Outgoing]
    
    ,ISNULL(CASE WHEN AdjustMonth = 12 THEN ISNULL(CASE WHEN ISNULL(QTY,0) > 0 THEN ISNULL(QTY,0) END,0)END,0) as [Dec Incoming]
    ,(-1) * ISNULL(CASE WHEN AdjustMonth = 12 THEN ISNULL(CASE WHEN ISNULL(QTY,0) < 0 THEN ISNULL(QTY,0) END,0)END,0) as [Dec Outgoing]
    
    
    
FROM (
        SELECT 
            A.StockID
            ,A.StockCode as [Stock Code]
            ,A.StockDescription as [Stock Description]
            ,MONTH(AdjustDate) as AdjustMonth
            ,YEAR(AdjustDate) as [Year]
            ,Qty as QTY
            ,[Sold In]
            ,Ratio
            ,Container
            
        FROM AccStockControl AC
        LEFT JOIN (
            SELECT * FROM AccStock
        ) A ON A.StockID = AC.StockID
        LEFT JOIN (
            SELECT Value as Container,LinkLookupID FROM LinkLookup WHERE Class LIKE 'StockContainer'
        ) SC ON SC.LinkLookupID = AC.ContainerID
        LEFT JOIN (
            SELECT LookupID, Value as [Sold In] FROM Lookup WHERE Class LIKE 'BuySellUnits'
        ) LS ON LS.LookupID = AC.SoldBy
        LEFT JOIN (
            SELECT LookupID, Value as [Purchased In] FROM Lookup WHERE Class LIKE 'BuySellUnits'
        ) LB ON LB.LookupID = AC.PurchasedBy
         WHERE  (YEAR(AC.AdjustDate) = @year)  
        
    ) X
) A
GROUP BY StockID,[Stock Code],[Stock Description],[Sold In],[Year]
GO