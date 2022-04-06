SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPageLabels]
(
@Module varchar(500),
@Page varchar(500),
@UserLevelID int,
@TypeID int
)
AS
select 
lbl.LabelID,
lbl.Module,
lbl.Page,
ISNULL(lp.LableDescription,lbl.LabelName) as Label,
lbl.Description,
ISNULL(lp.IsVisible,1) as isVisible,
ISNULL(lp.IsDisable,0) as isDisabled,
ISNULL(lbl.isMandaory,0) as isMandatory,
ISNULL(lp.IsRequired,0) as isRequired,
ISNULL(lp.Color,'#ccc') as Color,
ISNULL(lc.Position,lbl.Position) as Position,
(CASE WHEN ISNULL(lp.IsVisible,1) != 1 THEN 'Hidden' ELSE '' END) as VisibleClass,
(CASE WHEN ISNULL(lp.IsDisable,0) = 1 THEN 'disabled' ELSE '' END) as DisabledClass,
(CASE WHEN ISNULL(lp.IsRequired,0) = 1 OR ISNULL(lbl.isMandaory,0) = 1 THEN ' reqField' ELSE '' END) as RequiredClass,
(CASE WHEN ISNULL(lp.IsRequired,0) = 1 OR ISNULL(lbl.isMandaory,0) = 1 THEN ' <span style=''color:red''>*<span>' ELSE '' END) as RequiredChar
from OnlineLabelSetup lbl
left join (select * from OnlineLabelSetupPermission where UserLevelID = @UserLevelID AND 
((@TypeID is not null and TypeID = @TypeID) or (@TypeID is null and TypeID is null))) lp 
on lbl.LabelID = lp.LabelID
left join (select * from LabelControlPositionMapping where UserLevelID = @UserLevelID AND 
((@TypeID is not null and TypeID = @TypeID) or (@TypeID is null and TypeID is null))) lc 
on lbl.LabelID = lc.LabelID
where lbl.Module = @Module AND (@Page IS NULL OR lbl.Page = @Page)
order by ISNULL(lc.Position,lbl.Position)
GO