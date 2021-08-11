SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GetAllProductList]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@RegionID AS int,
@ControlType AS varchar(500),
@Store AS varchar(500),
@Agent AS varchar(500),
@AgentReference AS varchar(500),
@StartDate AS datetime,
@EndDate AS datetime
AS
Begin

 SELECT * 
	FROM(
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.ProductCodes END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.ProductCodes END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.TargetTotal END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.TargetTotal END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.TargetNTF END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.TargetNTF END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.TargetUpsell END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.TargetUpsell END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.ActualTotal END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.ActualTotal END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.ActualNTF END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.ActualNTF END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.ActualUpsell END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.ActualUpsell END desc
									  ) AS 'RowNumber',  * 
		FROM(
			select s.ProductCodes,s.ActualTotal,s.ActualNTF,s.ActualUpsell,s.TargetTotal,s.TargetNTF,s.TargetUpsell
			from 
			(select 
			ps.ProductCodes,
			SUM(ps.TargetSales) as TargetTotal,
			(select SUM(NTFTarget) from Perx_Sales_Target where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) AND
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetNTF,
			(select SUM(UpsellTarget) from Perx_Sales_Target where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) AND
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetUpsell,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'Y' AND (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) AND
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualNTF,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'N' AND (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) AND
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualUpsell,
			(select SUM(ActualSales) from Perx_Sales where (RegionID = @RegionID OR @RegionID is null) and LOWER(LTRIM(RTRIM(ProductCodes))) = LOWER(LTRIM(RTRIM(ps.ProductCodes))) and (CustomerType = @ControlType OR @ControlType is null) and (Store = @Store OR @Store is null) AND
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualTotal
			from Perx_Sales_Target ps 
			join Lookup l on ps.RegionID = l.LookupID
			where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and (ps.Store = @Store OR @Store is null) AND
			(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
			group by ps.ProductCodes)S

		) B
	)C
	
	WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)



	select COUNT(*) from 
					(select 
					ps.ProductCodes,
					SUM(ps.TargetSales) as TargetTotal
					from Perx_Sales_Target ps 
					where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and (ps.Store = @Store OR @Store is null) AND
					(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
					(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
					group by ps.ProductCodes)S

End
GO