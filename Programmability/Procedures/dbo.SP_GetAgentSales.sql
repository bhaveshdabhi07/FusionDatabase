SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO







CREATE Procedure [dbo].[SP_GetAgentSales]
@Start AS INT,
@Length AS INT,
@SortColumn AS INT,
@SortDir AS NVARCHAR(10),
@RegionID int,
@Store varchar(500),
@Agent varchar(500),
@AgentReference varchar(500),
@ControlType varchar(500),
@StartDate datetime,
@EndDate datetime
AS
Begin


SELECT * 
	FROM(
		SELECT ROW_NUMBER() OVER (ORDER BY --A.[StaffName]
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Agent)) END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN RTRIM(LTRIM(B.Agent)) END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN RTRIM(LTRIM(B.AgentReference)) END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN RTRIM(LTRIM(B.AgentReference)) END desc,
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
			select s.RegionID,s.RegionName,s.Store,s.Agent,s.AgentReference,s.Type,s.ActualTotal,s.ActualNTF,s.ActualUpsell,s.TargetTotal,s.TargetNTF,s.TargetUpsell
			from 
			(select 
			ps.RegionID,
			l.Value as RegionName,
			ps.Store,
			ps.Agent,
			ps.AgentReference,
			'Total Sales' as [Type],
			SUM(ps.TargetSales) as TargetTotal,
			(select SUM(TargetSales) from Perx_Sales_Target where PerformanceScore = 'Y' AND (RegionID = ps.RegionID) and (LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store)))) and (LOWER(LTRIM(RTRIM(Agent))) = LOWER(LTRIM(RTRIM(ps.Agent)))) and (LOWER(LTRIM(RTRIM(SUBSTRING(AgentReference, PATINDEX('%[^0 ]%', AgentReference + ' '), LEN(AgentReference))))) = LOWER(LTRIM(RTRIM(SUBSTRING(ps.AgentReference, PATINDEX('%[^0 ]%', ps.AgentReference + ' '), LEN(ps.AgentReference)))))) AND (CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetNTF,
			(select SUM(TargetSales) from Perx_Sales_Target where PerformanceScore = 'N' AND (RegionID = ps.RegionID) and (LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store)))) and (LOWER(LTRIM(RTRIM(Agent))) = LOWER(LTRIM(RTRIM(ps.Agent)))) and (LOWER(LTRIM(RTRIM(SUBSTRING(AgentReference, PATINDEX('%[^0 ]%', AgentReference + ' '), LEN(AgentReference))))) = LOWER(LTRIM(RTRIM(SUBSTRING(ps.AgentReference, PATINDEX('%[^0 ]%', ps.AgentReference + ' '), LEN(ps.AgentReference)))))) AND (CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(Period + '01') WHEN 1 THEN CAST((Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))) as TargetUpsell,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'Y' AND (RegionID = ps.RegionID) and (LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store)))) and (LOWER(LTRIM(RTRIM(Agent))) = LOWER(LTRIM(RTRIM(ps.Agent)))) and (LOWER(LTRIM(RTRIM(SUBSTRING(AgentReference, PATINDEX('%[^0 ]%', AgentReference + ' '), LEN(AgentReference))))) = LOWER(LTRIM(RTRIM(SUBSTRING(ps.AgentReference, PATINDEX('%[^0 ]%', ps.AgentReference + ' '), LEN(ps.AgentReference)))))) and (CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualNTF,
			(select SUM(ActualSales) from Perx_Sales where PerformanceScore = 'N' AND (RegionID = ps.RegionID) and (LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store)))) and (LOWER(LTRIM(RTRIM(Agent))) = LOWER(LTRIM(RTRIM(ps.Agent)))) and (LOWER(LTRIM(RTRIM(SUBSTRING(AgentReference, PATINDEX('%[^0 ]%', AgentReference + ' '), LEN(AgentReference))))) = LOWER(LTRIM(RTRIM(SUBSTRING(ps.AgentReference, PATINDEX('%[^0 ]%', ps.AgentReference + ' '), LEN(ps.AgentReference)))))) and (CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualUpsell,
			(select SUM(ActualSales) from Perx_Sales where (RegionID = ps.RegionID) and (LOWER(LTRIM(RTRIM(Store))) = LOWER(LTRIM(RTRIM(ps.Store)))) and (LOWER(LTRIM(RTRIM(Agent))) = LOWER(LTRIM(RTRIM(ps.Agent)))) and (LOWER(LTRIM(RTRIM(SUBSTRING(AgentReference, PATINDEX('%[^0 ]%', AgentReference + ' '), LEN(AgentReference))))) = LOWER(LTRIM(RTRIM(SUBSTRING(ps.AgentReference, PATINDEX('%[^0 ]%', ps.AgentReference + ' '), LEN(ps.AgentReference)))))) and(CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR CAST(CreationDate as Date) >= Cast(@StartDate as Date)) and 
			(@EndDate is null OR CAST(CreationDate as Date) <= Cast(@EndDate as Date))) as ActualTotal
			from Perx_Sales_Target ps 
			join Lookup l on ps.RegionID = l.LookupID
			where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.Store = @Store OR @Store is null) and (ps.Agent = @Agent OR @Agent is null) and (ps.AgentReference = @AgentReference OR @AgentReference is null) and  (ps.CustomerType = @ControlType OR @ControlType is null) and
			(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
			(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
			group by ps.RegionID,l.Value,ps.Store,ps.Agent,ps.AgentReference)S

			) B
	)C
	
	WHERE C.RowNumber > @Start AND (C.RowNumber <= (@length+@Start) OR @Length = -1)

	select COUNT(*) from 
					(
					select 
						ps.RegionID,
						ps.Agent,
						ps.AgentReference
						from Perx_Sales_Target ps 
						where (ps.RegionID = @RegionID OR @RegionID is null) and (ps.Store = @Store OR @Store is null) and (ps.Agent = @Agent OR @Agent is null) and (ps.AgentReference = @AgentReference OR @AgentReference is null) and (ps.CustomerType = @ControlType OR @ControlType is null) and
						(@StartDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) >= DATEADD(mm, DATEDIFF(mm, 0, Cast(@StartDate as Date)), 0)) and 
						(@EndDate is null OR (CASE ISDATE(ps.Period + '01') WHEN 1 THEN CAST((ps.Period + '01') as Date) ELSE null END) <= DATEADD (dd, -1, DATEADD(mm, DATEDIFF(mm, 0, Cast(@EndDate as Date)) + 1, 0)))
						group by ps.RegionID,ps.Store,ps.Agent,ps.AgentReference
					)S

End
GO