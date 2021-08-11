SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_JOB_NOTES]
AS
SELECT NoteID, convert(varchar,[date],101) as [Date], ProjectID, EntityID,
u.username as [CreatedBy],
mod.username as [ModifiedBy],
Subject, [Description],
substring(Notes, 1,50) as [Notes]
From notes
left join users u on u.userid = notes.createbyid
left join users mod  on mod.userid = notes.modifiedbyid
GO