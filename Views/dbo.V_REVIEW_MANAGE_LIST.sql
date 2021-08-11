SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[V_REVIEW_MANAGE_LIST]
AS
 select distinct r.ReviewMainID as ReviewID,rs.StaffID,s.Firstname+' '+s.Surname as StaffName,s.StaffPicture as ReviewiesPicture,r.ReviewName,rstat.Status,
s.JobDepartment,bu.Value as BusinessUnit,r.ReviewType,rs.ReviewMemberID,rs.Status as ReviewMainStatus,
ISNULL((select Top 1 DateModifiedDate from ReviewComments rc where rc.StaffID = rs.StaffID AND rc.ReviewerID = rr.ReviewerID
AND rc.KeyPerformanceID IN (select ReviewID from ReviewDetails rd where ReviewMainID = r.ReviewMainID)),rs.StartDate) as ReviewDate,
rs.StartDate,rs.EndDate,rs.DueDate,rstat.Comments,
rr.ReviewerID,rv.Firstname+' '+rv.Surname as ReviewerName,rv.Email,rv.StaffPicture as ReviewerPicture,r.ReviewStatus as OverallStatus 
from Review r
join ReviewStaff rs
on r.ReviewMainID = rs.ReviewID
join staff s
on rs.StaffID = s.StaffID
left join Lookup bu
on s.JobDepartment = bu.LookupID
left join ReviewReviewer rr
on r.ReviewMainID =  rr.ReviewID and rr.StaffID = rs.StaffID
left join staff rv
on rr.ReviewerID = rv.StaffID
left join ReviewStatus rstat
on rstat.ReviewID = rs.ReviewID  and rstat.StaffID = rs.StaffID and rstat.ReviewerID = rr.ReviewerID 
where rs.IsNotCreated IS NULL
GO