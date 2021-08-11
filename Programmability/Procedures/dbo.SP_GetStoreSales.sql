SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_GetStoreSales]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@RegionID int,
@Store varchar(500),
@ControlType varchar(500),
@StartDate datetime,
@EndDate datetime
AS
Begin

SELECT * 
	FROM(
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Store)) END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.TargetTotal END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.TargetTotal END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.TargetNTF END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.TargetNTF END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.TargetUpsell END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.TargetUpsell END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.ActualTotal END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.ActualTotal END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.ActualNTF END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.ActualNTF END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.ActualUpsell END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.ActualUpsell END desc
									  ) AS 'RowNumber',  * 
		FROM(
			select s.RegionID,s.RegionName,s.Store,s.Type,s.ActualTotal,s.TargetTotal,s.ActualNTF,s.ActualUpsell,s.TargetNTF,s.TargetUpsell
			from 
			(select 
			ps.RegionID,
			l.Value as RegionName,
			ps.Store,
			'Total Sales' as [Type],
			SUM(ps.TargetSales) as TargetTotal,
			(select SUM(NTFTarget) from Perx_Sales_Target where RegionID = ps.RegionID and LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store))) and (CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetNTF,
			(select SUM(UpsellTarget) from Perx_Sales_Target where RegionID = ps.RegionID and LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store))) and (CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetUpsell,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'Y' AND RegionID = ps.RegionID and LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store))) and (CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualNTF,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'N' AND RegionID = ps.RegionID and LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store))) and (CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualUpsell,
			(select SUM(ActualSales) from Perx_Sales where RegionID = ps.RegionID and LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store))) and (CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualTotal
			from Perx_Sales_Target ps 
			join Lookup l on ps.RegionID = l.LookupID
			where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.Store = @Store OR @Store is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and 
			(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
			group by ps.RegionID,l.Value,ps.Store)S

			) B
		)C
		
		WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)


		select COUNT(*) from 
					(
						select 
						ps.RegionID,
						ps.Store
						from Perx_Sales_Target ps 
						where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.Store = @Store OR @Store is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and
						(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
						(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
						group by ps.RegionID,ps.Store
					)S

End
GO