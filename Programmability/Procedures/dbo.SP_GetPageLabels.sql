SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetPageLabels]  
(  
@Module varchar(500),  
@Pages varchar(500),  
@UserLevelID int,  
@TypeID int  
)  
AS 
--created date  : fuck knows  
--created by    :   
--modified by   : Bhavesh Dabhi 
--date modified : 2026/04/16   
--Comments		: Added Data Change and Fire SP code
 
 SELECT iif(value='',null,value) ModulePage into #Pages FROM STRING_SPLIT(@Pages,',')
DECLARE @EnableJobTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')  
DECLARE @EnableTicketTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_TICKET_TYPE_CONFIGURATION') 
DECLARE @EnableProjectTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_PROJECT_TYPE_CONFIGURATION') 
DECLARE @EnableLeadSalesboardConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD_LEAD') 
DECLARE @EnableDealSalesboardConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'ENABLE_SALES_BOARD') 

IF((@EnableJobTypeConfig = 'FALSE' AND @Module = 'JOBS') 
OR (@EnableTicketTypeConfig = 'FALSE' AND @Module = 'TICKETREPORT') 
OR (@EnableProjectTypeConfig = 'FALSE' AND @Module = 'Projects')
OR (@EnableLeadSalesboardConfig = 'FALSE' AND @Module = 'LEAD')
OR (@EnableDealSalesboardConfig = 'FALSE' AND @Module = 'DEAL'))
BEGIN
	set @TypeID = null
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
 lbl.UserModuleID,
 ISNULL(lp.IsAuditTrail,0) as isAuditTrail,
 lp.HelpInfo,
 lp.BGColor,
 ISNULL(lp.IsDataChange,0) as IsDataChange,
 ISNULL(lp.IsFireSP,0) as IsFireSP,
 lm.SPName,
 lm.ParamName
from OnlineLabelSetup lbl  
left join OnlineLabelSetupPermission lp  
 on lbl.LabelID = lp.LabelID  
  AND lp.UserLevelID = @UserLevelID  
  AND ((@TypeID IS NULL AND lp.TypeID IS NULL) OR (@TypeID IS NOT NULL AND lp.TypeID = @TypeID))  
left join OnlineLabelSetupMapping lm  
 on lp.LabelPermissionId = lm.LabelPermissionId  
left join LabelControlPositionMapping lc   
 on lbl.LabelID = lc.LabelID  
  AND lc.UserLevelID = @UserLevelID  
  AND ((@TypeID IS NULL AND lc.TypeID IS NULL) OR (@TypeID IS NOT NULL AND lc.TypeID = @TypeID)) 
 left join #Pages pg on lbl.Page=pg.ModulePage
where lbl.Module = @Module   
 AND (@Pages IS NULL OR pg.ModulePage is not null)  
order by
ISNULL(lc.Position,lbl.Position)
GO