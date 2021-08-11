SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create PROCEDURE [dbo].[SP_ONBOARD_JOB_RECOMMEND](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@StaffDetailID as int
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2021/03/11
--Modified by : 
--Last modified :
--Comments    : 
Declare @Count int=0

select @Count=COUNT(jr.OnboardJobRecommendID) from OnboardJobRecommend jr
left join StaffOnboardPositions op on jr.OnboardJobPostionID=op.OnboardPositionID
left join OnboardJobDeparment jd on jd.OnboardJobDepID=op.DepartmentID
where jr.StaffDetailID=@StaffDetailID

select @Count AS 'RowCount',jr.OnboardJobRecommendID,jd.OnboardJobDepID DepartmentID,jd.DepartmentName,jr.OnboardJobPostionID,op.PositionName,jr.Comments
from OnboardJobRecommend jr
left join StaffOnboardPositions op on jr.OnboardJobPostionID=op.OnboardPositionID
left join OnboardJobDeparment jd on jd.OnboardJobDepID=op.DepartmentID
where jr.StaffDetailID=@StaffDetailID
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN jd.DepartmentName END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN jd.DepartmentName END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN op.PositionName END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN op.PositionName END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN jr.Comments END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN jr.Comments END DESC,
		CASE WHEN @SortBy = 0 
            THEN jd.DepartmentName END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO