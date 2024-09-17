SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetProjectWorkCode]    
 @ProjectId Int    
AS    
BEGIN    
    
 DECLARE @DisplayGroup varchar(50) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_GROUP_IN_WORKCODE')    
    
 SELECT md.ModuleID, (CASE WHEN @DisplayGroup = 'TRUE' THEN (case when ISNULL(l.Value,'') is null then ISNULL(l.Value,'') + ' - ' + md.ModuleName ELSE md.ModuleName end) ELSE md.ModuleName END) as ModuleName, md.StartDate, md.EndDate, md.ActHours, md.EstHours, dbo.FN_Color_Time_Per_WorkCode(@ProjectId, md.ModuleID) as StatusColor    
 from Modules md    
 left join Lookup l on md.SkillGroup = l.LookupID    
 where md.ProjectID = @ProjectId;    
END
GO