SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_PROJECT_DOCUMENTS]
AS
select t.EntityDocumentID,t.ProjectID,t.EntityID,t.EntityContactID,t.DateLinked,doctyp.Value as DocType,t.Name,t.Path,t.Approved,t.Description from EntityDocument t
left join Lookup doctyp
on t.DocTypeID = doctyp.LookupID
where doctyp.Class='documenttype'
GO