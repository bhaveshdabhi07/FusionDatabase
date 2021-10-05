SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DOCUMENT_EXCEPTION_REPORT]
@Divisions nvarchar(max) = null,
@BusinessUnit nvarchar(max) = null,
@Staffs nvarchar(max) = null,
@DocumentTypes nvarchar(max) = null
AS

Declare @PendingStatusID int
set @PendingStatusID = (select TOP 1 LookupID from Lookup where Class = 'StaffApprovalStatus' AND Value = 'Approved')

select
l.LookupID as DocumentTypeID,
l.Value as DocType,
s.StaffID,
s.Firstname +' '+s.Surname as StaffName,
s.StaffPicture,
dp.Value as Division,
b.Value as BusinessUnit,
p.Value as Position,
s.StaffNum
from Staff s
join Users u on s.StaffID = u.StaffID
CROSS JOIN (select * from Lookup where Class = 'MiDetailsDoc') l
left join Lookup dp on s.Departmentid = dp.LookupID
left join Lookup b on s.JobDepartment = b.LookupID
left join Lookup p on s.position = p.LookupID
where ISNULL(s.isActive,0) = 1 AND l.LookupID NOT IN
(
select DISTINCT sdpa.DocumentType from Staff_PendingApproval spa
join StaffDocuments_ApprovalPending sdpa on spa.ID = sdpa.StaffApprovalPendingID where spa.StaffID = s.StaffID AND (ISNULL(spa.Status,'') != 'Complete' OR ISNULL(sdpa.ApprovalStatus,0) != @PendingStatusID)
)

AND (@Divisions IS NULL OR (CharIndex(',' + convert(varchar, s.Departmentid) +',' ,  ',' + @Divisions + ',') > 0))
AND (@BusinessUnit IS NULL OR (CharIndex(',' + convert(varchar, s.JobDepartment) +',' ,  ',' + @BusinessUnit + ',') > 0))
AND (@Staffs IS NULL OR (CharIndex(',' + convert(varchar, s.StaffID) +',' ,  ',' + @Staffs + ',') > 0))
AND (@DocumentTypes IS NULL OR (CharIndex(',' + convert(varchar, l.LookupID) +',' ,  ',' + @DocumentTypes + ',') > 0))
GO