SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--cv_Print_JobCard_Stock
CREATE  proc  [dbo].[SP_JobCard_Stock]

@JobID AS bigint

as 
DECLARE @ProjectID as integer
Declare @CommentsBelow as bit

SET @ProjectID = @JobID
Set @CommentsBelow  =  (SELECT Top 1 isnull(Selected,0) from crmSetup where variable = 'CommentsBelow')

Select * from 
(
SELECT 
    Supplier,
    Code, 
    [Description], 
    Qty, 
    [Price],
    [Tax],
    [Disc],
    [Units],
    [Unit Price],
    Rank,
    [rank2], 
    [Comments], 
    [Group Name],
    [Project Name],
    
    EntityID,
    DBO.GetEntityDivisions(EntityID) AS Divisions,
    DBO.GetEntityGroup(EntityID) AS Groups
    ,@JobID as ProjectID
    
FROM 
(
    SELECT 
        e.Company As Supplier,
        Js.StockCode as [Code], 
        Js.StockDescription as [Description],
        convert(varchar, Qty) as [Qty], 
        CONVERT(VARCHAR, CAST(PriceEx * Qty as MONEY),1) as [Price] ,
        CONVERT(VARCHAR, CAST(PriceEx as MONEY),1) as [Unit Price] ,
        Js.Tax as [Tax],
        DiscPerc as [Disc],
        isnull(L.Value,'') as [Units],
        0 as [Rank2],
        LineID as [rank]
        ,JS.comments as [Comments]
        ,GroupName as [Group Name]
        ,isnull(ps.ProjectName,'') as [Project Name]
        ,PE.EntityID
        
    FROM Job_Stock js
    LEFT JOIN Entity e 
		ON js.SupplierID = e.EntityID
    Left Join Accstock A 
		on A.StockID=JS.StockID
    Left Join Lookup L 
		on L.LookupID = A.Soldby
    Left Join Projects Ps 
		on isnull(Js.ProjectID,JS.DocID) = Ps.ProjectID
	LEFT JOIN Entity PE
		On PE.EntityID = Ps.EntityID 
    LEFT JOIN crmSetup CS
		On CS.Variable = 'PrintComponents' AND CS.custValue= 'Job PrintOut'
    
    WHERE isnull(Js.ProjectID,JS.DocID) = @ProjectID AND (CASE WHEN ISNULL(CS.Selected,0) = 0 THEN ISNULL(JS.ComponentOfLineID,0) ELSE 0 END) = 0
    
    UNION ALL
  
    SELECT 
        NULL As Supplier,
        NULL as [Code], 
        isnull(JS.Comments,'') as [Description],
        NULL as [Qty], 
        NULL as [Price],
		Null as [Unit Price],
        Null as [Tax],
        Null as [Disc],
        Null as [Units],
        1 as [Rank2],
        LineID as [rank]
        ,null as [Comments]
         ,null as [Group Name]
        ,null  as [Project Name]
        ,NULL AS EntityID
      
        FROM Job_Stock js
    LEFT JOIN Entity e ON 
    js.SupplierID = e.EntityID
    WHERE isnull(Js.ProjectID,JS.DocID) = @ProjectID
    AND @CommentsBelow = 1
    AND ltrim(rtrim(isnull(JS.Comments,''))) <> ''

	UNION ALL
    
    SELECT null as [Supplier],null as [Code], null as [Description], null as [Qty], null as [Price] ,Null as [Unit Price],Null as [Tax],Null as [DIsc],Null as [Units],3 as [Rank2],99999999 as [rank], null as [Comments],null as [Group Name],null as [Project Name], NULL AS EntityID
    UNION ALL
    
    SELECT 
        LL.Value AS [Model Type],
        MD.Framalink,
        MD.SerialNo,
        MD.LicenceNo,
        MD.CDNo, 
		'',
        ''
        ,''
        ,'',
        2,
        ProjectMachineID as [rank]
        , '' as [Comments]
        ,'' as [Group Name]
        ,'' as [Project Name]
        ,E.EntityID AS EntityID
      
    FROM ProjectMachine PM
    LEFT JOIN MachineDetails MD 
		ON MD.MachineConfigID = PM.MachineID
    LEFT JOIN LinkLookup LL 
		ON LL.LinkLookupID = MD.ModelTypeID 
    LEFT JOIN Lookup L 
		ON L.LookupID = LL.LinkedTo 
	LEFT JOIN Projects P
		On P.ProjectID = PM.ProjectID
	LEFT JOIN Entity E
		On E.EntityID = P.EntityID
    WHERE PM.ProjectID = @ProjectID
) A
) X Order by Rank,Rank2
GO