SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_CONTACT_NOTES]
AS
SELECT NoteID,DivID,convert(varchar,[date],103) as [DateCreated], NoteTypeID, lookup.value as [NoteType],users.UserID as [UserID],
users.username as [CreatedBy], users.username as [ModifiedBy],  Subject,  [Description],  
notes.EntityContactID as [EntityContactID], entitycontact.issupplier as [IsSupplier], substring(notes.Notes, 1,50) as [Notes] 
FROM notes   
LEFT JOIN users ON users.userid = notes.modifiedbyid 
LEFT JOIN lookup ON lookup.LookupID = notes.NoteTypeID
LEFT JOIN entitycontact ON entitycontact.EntityContactID = notes.EntityContactID
WHERE  (ISNULL(entitycontact.IsSupplier, 0) <> 1)
GO