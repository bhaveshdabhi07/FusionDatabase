SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE View [dbo].[V_ENTITYDOCUMENT_LIST]
AS
select 
endoc.EntityDocumentID, endoc.EntityID,ent.Company,endoc.EntityContactID,ec.FirstName +' '+ ec.Surname as Contact,endoc.Name, endoc.Path,endoc.Description, 
endoc.DateLinked,endoc.DocTypeID,ltype.Value as DocumentType,endoc.staffid,usr.FirstName+' '+usr.Surname as CreatedBy, endoc.DocumentStatus
from EntityDocument endoc
left join Entity ent
on endoc.EntityID = ent.EntityID
left join EntityContact ec
on endoc.EntityContactID = ec.EntityContactID
left join Lookup ltype
on  endoc.DocTypeID = ltype.LookupID
left join Users usr
on endoc.StaffID = usr.StaffID

GO