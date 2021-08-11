SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[GET_REVIEW_SUMMARY_REPORT]
@Division as NVARCHAR(MAX) = null,
@BusinessUnit as NVARCHAR(MAX) = null,
@Staffs as NVARCHAR(MAX) = null,
@StartDate as DATETIME = null,
@EndDate as DATETIME = null,
@Reviews as NVARCHAR(MAX) = null
AS

/***************************************************************************
Created by        :     Freddy
Created date      :     2019/12/12
Last modified by  :     Bhavesh Dabhi
Last modified     :     2019/12/17
Comments		  :		Added Review Name in list
***************************************************************************/

Select 
	R.ReviewName,
	LD.Value AS [Division],
	LB.Value AS [BusinessUnit],
	S.JobDepartment as [BusinessUnitID],
	C.StaffID,
	S.FirstName + ' ' + S.Surname AS [StaffName],
	YEAR(R.EndDate) AS [Year],
	((SUM(C.Score * rr.[Weight]) / 100) / (select COUNT(*) from LinkLookup l where l.LinkedTo = R.ReviewMainID)) AS [Score]
From ReviewComments C
Left Join ReviewDetails RD
ON C.KeyPerformanceID = RD.ReviewID
LEft Join Review R
ON RD.ReviewMainID = R.ReviewMainID
LEFT JOIN ReviewReviewer rr on rr.ReviewID = CONVERT(VARCHAR(10), R.ReviewMainID) AND rr.StaffID = CONVERT(VARCHAR(10), C.StaffID) AND rr.ReviewerID = C.ReviewerID
Left Join Staff S
ON C.StaffID = S.StaffID
Left Join Lookup LB
ON S.JobDepartment = LB.LookupID
Left Join Lookup LD
ON S.Departmentid = LD.LookupID
where s.Departmentid IS NOT NULL AND YEAR(R.EndDate) IS NOT NULL AND
(@Division IS NULL OR CharIndex(','+convert(varchar,S.Departmentid)+',',','+@Division+',')>0) AND 
(@BusinessUnit IS NULL OR CharIndex(','+convert(varchar,S.JobDepartment)+',',','+@BusinessUnit+',')>0) AND 
(@Staffs IS NULL OR CharIndex(','+convert(varchar,S.StaffID)+',',','+@Staffs+',')>0) AND 
(@Reviews IS NULL OR CharIndex(','+convert(varchar,R.ReviewMainID)+',',','+@Reviews+',')>0) AND 
(@StartDate IS NULL OR CAST(R.EndDate as DATE) >= CAST(@StartDate as DATE)) AND 
(@EndDate IS NULL OR CAST(R.EndDate as DATE) <= CAST(@EndDate as DATE))
Group By R.ReviewMainID,R.ReviewName,LD.Value,LB.Value,S.JobDepartment,C.StaffID,S.FirstName,S.Surname,YEAR(R.EndDate)
Order By LB.Value,S.FirstName,S.Surname,YEAR(R.EndDate)
GO