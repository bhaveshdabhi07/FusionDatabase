SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE View [dbo].[V_PROJECT_NOTES]
as
select t.NoteID,t.ProjectID,t.EntityID,t.EntityContactID,t.DivID,t.Date,u.FirstName+' '+u.Surname as CreatedBy,
t.Subject,t.Description,m.FirstName+' '+m.Surname as ModifiedBy,notyp.Value as NoteType,t.NoteTypeID 
from Notes t join Users u
on t.createbyid = u.UserID
left join Users m
on t.createbyid = m.UserID
left join Lookup  notyp
on t.NoteTypeID = notyp.LookupID
and notyp.Class='notetype'
GO