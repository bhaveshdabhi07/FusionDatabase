SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[GetColumnsNameByGroup]
@GroupId int,
@Class nvarchar(100)
AS
BEGIN
select distinct am.StatusID,am.Position,l.Value as StatusName,am.isHidden,l.LookupID,am.Color as StatusColor,am.isShowInBottomBar,am.UseCustomColor
from Lookup l left join ActionStatusMapping am 
on l.LookupID=am.StatusID and am.ActionGroupID=@GroupId
where l.TempID=@GroupId  and l.Class = @Class
END
GO