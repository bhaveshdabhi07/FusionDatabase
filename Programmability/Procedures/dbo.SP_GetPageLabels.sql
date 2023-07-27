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
--created date  : fuck knows
--created by    : 
--modified by   : Dylan
--date modified : 2023/07/22 09:43 

--DECLARE @Module varchar(500) ='CRMCompany'
--DECLARE @Page varchar(500) = 'LABELS'
--DECLARE @UserLevelID int = 1
--DECLARE @TypeID int = NULL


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
left join OnlineLabelSetupPermission lp
	on lbl.LabelID = lp.LabelID
		AND lp.UserLevelID = @UserLevelID
		AND (lp.TypeID = @TypeID OR @TypeID IS NULL)
left join LabelControlPositionMapping lc 
	on lbl.LabelID = lc.LabelID
		AND lc.UserLevelID = @UserLevelID
		AND (lc.TypeID = @TypeID OR @TypeID IS NULL)
where lbl.Module = @Module 
	AND (@Page IS NULL OR lbl.Page = @Page)
order by ISNULL(lc.Position,lbl.Position)
GO