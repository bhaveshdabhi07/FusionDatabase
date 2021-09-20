SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_JOB_TIMELINE_REPORT]
@Divisions nvarchar(max),
@BusinessUnit nvarchar(max),
@AssignedTo nvarchar(max),
@EntityID int,
@JobNo varchar(max),
@ShowCompleted bit
AS
/************************************************************************************
Created By		:	Mubin Saiyed
Created On		:	2020/08/21
Modified By		:	Bhavesh Dabhi
Modified On		:	2021/08/10
Comments		:	Resolved the issue of Company filter
************************************************************************************/
WITH CTE AS(
    SELECT rownum = ROW_NUMBER() OVER(ORDER BY jsl.Date),
    jsl.jStatus, jsl.CurrentStatus,jsl.Date,jsl.JobID,
	jsl.Comments,jsl.GeoLocation as Location
	FROM JobStatus_Log jsl
	join Projects j on jsl.JobID =j.ProjectID
	left join Users u on j.CreatedBy = u.UserID
	left join Staff s on u.StaffID = s.StaffID
	Left Join Lookup LSTAT
	ON j.ProjectStateID = LSTAT.LookupID
	where 
	(@Divisions IS NULL OR (CharIndex(',' + convert(varchar, j.DivID) +',' ,  ',' + @Divisions + ',') > 0)) AND
	(@BusinessUnit IS NULL OR (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0)) AND
	(@AssignedTo IS NULL OR (CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @AssignedTo + ',') > 0)) AND
	(@EntityID IS NULL OR j.EntityID = @EntityID) AND
	(@JobNo IS NULL OR j.ProjectID LIKE '%' + @JobNo + '%') AND
	(@ShowCompleted = 0 OR (@ShowCompleted = 1 AND ISNULL(LSTAT.Value,'') LIKE '%complete%'))
)
SELECT
CTE.JobID,
CTE.CurrentStatus,
nex.CurrentStatus as NextStatus,
    CTE.Date,
     (CASE WHEN CTE.jStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END) NextDate,
	convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.jStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))/3600))+ ':'
	+ convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.jStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))%3600/60)) +':' 
	+ convert(varchar(5),CEILING(DateDiff(s, CTE.Date,  (CASE WHEN CTE.jStatus = '-' AND nex.Date IS NULL THEN GETDATE() ELSE nex.Date END))%60)) as TimeDiff,
CTE.Location,
CTE.Comments
FROM CTE
LEFT JOIN CTE nex ON nex.rownum = CTE.rownum + 1 AND nex.JobID = CTE.JobID
where 
((CTE.jStatus = '-' AND nex.Date IS NULL) OR nex.Date IS NOT NULL)
AND ISNULL(CTE.CurrentStatus,'') != '-'
AND ISNULL(nex.CurrentStatus,'') != '-'
GO