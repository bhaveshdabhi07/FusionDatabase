SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[V_COMMON_NOTE_LIST] AS
select nt.*,ISNULL(usr.FirstName,'') +' '+ ISNULL(usr.Surname,'')  as CreatedBy,ISNULL(md.FirstName,'') +' '+ ISNULL(md.Surname,'') as ModifiedBy,ntyp.Value as NoteType  
, lead.LeadName, deal.LeadName as DealName
from Notes nt
left join Users usr on nt.createbyid = usr.UserID
left join Users md on nt.ModifiedByID = md.UserID
left join Lookup ntyp on nt.NoteTypeID = ntyp.LookupID
left join LeadDetails lead on lead.LeadID = nt.LeadID
left join LeadDetails deal on deal.LeadID = nt.DealID
GO