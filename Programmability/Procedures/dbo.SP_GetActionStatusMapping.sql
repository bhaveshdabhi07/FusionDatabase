SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_GetActionStatusMapping]

@GroupId int,
@Class nvarchar(100)

AS
BEGIN

select distinct am.StatusID,am.Position,l.Value as StatusName,am.isHidden,l.LookupID,am.Color as StatusColor 
from Lookup l 
left join ActionStatusMapping am 
on l.LookupID=am.StatusID and am.ActionGroupID=@GroupId
where l.Class = @Class

END
GO