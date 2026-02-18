SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[cv_Acc_Cost_Estimate_Details_Project]
(
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@ProjectID as int
)
as

/***************************************************************************
Created by        :      
Created date      :      
Last modified by  :		Hemendra
Last modified     :		2026/02/18
Comments		  :		Display all Linked Quote to Project
***************************************************************************/

	SELECT 
	COUNT(A.LineID) OVER (ORDER BY [Doc. No.],Rank,Rank2) [RowCount],
	A.LineID,
	A.ActualLineID,
	A.DocID,
	ISNULL([Doc. No.],'') AS [DocNo], 
	ISNULL([Group],'') AS [Group],
	ISNULL(Project,'') AS [Project], 
	ISNULL([Stock Code],'') as [Code], 
	ISNULL([Descr],'') AS [QuoteDescription], 
	ISNULL([Description],'') AS [Description], 
	ISNULL([Report Category],'') AS [ReportCategory], 
	ISNULL([Comments],'') AS [Comments], 
	ISNULL([Supplier],'') AS [Supplier], 
	Qty, 
	Discount,
	Handling, 
	[Cost Ex.] as CostEx, 
	[Price Ex.] as PriceEx, 
	[Price Incl.] as PriceIncl,
	[Total Incl.] as TotalIncl,
	CASE WHEN ISNULL(MC.ModuleID,0) > 0 THEN 'Yes' ELSE 'No' END AS [ModuleCreated],
	DocStatus,
	ot.Value as OrderTypeName,
	ISNULL(ot.Colour,'#000000') as OrderTypeColor
FROM    (
    --Select Main items
    SELECT 
		CED.LineID as ActualLineID,
        convert(varchar,CED.Docid) + '#' + convert(varchar,lineid) + 'M'  as [LineID],
		(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [DocID]
        ,left('00000000', 8- len(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + convert(varchar,CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [Doc. No.]
        ,GroupName as [Group]
        ,ProjectName as [Project]
        ,StockCode as [Stock Code]
        ,StockID
        ,StockDescription as [Description]
        ,RC.Value AS [Report Category]
        ,Comments
        ,Company as [Supplier]
        ,Qty
        ,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount]
        ,dbo.fnFormatNumber(CostPriceEx ) as [Cost Ex.]
        ,dbo.fnFormatNumber(PriceEx ) as [Price Ex.]
        --,dbo.fnFormatNumber((PriceEx )* (TAX /100 + 1)) as [Price Incl.]
        

        ,dbo.fnFormatNumber(PriceEx * ((100 - (DiscPerc)) / 100)* ((ISNULL(Tax,1)) / 100 + 1)) as [Price Incl.]
        
        ,dbo.fnFormatNumber(CONVERT(FLOAT,PriceEx * Qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100))) as [Handling]
        
        --,dbo.fnFormatNumber(PriceEx * Qty * (TAX /100 + 1) ) as [Total Incl.]
        
        ,dbo.fnFormatNumber((PriceEx * ((100 - DiscPerc) / 100)) * Qty * (ISNULL(CED.Tax,1) / 100 + 1)) as [Total Incl.] 
        
        ,Rank
        ,-1000 as [Rank2]
        ,  0 AS [IsComponent]
        ,Descr
		,DocStatus
		,OrderTypeID
    FROM Cost_Estimate_Detail  CED
    LEFT JOIN (
        SELECT 
            DocID
            ,PreviousDocID
            ,RevisedToDoc
            ,Revision
            ,DocStatus
            ,ProjectID 
            ,Descr
            ,ROE
			,OrderTypeID
        FROM Cost_Estimate_Master
    ) CEM
    ON CED.DocID  = CEM.DocID
    LEFT JOIN (SELECT Entityid, Company FROM Entity) E 
    ON CED.SupplierID = E.Entityid
    LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
    ON CED.ProjectID = P.projectID
    LEFT JOIN Lookup RC 
    ON RC.LookupID = CED.ReportCategoryID
    where isnull(ComponentOfLineID,0)  = 0
    AND isnull(CEM.RevisedToDoc,0) = 0
	--AND ISNULL(CEM.DocStatus,'') = 'Accepted'
    AND isnull(CED.ProjectID, CEM.ProjectID) =  @ProjectID
    AND CEM.DocID NOT IN (SELECT DocID FROM ProjectBudgetQuotes WHERE ProjectID = @ProjectID)
    
    UNION ALL
    
    --Select component items
    SELECT 
		CED.LineID as ActualLineID,
        convert(varchar,CED.Docid) + '#' + convert(varchar,lineid) + 'C'  as [LineID],
		(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [DocID]
        ,left('00000000', 8- len(CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END)) + convert(varchar,CASE WHEN isnull(CEM.Revision,0) > 0 then isnull(CEM.PreviousDocID,CEM.DocID) ELSE  CEM.DocID END) as [Doc. No.]
        ,GroupName as [Group]
        ,null as [Project]
        ,'-    ' + StockCode as [Stock Code]
        ,StockID
        ,'-    ' + StockDescription as [Description]
        ,RC.Value AS [Report Category]
        , Comments
        ,Company as [Supplier]
        ,Qty
        ,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount]
        ,dbo.fnFormatNumber(CostPriceEx ) as [Cost Ex.]
        ,dbo.fnFormatNumber(PriceEx ) as [Price Ex.]
       --,dbo.fnFormatNumber((PriceEx )* (TAX /100 + 1)) as [Price Incl.]
       
        ,dbo.fnFormatNumber(PriceEx * ((100 - (DiscPerc)) / 100)* ((ISNULL(Tax,1)) / 100 + 1)) as [Price Incl.]
        
        ,dbo.fnFormatNumber(CONVERT(FLOAT,PriceEx * Qty * ((100 - isnull(discperc,0)) /100) / isnull(ROE,1)  * (isnull(HandlingFeePerc,0) /100))) as [Handling]
        
        --,dbo.fnFormatNumber(PriceEx * Qty * (TAX /100 + 1) ) as [Total Incl.]
        
        ,dbo.fnFormatNumber((PriceEx * ((100 - DiscPerc) / 100)) * Qty * (ISNULL(CED.Tax,1) / 100 + 1)) as [Total Incl.] 
        
        ,(SELECT Top 1 Rank From Cost_Estimate_Detail Where LineID = CED.ComponentOfLineID) 
        ,Rank as [Rank2]
        ,1 AS [IsComponent]
        ,Descr
		,DocStatus
		,OrderTypeID
    FROM Cost_Estimate_Detail CED
    LEFT JOIN (
        SELECT 
            DocID
            , PreviousDocID
            , RevisedToDoc
            , Revision
            , DocStatus
            , ProjectID 
            , Descr
            , ROE
			,OrderTypeID
        FROM Cost_Estimate_Master
    ) CEM
    ON CED.DocID  = CEM.DocID
    LEFT JOIN (SELECT Entityid, Company FROM Entity) E 
    ON CED.SupplierID = E.Entityid
    LEFT JOIN Lookup RC 
    ON RC.LookupID = CED.ReportCategoryID
    where isnull(ComponentOfLineID,0)  > 0
    AND isnull(CEM.RevisedToDoc,0) = 0
	--AND ISNULL(CEM.DocStatus,'') = 'Accepted'
    AND isnull(CED.ProjectID, CEM.ProjectID) =  @ProjectID
    AND CEM.DocID NOT IN (SELECT DocID FROM ProjectBudgetQuotes WHERE ProjectID = @ProjectID)
    ) A

LEFT JOIN Project_Budget_Modules_Created MC
	On MC.ProjectID = @ProjectID AND
		MC.LineID = RIGHT(LEFT(A.LineID, LEN(A.LineID) - 1), LEN(LEFT(A.LineID, LEN(A.LineID) - 1)) - CHARINDEX('#',A.LineID))
LEFT JOIN Lookup ot
	On A.OrderTypeID = ot.LookupID
		
 
 
ORDER BY  [Doc. No.],Rank,Rank2 
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
GO