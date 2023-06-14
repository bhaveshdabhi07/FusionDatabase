SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Widget_Project_Cost]    
(    
@StartDate datetime,    
@EndDate datetime,    
@ModuleIDs nvarchar(max),
@UserID nvarchar(max) = null
)    
    
AS    
    
--------------------------------------------------    
--Created By : Freddy Schlechter    
--Created Date : 2022-08-24    
    
-------------------------------------------------    
    
/*--Test Params    
DECLARE @StartDate datetime = '2021-03-01'    
DECLARE @EndDate datetime = '2022-08-25'    
DECLARE @ProjectIDs nvarchar(max) = NULL    
*/    
    
Select    
Convert(decimal(18,2),SUM(ISNULL(T.HoursDone * ISNULL(SCTC.EstHourlyCost,S.CosttoCompany),0))) as Hours,    
M.ModuleName as ModuleName    
From Timesheet T  
Left Join Users U    
ON T.DeveloperID = U.USerID    
Left Join Staff S    
ON U.StaffID = S.StaffID  
LEFT JOIN (SELECT StaffID, ValidFrom , ValidTo, EstHourlyCost FROM StaffCost ) SCTC
ON S.StaffID = SCTC.StaffID AND T.TimesheetDate BETWEEN SCTC.ValidFrom AND SCTC.ValidTo 
Left Join Modules M    
ON T.ModuleID = M.ModuleID    
Where
CAST(T.TimesheetDate AS DATE) >=  CAST(@StartDate AS DATE)  AND
CAST(T.TimesheetDate AS DATE) <= CAST(@EndDate AS DATE)    
AND (@UserID IS NULL OR CharIndex(',' + convert(varchar,U.UserID) +',' ,  ',' + @UserID + ',') > 0)
AND (@ModuleIDs is null OR CharIndex(',' + convert(varchar,T.ModuleID) +',' ,  ',' + @ModuleIDs + ',') > 0)    
AND T.ModuleID IS NOT NULL    
group By M.ModuleName
GO