SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GetShiftList_Report_OLD]
(
	@Start AS INT,
	@Length AS INT,
	@SortColumn AS INT,
	@SortDir AS NVARCHAR(10),
	@Region As varchar(max)
)
AS
/***************************************************************************
Created by		:	Hemanshu
Created date	:	19/03/2019
Last modified by:	Hemanshu
Last modified	:	 27/03/2019
*************************************************************************/
BEGIN

	SELECT * 
	FROM (
		SELECT COUNT (*) OVER () AS ROW_COUNT, ROW_NUMBER() OVER (ORDER BY 
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.DivisionName END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.DivisionName END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.NightShiftHours END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.NightShiftHours END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.Overtime END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.Overtime END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.RequiredHours END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.RequiredHours END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.SaturdayHours END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.SaturdayHours END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.SundayHours END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.SundayHours END desc,
										CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Holiday END,
										CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Holiday END desc
									  ) AS 'RowNumber',  * 
		FROM (
				select distinct  st.DivisionID,ld.value as DivisionName, ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,0),0) as TotalHours,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,1),0) as SaturdayHours,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,2),0) as SundayHours,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,3),0) as RequiredHours,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,4),0) as NightShiftHours,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,5),0) as Holiday,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,6),0) as Overtime,
				ISNULL([dbo].[fn_GetTotalHours](st.DivisionID,7),0) as TATime
				 from Shift_Planner_Details sp
				join ShiftType st on sp.ShiftType = st.ShiftTypeID
				join Lookup ld on ld.LookupID = st.DivisionID
				where
				 (@Region IS NULL OR ld.Value like '%'+@Region+'%')
			)B
	)C
	WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start) OR @Length = -1);


END
GO