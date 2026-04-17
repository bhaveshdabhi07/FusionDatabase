SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_TICKET_BY_ID](@TicketID int,@UserID int)    
as     
 --Created by :       
--Created date :      
--Last modified by : Hemendra Vanpariya 
--Last modified :   2026/03/27  
--Comments : added AdditionalLookup columns
DECLARE @UserModuleID int    
SET @UserModuleID = (select TOP 1 UserModuleId from UserModule where ModuleName = 'TicketReport')    
DECLARE @ToDoCount int    
set @ToDoCount = (select COUNT(*) from ToDoList where UserModuleID = @UserModuleID AND UserID = @UserID AND RecordID = @TicketID AND ISNULL(IsComplete,0) != 1 AND ISNULL(IsRemoved,0) != 1)    
    
DECLARE @DisplayAccountNumber varchar(10) = (select SettingValue from SystemSetting where SettingName = 'DISPLAY_ACCOUNT_NUMBER_WITH_COMPANY')    
    
select top 1    
TicketID as ticketID,    
EntityID,    
Company + (CASE WHEN @DisplayAccountNumber = 'TRUE' THEN   
                    CASE WHEN CompanyAccountNo IS NULL THEN '' ELSE ' - ' + CompanyAccountNo END   
               ELSE ''   
          END) as EntityName,  
EntityContactID,    
Contact as ContactName,    
ContactCell,    
ContactTel,    
TicketTypeID as TicketType,   
TicketType as TicketTypeString,
IsNull(tStatus,0) as CurrentStatus,    
SubStatusID,
SubStatus,
SubSubStatusID,    
SubSubStatus,
IsNull(SeverityID,0) as Severity,    
Assignto,    
Subject as Reference,    
Description as tMessage,    
EntityTypeID as TypeID,    
EntitySubtypeID as SubTypeID,    
DivID,    
Division,
IsNull(MachineID,0) as ticketMachineID,  
Machine,
IsNull(DateC,GETDATE()) as timeCaptured,    
IsNull(DateR,GETDATE()) as timeReminder,    
ProblemType,  
ProblemTypeID,
ProblemSubType,   
ProblemSubTypeName,
TicketSourceID,    
TicketSourceName,    
[LinkedTicketId] = JSON_VALUE(    
        REPLACE(    
         (Select _ = (convert(varchar(50),ltm.LinkedTicketID)) From LinkedTicketMapping ltm Where ltm.TicketID = @TicketID FOR JSON PATH)    
         ,'"},{"_":"',','),'$[0]._'),    
[TicketConfigStr] = JSON_VALUE(    
        REPLACE(    
         (Select _ = (convert(varchar(50),ltm.Value)) From SubLinkLookup ltm Where ltm.Class = 'TicketConfig' AND ltm.LinkedTo = @TicketID FOR JSON PATH)    
         ,'"},{"_":"',','),'$[0]._'),    
UserID,    
assignUser,  
(select top 1 [Path] from  EntityDocument where Name LIKE '%.eml%' and TicketID=@TicketID order by DateLinked) as EmailAttachmentPath,    
(select top 1 [Name] from  EntityDocument where Name LIKE '%.eml%' and TicketID=@TicketID order by DateLinked) as EmailAttachmentName,    
(CASE WHEN IsNull(isComplete,'False') = 'False' then 'False'    
ELSE 'True' END)  as isComplete,    
IsResolutionEnable,    
PriorityID,    
ProjectID, 
ProjectName,
ModuleID,
ModuleName,
BillingStatusID,
(CASE WHEN @ToDoCount > 0 THEN CAST(1 as bit) ELSE CAST(0 as bit) END) as IsToDoAdded,    
LoggedBy,    
DateC,    
DepartmentID,    
ISNULL(IsArchived,0) as IsArchived,    
ReportedProblemType,    
ReportedProblemSubType,    
AdditionalText1,    
AdditionalText2,  
FleetInsuranceClaimID,  
FleetInsuranceClaimName,
TicketSubTypeID,  
TicketSubType,  
TicketSubSubTypeID,  
TicketSubSubType ,
Priority as PriorityName,
ReportedProblemTypeName,
ReportedProblemSubTypeName,
Client,
SubClient,
Severity as SeverityName,
LDepartment.Value as DepartmentName,
TicketSubType as TicketSubTypeName,
SalesRegionID,
SalesRegionName,
TicketConfigStr,
TicketManagerID,
TicketManager,
TicketManagerPicture,
AdditionalDate1,
AdditionalDate2,
AdditionalDate3,
LinkedStaffID,
LinkedStaff,
LinkedStaffPicture,
TicketBillingStatusID,
AdditionalLookup1 as AdditionalLookup1ID,
AdditionalLookup1Name,
AdditionalLookup2 as AdditionalLookup2ID,
AdditionalLookup2Name,
AdditionalLookup3 as AdditionalLookup3ID,
AdditionalLookup3Name
from V_TICKET_LIST 
Left join Lookup LDepartment on LDepartment.LookupID = V_TICKET_LIST.DepartmentID  where TicketID=@TicketID    
    
DECLARE @History Table(
ID int IDENTITY(1,1),
DateCreated datetime,    
AddedBy varchar(500),    
Hours decimal(18,2),    
Comments varchar(max),    
Project varchar(500),    
WorkCode varchar(500),    
DBSign image)    
INSERT INTO @History    
SELECT     
T.TimesheetDate,    
U.FirstName + ' ' + U.Surname,    
T.HoursDone,    
T.ProjectStatus,    
P.ProjectName,    
M.ModuleName,    
ts.Signature  
FROM Timesheet T    
LEFT JOIN DevAppointment DA    
ON T.DevApptID = DA.DevApptID    
LEFT JOIN TicketSignOff ts    
ON T.TimesheetID = ts.TimesheetID    
LEFT JOIN Users U    
ON T.DeveloperID = U.UserID    
LEFT JOIN Projects P    
ON T.ProjectID = P.ProjectID    
LEFT JOIN Modules M    
ON T.ModuleID = M.ModuleID    
WHERE DA.GeneralDescription = CONVERT(varchar(MAX), @TicketID)    
    
select * from @History as History
GO