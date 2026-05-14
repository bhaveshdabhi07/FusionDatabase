SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE View [dbo].[V_CHECK_LIST_TEMPLATE]
AS
select 
chk.JobCheckListTemplateId,
chk.ModuleName,
chk.ModuleTypeId,
chk.Questions,
chk.checklistTypeID,
chk.Comments,
chk.IsRequireCompletion,
chk.ActionBoardID,
chktyp.Value as QuestionType,
isnull(chktyp.Colour,'#000000') as QuestionTypeColor,
modtyp.Value as ModuleType,
chk.TypeID,
chk.SubTypeID,
chk.StatusID,
chk.[Order],
chk.IsForceComment,
chk.IsAppRequireImage,
chk.PassedStatusID,
chk.FailedStatusID,
tp.Value as TypeName,
st.Value as StatusName,
subtp.Value as SubTypeName,
ab.Value as BoardName,
chk.IsRequiresDocumentUpload,
chk.IsForceProjectDates
from JobCheckListTemplate chk
left join  (select * from Lookup where Class = 'checklisttype') chktyp
on chk.checklistTypeID = chktyp.LookupID
left join Lookup modtyp
on chk.ModuleTypeId = modtyp.LookupID
left join Lookup ab
on chk.ActionBoardID = ab.LookupID
left join Lookup tp
on chk.TypeID = tp.LookupID
left join Lookup st
on chk.StatusID = st.LookupID
left join Lookup subtp
on chk.SubTypeID = subtp.LookupID
GO