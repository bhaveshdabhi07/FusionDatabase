SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE       View [dbo].[V_CHECK_LIST_TEMPLATE]
AS
select chk.JobCheckListTemplateId,chk.ModuleName,chk.ModuleTypeId,chk.Questions,chk.checklistTypeID,chk.Comments,
chk.IsRequireCompletion,chk.ActionBoardID,chktyp.Value as QuestionType,modtyp.Value as ModuleType,
chk.TypeID,chk.SubTypeID,chk.StatusID,chk.[Order],chk.IsForceComment,chk.IsAppRequireImage,
chk.PassedStatusID,chk.FailedStatusID
from JobCheckListTemplate chk
left join  (select * from Lookup where Class = 'checklisttype') chktyp
on chk.checklistTypeID = chktyp.LookupID
left join  (select * from Lookup) modtyp
on chk.ModuleTypeId = modtyp.LookupID
GO