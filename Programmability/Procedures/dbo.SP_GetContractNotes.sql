SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_GetContractNotes]
(
@Year int = null,
@ContractTypeID int = null,
@OccLevelID int = null,
@OccCatID int = null
)
AS
select 
N.NoteID,
N.ProjectID,
N.EntityID as ClientID,
N.EntityContactID as ContactID,
N.DivID,
N.Date as DateAdded,
u.FirstName + ' ' + u.Surname as CreatedBy,
N.Subject,
N.Description,
m.FirstName + ' ' + m.Surname as ModifiedBy,
l.Value as NoteType,
N.NoteTypeID,
cb.StaffPicture as CreatedByImagePath,
mb.StaffPicture as ModifiedByImagePath,
nd.FilePath
from Notes N
join (select * from ContractNoteMapping 
where [Year] = @Year AND ContractTypeID = @ContractTypeID AND OccCatID = @OccCatID 
AND OccLevelID = @OccLevelID) CNM 
on N.NoteID = CNM.NoteID
left join Users u on N.createbyid = u.UserID
left join Users m on N.ModifiedByID = m.UserID
left join Lookup l on N.NoteTypeID = l.LookupID
left join Staff cb on u.StaffID = cb.StaffID
left join Staff mb on u.StaffID = mb.StaffID
left join NoteDocument nd on N.NoteID = nd.NoteID
GO