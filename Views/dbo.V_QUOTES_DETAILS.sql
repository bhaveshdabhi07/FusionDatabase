SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_QUOTES_DETAILS]
AS
SELECT LineID, DocID, [Group],Project, StockID, [StockCode], [Description], [Comments],[Freight],ShippingDocID, SupplierID, [Supplier], DivisionID, SalesConsID, Qty, Discount, MarkupPerc,ContainerID, [CostEx], [PriceEx], Tax
FROM   (
                --Select Main items
                SELECT convert(varchar,lineid)  as [LineID], '' as [Type], case when DocID = 0 then 666666666666 else DocID end as DocID,GroupName as [Group],ProjectName as [Project],StockID,StockCode as [StockCode], StockDescription as [Description], Comments, L.Value as [Freight],CED.ShippingDocID, SupplierID, Company as [Supplier],DivisionID,SalesConsID,
                Qty,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount],MarkupPerc,ContainerID,
                CostPriceEx as [CostEx],
                PriceEx  as [PriceEx],
                Tax,
               -- Priceincl  as [PriceIncl],
                --TotalIncl  as [TotalIncl],
                Rank, -1000 as [Rank2]
                FROM Cost_Estimate_Detail  CED
                LEFT JOIN (SELECT Entityid, Company, SalesConsID FROM Entity) E
                ON CED.SupplierID = E.Entityid
                LEFT JOIN (SELECT ProjectID, ProjectName FROM Projects) P
                ON CED.ProjectID = P.projectID
                Left join (SELECT ShippingDocID, ShippingTypeID FROM Shipping_Master) SM
                ON CED.ShippingDocID = SM.ShippingDocID
                LEFT JOIN Lookup LS on SM.ShippingTypeID = LS.LookupID
                LEFT JOIN(SELECT LookupID, Value, Class FROM Lookup where class='FreightType') L on CED.ShippingDocID = L.LookupID
                where isnull(ComponentOfLineID,0)  = 0
      
                
                UNION ALL
                
                --Select component items
                SELECT convert(varchar,lineid)  as [LineID] ,'C' as [Type],DocID,Null as [Group],null as [Project], StockID,'-    ' + StockCode as [StockCode], '-    ' + StockDescription as [Description], Comments,L.Value as [Freight],CED.ShippingDocID, SupplierID, Company as [Supplier],DivisionID, SalesConsID,
                Qty,convert(varchar,Cast(isnull(DiscPerc,0) as money),1) + '%' as [Discount],MarkupPerc,ContainerID,
                CostPriceEx  as [CostEx],
                PriceEx  as [PriceEx],Tax,
               -- Priceincl  as [PriceIncl],
                --TotalIncl  as [TotalIncl],
                (SELECT Top 1 Rank From Cost_Estimate_Detail Where LineID = CED.ComponentOfLineID) ,Rank as [Rank2]
                FROM Cost_Estimate_Detail CED
                LEFT JOIN (SELECT Entityid, Company, SalesConsID FROM Entity) E
                ON CED.SupplierID = E.Entityid
                Left join (SELECT ShippingDocID, ShippingTypeID FROM Shipping_Master) SM
                ON CED.ShippingDocID = SM.ShippingDocID
                LEFT JOIN Lookup LS on SM.ShippingTypeID = LS.LookupID
                LEFT JOIN(SELECT LookupID, Value, Class FROM Lookup where class='FreightType') L on CED.ShippingDocID = L.LookupID
                where isnull(ComponentOfLineID,0)  > 0
                
                ) A


GO