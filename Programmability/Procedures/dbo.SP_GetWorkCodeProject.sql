SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWorkCodeProject]    
 @ProjectId Int,
 @Search nvarchar(100)=null
AS    
BEGIN    
    
 DECLARE @DisplayGroup varchar(50) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_GROUP_IN_WORKCODE')    
    
 SELECT md.ModuleID, (CASE WHEN @DisplayGroup = 'TRUE' THEN ISNULL(l.Value,'') + ' - ' + md.ModuleName ELSE md.ModuleName END) as ModuleName, md.StartDate, md.EndDate, ISNULL(T.HoursDone, 0) as ActHours, md.EstHours, dbo.FN_Color_Time_Per_WorkCode(@ProjectId, md.ModuleID) as StatusColor, lRptCat.Value as ReportCategory,md.DueDate, lstatus.Value as StatusValue,l.Value as SkillGroupValue ,  
 (case when prole.ItemCode='' or prole.ItemCode is null then prole.ItemDescription else   (prole.ItemCode + ' - ' + prole.ItemDescription) end) as PayrollCodePayrollCode,Bs.Value as BillingStatus,
 TMcomRequired,TMrefRequired,DisableBillingStatus
 from Modules md    
 left join Lookup l on md.SkillGroup = l.LookupID    
 Left Join Lookup lRptCat  on  md.TimesheetReportCatID= lRptCat.LookupID   
 Left Join Lookup lstatus  on  md.Status= lstatus.LookupID   
 Left Join Lookup Bs  on  md.BillingStatusID= Bs.LookupID   
 left join AccPayrollItem prole on prole.PayrollItemID = md.PayrollItemID
 Left Join (Select ModuleID, SUM(Hoursdone) as HoursDone From Timesheet Where ProjectID = @ProjectId Group By ModuleID) T
 ON MD.ModuleID = T.ModuleID
 where md.ProjectID = @ProjectId
 and (ISNULL(@Search,'')='' or (ISNULL(l.Value,'') + ' - ' + md.ModuleName like '%'+@Search+'%'
  or lstatus.Value like '%'+@Search+'%'))
END
GO