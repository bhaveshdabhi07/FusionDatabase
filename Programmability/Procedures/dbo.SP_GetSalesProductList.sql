SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GetSalesProductList]
@RegionID int,
@ControlType varchar(500),
@Store varchar(500),
@Agent varchar(500),
@StartDate datetime,
@EndDate datetime
AS
Begin

select s.ProductCodes,s.ActualTotal,s.ActualNTF,s.ActualUpsell,s.TargetTotal,s.TargetNTF,s.TargetUpsell
from 
(select 
ps.ProductCodes,
SUM(ps.TargetSales) as TargetTotal,
(select SUM(NTFTarget) from Perx_Sales_Target where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) and
(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetNTF,
(select SUM(UpsellTarget) from Perx_Sales_Target where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) and
(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetUpsell,
(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'Y' AND (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) and 
(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualNTF,
(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'N' AND (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) and 
(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualUpsell,
(select SUM(ActualSales) from Perx_Sales where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) and
(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualTotal
from Perx_Sales_Target ps 
where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and (ps.Store = @Store OR @Store is null) and 
(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
group by ps.ProductCodes)S

End
GO