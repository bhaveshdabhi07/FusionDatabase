SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPageLabelsNoLogin]
(
@Module varchar(500),
@UserLevelID int = null, 
@Page varchar(500)
)
AS
--created date  : 2023/07/23 09:43 
--created by    : Dylan
--modified by   : Bhavesh Dabhi
--date modified : 2025/05/20 
--comments		: allow multiple pages to get the lables

--DECLARE @Module varchar(500) ='CRMCompany'
--DECLARE @Page varchar(500) = 'LABELS'

 SELECT iif(value='',null,value) ModulePage into #Pages FROM STRING_SPLIT(@Page,',')

IF(@UserLevelID IS NULL)
BEGIN
	set @UserLevelID = (select UserLevelID from UserLevel where UserLevel = 'Staff Onboarding')
END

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
	(CASE WHEN ISNULL(lp.IsRequired,0) = 1 OR ISNULL(lbl.isMandaory,0) = 1 THEN ' <span style=''color:red''>*<span>' ELSE '' END) as RequiredChar,
	lp.HelpInfo,
	lbl.UserModuleID,
  ISNULL(lp.IsAuditTrail,0) as isAuditTrail,
   lp.BGColor
from OnlineLabelSetup lbl
left join OnlineLabelSetupPermission lp
	on lbl.LabelID = lp.LabelID AND lp.UserLevelID = @UserLevelID
left join LabelControlPositionMapping lc 
	on lbl.LabelID = lc.LabelID AND lc.UserLevelID = @UserLevelID
left join #Pages lblpg 
	on lbl.Page=lblpg.ModulePage
where lbl.Module = @Module 
	AND (@Page IS NULL OR lblpg.ModulePage is not null)
order by ISNULL(lc.Position,lbl.Position)
GO