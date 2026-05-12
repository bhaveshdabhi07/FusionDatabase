SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWorkCodeProject]    
 @ProjectId Int,
 @Search nvarchar(100)=null
AS    
BEGIN        
DECLARE @DisplayGroup VARCHAR(50) = 
(
    SELECT SettingValue 
    FROM SystemSetting 
    WHERE SettingName = 'DISPLAY_GROUP_IN_WORKCODE'
)

;WITH TS AS
(
    SELECT 
        t.ModuleID,
        SUM(t.HoursDone) AS CapturedHours,
        SUM(CASE WHEN t.NeedInvoice = 0 THEN t.HoursDone ELSE 0 END) AS BillableHours,
        SUM(CASE WHEN t.NeedInvoice <> 0 OR t.NeedInvoice IS NULL THEN t.HoursDone ELSE 0 END) AS NonBillableHours
    FROM Timesheet t
    INNER JOIN Modules m ON t.ModuleID = m.ModuleID
    WHERE m.ProjectID = @ProjectId
    GROUP BY t.ModuleID
)
SELECT 
    md.ModuleID, 
    CASE 
        WHEN @DisplayGroup = 'TRUE' 
        THEN ISNULL(l.Value,'') + ' - ' + md.ModuleName 
        ELSE md.ModuleName 
    END AS ModuleName, 
    md.StartDate, 
    md.EndDate, 
    md.ActHours, 
    md.EstHours, 
    dbo.FN_Color_Time_Per_WorkCode(@ProjectId, md.ModuleID) AS StatusColor, 
    lRptCat.Value AS ReportCategory,
    md.DueDate, 
    lstatus.Value AS StatusValue,
    l.Value AS SkillGroupValue,  
    CASE 
        WHEN prole.ItemCode IS NULL OR prole.ItemCode = '' 
        THEN prole.ItemDescription 
        ELSE prole.ItemCode + ' - ' + prole.ItemDescription 
    END AS PayrollCodePayrollCode,
    Bs.Value AS BillingStatus,
    md.TMcomRequired,
    md.TMrefRequired,
    md.DisableBillingStatus,
    md.BillingStatusID,
    ISNULL(TS.CapturedHours, 0) AS CapturedHours,
    ISNULL(TS.BillableHours, 0) AS BillableHours,
    ISNULL(TS.NonBillableHours, 0) AS NonBillableHours
FROM Modules md    
LEFT JOIN Lookup l 
    ON md.SkillGroup = l.LookupID    
LEFT JOIN Lookup lRptCat  
    ON md.TimesheetReportCatID = lRptCat.LookupID   
LEFT JOIN Lookup lstatus  
    ON md.Status = lstatus.LookupID   
LEFT JOIN Lookup Bs  
    ON md.BillingStatusID = Bs.LookupID   
LEFT JOIN AccPayrollItem prole 
    ON prole.PayrollItemID = md.PayrollItemID  
LEFT JOIN TS 
    ON TS.ModuleID = md.ModuleID
WHERE md.ProjectID = @ProjectId
AND (
    ISNULL(@Search,'') = '' 
    OR (
        (
            (@DisplayGroup = 'TRUE' AND ISNULL(l.Value,'') + ' - ' + md.ModuleName LIKE '%' + @Search + '%')
            OR (ISNULL(@DisplayGroup,'') <> 'TRUE' AND md.ModuleName LIKE '%' + @Search + '%')
        )
        OR lstatus.Value LIKE '%' + @Search + '%'
    )
)
END
GO