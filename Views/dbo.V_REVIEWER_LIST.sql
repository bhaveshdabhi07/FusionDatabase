SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE VIEW [dbo].[V_REVIEWER_LIST]
AS
select isnull(rr.ReviewMemberID,0) as ReviewMemberID,isnull(rr.ReviewID,0) as ReviewID,stf.StaffID as RevieweeID,stf.Firstname+' '+stf.Surname as Reviewee,rvr.StaffID as ReviewerID,rvr.Firstname+' '+rvr.Surname as ReviewerName,rvr.Email,rr.[Weight],rvr.StaffNum,rvr.JobDepartment,bu.Value,(case when rc.ReviewMemberID is null then 0 else 1 end) as IsCollaborator
from Staff stf
right join ReviewReviewer rr on rr.StaffID=stf.StaffID
left join Staff rvr on rr.ReviewerID = rvr.StaffID
left join lookup bu on rvr.JobDepartment = bu.LookupID
left join ReviewCollaborator rc on rr.ReviewerID = rc.StaffID and rc.ReviewID = rr.ReviewID

GO