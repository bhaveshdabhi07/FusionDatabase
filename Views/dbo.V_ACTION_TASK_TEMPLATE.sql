SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE   View [dbo].[V_ACTION_TASK_TEMPLATE]
as
select tsk.*,acg.Value ActionBoardName,act.Value ActionTypeName,tat.Value TaskTypeName,isnull(tat.Colour,'#000000') TaskTypeColor,
tst.Value ActionTaskStatusName,isnull(tst.Colour,'#000000') ActionTaskStatusColor
from ActionTaskTemplate tsk
left join  Lookup acg
on tsk.ActionBoardID = acg.LookupID
left join  Lookup act
on tsk.ActionTypeID = act.LookupID
left join  Lookup tat
on tsk.TaskTypeID = tat.LookupID
left join  Lookup tst
on tsk.ActionTaskStatusID = tst.LookupID
GO