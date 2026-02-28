SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Timeline]
(  
@LeadId int,  
@IsDeal bit,  
@Filter int,  
@EntityId int,  
@ProjectID int,  
@IsJob bit,  
@TicketID int,
@ActionID Int,   
@Type varchar(500),  
@FromDate datetime = null,  
@ToDate datetime = null,  
@StaffID Int = null,  
@Module varchar(500) = null,  
@StaffDetailID Int = null,  
@OpportunityID int=null,  
@StaffDisciplinaryID Int = null,  
@MachineID Int = null,  
@OnboardingID Int = null,  
@TaskBillingID Int = null,  
@fleetID Int = null,  
@QuoteID Int = null,
@StaffCalendarID Int = null,
@Search nvarchar(max) = null,
@IsPopupNote bit = 0,
@LeaveID Int = null,
@ClaimID Int = null,
@IsotopeItemID Int = null,
@InvoiceID Int = null,
@Start int = 0,
@Length int = -1,
@StockTransferID int = null,
@AppointmentID int = null,
@RiskRegisterID int = null,
@MaintenanceID int = null
)  
AS  
/***************************************************************************  
Created by        :      
Created date      :      
Last modified by  :     Bhavesh Dabhi
Last modified     :     2026/02/05  
Comments		  :     Added Maintenance Logs
***************************************************************************/  
--DECLARE @IsDeal bit=NULL  
--DECLARE @LeadId int=NULL  
--DECLARE @Filter int=0  
--DECLARE @EntityId int=NULL  
--DECLARE @ProjectID int=NULL  
--DECLARE @IsJob bit=NULL  
--DECLARE @TicketID int=32467  
--DECLARE @ActionID int=NULL  
--DECLARE @Type varchar(500)=NULL  
--DECLARE @FromDate datetime=NULL  
--DECLARE @ToDate datetime=NULL  
--DECLARE @StaffID int=NULL  
--DECLARE @Module varchar(500)=N'Ticket'  

SET arithabort on

if @Length = -1 Set @Length = 2147483647  

print @Start

print @Length

DECLARE @EntityType NVARCHAR(50);
  
DECLARE @AudioDocType int = (select TOP 1 LookupID from Lookup where Class = 'documenttype' AND Value = 'Call Recording')  
  
DECLARE @LinkedTicketID int  = (select TOP 1 ticketIDLink from Tickets where ticketID = @TicketID AND @TicketID IS NOT NULL)  
  
IF @EntityID IS NULL AND @TicketID IS NOT NULL  
BEGIN  
SET @EntityID = (Select EntityID From Tickets Where TicketID = @TicketID)  
END 
  
IF @EntityId IS NULL AND @ProjectID IS NOT NULL  
BEGIN  
SET @EntityID = (Select EntityID From Projects Where ProjectID = @ProjectID)  
END  
  
IF @EntityId IS NULL AND @ActionID IS NOT NULL  
BEGIN  
SET @EntityID = (Select EntityID From Activity Where ActivityID = @ActionID)  
END  
  
IF @EntityId IS NULL AND @TaskBillingID IS NOT NULL  
BEGIN  
SET @EntityID = (Select EntityID From TASK_BILLING_MASTER Where TaskBillingID = @TaskBillingID)  
END  
  
IF @EntityId IS NULL AND @LeadId IS NOT NULL  
BEGIN  
SET @EntityID = (Select EntityID From LeadDetails Where LeadID = @LeadId)  
END

DECLARE @InvoiceIDs  TABLE
(
InvoiceID bigint
)

IF(@StaffCalendarID IS NOT NULL)
BEGIN
insert into @InvoiceIDs
select DebtorMasterID from StaffCalendarLinkDocs where StaffCalendarID = @StaffCalendarID
END
  
  
Select    
*  
from  
(  
SELECT DISTINCT  
  A_1.[key],  
  A_1.DivID,  
  LD.Value AS Division,    
  A_1.DateCreated as DateCreated ,  
  A_1.Type,  
  A_1.SubType,  
  A_1.SubSubType,
  A_1.Description,  
  A_1.Subject,  
  CASE WHEN A_1.AssignedTo < 0 THEN CONVERT(varchar, abs(A_1.AssignedTo)) + ' Assignees' ELSE U_1.Assignee END AS Assignee,  
  A_1.Date AS [NextDate],  
  CONVERT(varchar, A_1.Date, 103) AS Next_Date,  
  A_1.Status,  
  isnull(A_1.[Created By],'') as Created_By,  
  A_1.EntityID,  
  A_1.EntityContactID,  
  CONVERT(varchar, A_1.EntityContactIDStr) AS EntityContactIDStr,  
  A_1.Perc,  
  A_1.ID,  
  A_1.StartDate,  
  A_1.EndDate,  
  A_1.AssignedTo,  
  LeadName,  
  DealName,  
  CONVERT(int, A_1.CreatedBy) as CreatedBy,  
  U_1.JobDepartment,  
  U_1.StaffPicture as StaffImage,  
  U_1.Firstname,  
  U_1.Surname,  
  '' as ContIDStr,  
  A_1.Location,  
  A_1.Comments,  
  A_1.Company as ClientName,  
  A_1.EntityContactIDStr as ContactName,
  A_1.ModifiedBy,
  A_1.ModuleDetails,
  A_1.ResolutionMethod
FROM              
  (  
  SELECT          
   CONVERT(varchar, A.ActivityID) + '##Action' AS [key],  
   A.AddedByID AS CreatedBy,  
   A.EntityID,  
   E.Company,  
   A.EntityContactID,  
   EC.FirstName + ' ' + EC.Surname AS EntityContactIDStr,  
   'Action' AS Type,  
   L.Value AS SubType,
   '' AS SubSubType,
   A.UserID AS AssignedTo,  
   A.Comments AS Description,  
   '' AS Subject,  
   A.DateAdded AS DateCreated,  
   A.DateAction AS Date,  
   LO.Value AS Status,  
   A.DivID,  
   U.FirstName + ' ' + U.Surname AS [Created By],  
   A.AssessmentID,  
   (CASE WHEN (select [Value] from Lookup where Class = 'ActOutcome' and LookupID = A.ActivityOutcomeID) like '%complete%' THEN '100' ELSE '0' END) AS Perc,  
   A.ActivityID AS ID,  
   A.DateAction AS StartDate,  
   A.DateNextAction AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   Case
   WHEN A.ProjectID is not null
THEN 'Job:'+CONVERT(varchar(10),A.ProjectID)
WHEN A.TicketID is not null
THEN 'Ticket:'+CONVERT(varchar(10),A.TicketID)
WHEN A.OpportunityID is not null
THEN 'Opportunity:'+CONVERT(varchar(10),A.OpportunityID)
WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN A.LeadID is not null
THEN 'Lead:'+CONVERT(varchar(10),A.LeadID)
WHEN A.DealID is not null
THEN 'Deal:'+CONVERT(varchar(10),A.DealID)
ELSE ''
END as ModuleDetails,
'' as ResolutionMethod
  FROM Activity A  
  LEFT JOIN Entity E  
   ON A.EntityID = E.EntityID  
  LEFT JOIN EntityContact EC  
   ON A.EntityContactID = EC.EntityContactID  
  LEFT JOIN Lookup L  
   ON A.ActivityTypeID = L.LookupID  
  LEFT JOIN Lookup LO  
   ON A.ActivityOutcomeID = LO.LookupID  
  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) U  
   ON U.UserID = A.AddedByID  
  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Action') tl  
   on A.ActivityID = tl.NewDocID
  WHERE (@EntityId IS NULL OR A.EntityID = @EntityId)  
   AND (@IsDeal Is NUll OR  
   ((@IsDeal = 0 AND A.LeadID = @LeadId) OR  
   (@IsDeal = 1 AND A.DealID = @LeadId)))  
   AND (@IsJob Is NUll OR  
   (@IsJob = 1 AND A.JobID = @ProjectID) OR (@IsJob = 0 AND A.ProjectID = @ProjectID))  
   AND (@TicketID Is NUll OR (A.TicketID = @TicketID OR ISNULL(A.TicketID,1) = ISNULL(@LinkedTicketID,0)))  
   AND (@ActionID is NUll)  
    AND(@OpportunityID Is NUll OR  
   (A.OpportunityID = @OpportunityID))  
   AND (@TaskBillingID is NUll OR @TaskBillingID=-1)  
   AND(@StaffDetailID Is NUll OR @StaffDetailID=-1)  
   AND(@OnboardingID IS NULL OR @OnboardingID = -1)  
   AND(@StaffDisciplinaryID Is NUll OR (tl.OriginDocID = @StaffDisciplinaryID AND tl.OriginDoc = 'StaffDisciplinary'))  
   AND (@StaffID is NUll OR @StaffID=-1)  
   AND(@MachineID Is NUll OR (tl.OriginDocID = @MachineID AND tl.OriginDoc = 'Machine'))  
   AND(@fleetID is NUll OR @fleetID=-1)  
   AND(@QuoteID is NUll OR @QuoteID = -1)  
   AND(@StaffCalendarID is NUll OR A.StaffCalendarID=@StaffCalendarID)  
   AND(@LeaveID is NUll OR @LeaveID = -1)
   AND(@ClaimID is NUll OR @ClaimID = -1)
   AND(@IsotopeItemID is NUll OR @IsotopeItemID = -1)
   AND(@InvoiceID is NUll OR @InvoiceID = -1)
   AND(@RiskRegisterID is NUll OR @RiskRegisterID = -1)
   AND(@MaintenanceID is NUll OR @MaintenanceID = -1)

  UNION ALL  
                            
  SELECT    
    CONVERT(varchar, CL.CallLogID) + '##' + CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'AdvancedCall' END AS [key],  
    CL.CallCreatorID,  
    EC.EntityID,  
    E.Company,  
    CL.EntityContactID,  
    IIF(EC.EntityID is not null,EC.FirstName + ' ' + EC.Surname,ST.FirstName + ' ' + ST.Surname) AS EntityContactIDStr,  
    CASE isnull(AdvCall, 0) WHEN 0 THEN 'Call' ELSE 'Advanced Call' END AS Expr1,  
    L.Value,  
l1.Value AS SubSubType,
    CL.UserID,  
    CL.CallDescription,  
    CL.CallSubject AS Subject,  
    CL.CallDate as DateCreated,  
    CL.ApptDate as Date,  
    (CASE WHEN CL.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END) AS Expr3,  
    CL.DivID,  
    U_6.FirstName + ' ' + U_6.Surname AS [Created BY],  
    CL.AssessmentID,  
    (CASE WHEN CL.isComplete = 1 THEN '100' ELSE '0' END) AS Perc,  
    CL.CallLogID AS ID,  
    CL.ReminderDate AS StartDate,  
    CL.ReminderDate AS EndDate,  
    '' as LeadName,  
    '' as DealName,  
    '' as Location,  
    (select top 1 Path from EntityDocument where CallLogID = CL.CallLogID AND DocTypeID = @AudioDocType) as Comments,
   '' as ModifiedBy,
   Case
   WHEN CL.ProjectID is not null
THEN 'Job:'+CONVERT(varchar(10),CL.ProjectID)
WHEN tl.OriginDoc = 'Ticket' and tl.OriginDocID is not null
THEN 'Ticket:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN CL.OpportunityId is not null
THEN 'Opportunity:'+CONVERT(varchar(10),CL.OpportunityId)
WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'Staff' and tl.OriginDocID is not null
THEN 'Staff:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN CL.LeadID is not null
THEN 'Lead:'+CONVERT(varchar(10),CL.LeadID)
WHEN CL.DealID is not null
THEN 'Deal:'+CONVERT(varchar(10),CL.DealID)
ELSE ''
END as ModuleDetails,
'' as ResolutionMethod
  FROM CallLog CL  
  LEFT JOIN (SELECT EntityContactID, EntityID,FirstName,Surname FROM EntityContact) EC  
   ON CL.EntityContactID = EC.EntityContactID  
  LEFT JOIN Entity E  
   ON EC.EntityID = E.EntityID  
  LEFT JOIN Lookup L  
   ON CL.CallTypeID = L.LookupID
   LEFT JOIN LinkLookup L1  
   ON CL.CallTypeID = L1.LinkLookupID
  LEFT JOIN Lookup LO  
   ON CL.BusResID = LO.LookupID  
  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) U_6  
   ON U_6.UserID = CL.CallCreatorID  
  LEFt JOIn (select * from TimelineLink where NewDoc = 'Calllog') tl  
   on CL.CallLogID = tl.NewDocID  
  LEFT JOIN Staff ST  
   ON CL.StaffID = ST.StaffID  
  WHERE (@EntityId IS NULL OR EC.EntityID = @EntityId) AND  
    (@IsDeal Is NUll OR  
    ((@IsDeal = 0 AND CL.LeadID = @LeadId) OR (@IsDeal = 1 AND CL.DealID = @LeadId)))  
    AND (@IsJob Is NUll OR  
  (@IsJob = 1 AND CL.ProjectID = @ProjectID) OR (@IsJob = 0 AND CL.ProjectID = @ProjectID))  
  AND (@TicketID Is NUll OR ((tl.OriginDocID = @TicketID OR ISNULL(tl.OriginDocID,1) = ISNULL(@LinkedTicketID,0)) AND tl.OriginDoc = 'Ticket'))  
  AND (@ActionID is NUll OR CL.ActionID = @ActionID)  
  AND (@OpportunityID Is NUll OR  
  (CL.OpportunityId = @OpportunityID))  
  AND (@TaskBillingID is NUll OR @TaskBillingID=-1)  
  AND(@StaffDetailID Is NUll OR @StaffDetailID=-1)  
  AND (@OnboardingID IS NULL OR @OnboardingID = -1)  
  AND(@StaffDisciplinaryID Is NUll OR (tl.OriginDocID = @StaffDisciplinaryID AND tl.OriginDoc = 'StaffDisciplinary'))  
  AND (@StaffID is NUll OR (tl.OriginDocID = @StaffID AND tl.OriginDoc = 'Staff'))
  AND(@MachineID Is NUll OR (tl.OriginDocID = @MachineID AND tl.OriginDoc = 'Machine'))  
   AND(@QuoteID Is NUll OR @QuoteID=-1)
   AND(@StaffCalendarID Is NUll OR CL.StaffCalendarID=@StaffCalendarID)
   AND(@LeaveID is NUll OR @LeaveID = -1)
   AND(@ClaimID is NUll OR @ClaimID = -1)
   AND(@IsotopeItemID is NUll OR @IsotopeItemID = -1)
AND(@fleetID is NUll OR @fleetID = -1)
  AND(@InvoiceID is NUll OR @InvoiceID = -1)
  AND(@RiskRegisterID is NUll OR @RiskRegisterID = -1)
  AND(@MaintenanceID is NUll OR @MaintenanceID = -1)
                            
  UNION ALL  
                            
  SELECT          
   CONVERT(varchar, A.AppointmentID) + '##Appointment' AS [key],  
   A.CreateUserID,  
   ISNULL(A.EntityID, 0) AS Expr4,  
   E.Company,  
   null AS EntityContactID,  
   STUFF((  
          SELECT DISTINCT ', ' + enc.FirstName + ' ' + enc.Surname  
          FROM dbo.AppointmentContacts md  
          left join dbo.EntityContact enc on enc.EntityContactID = md.EntityContactID  
          WHERE md.apptID = A.AppointmentID  
          FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '') AS EntityContactIDStr,  
   'Appointment' AS Expr1,  
   CONVERT(nvarchar, L.Value) AS Expr5,
   '' AS SubSubType,
   CONVERT(nvarchar, A.ForUserID) AS Asignee,  
   A.Notes,  
   A.Subject,  
   A.CreatedDate as DateCreated,  
   A.Date,  
     (CASE WHEN A.Cancelled = 1 THEN 'CANCELLED' WHEN A.NotHeld = 1 THEN 'NOTHELD' WHEN [EndDate] < getdate() THEN 'COMPLETED' ELSE 'OPEN' END) AS Expr3,  
     CONVERT(nvarchar, U_5.DefaultdivisionID) AS Expr6,  
     UN.FirstName + ' ' + UN.Surname AS [Created By],  
     (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END)  AS Expr7,  
     (CASE WHEN (A.NotHeld is null OR A.NotHeld = 0) AND ([EndDate] < getdate() OR A.Cancelled = 1) THEN '100' ELSE '0' END) AS Perc,  
     A.AppointmentID AS ID,  
     A.Date AS StartDate,  
     A.EndDate,  
     '' as LeadName,  
     '' as DealName,  
     '' as Location,  
     '' as Comments  ,
   '' as ModifiedBy,
   Case
WHEN A.OpportunityId is not null
THEN 'Opportunity:'+CONVERT(varchar(10),a.OpportunityId)
WHEN tl.OriginDoc = 'Ticket' and tl.OriginDocID is not null
THEN 'Ticket:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN A.ActivityID is not null
THEN 'Action:'+CONVERT(varchar(10),A.ActivityID)
WHEN tl.OriginDoc = 'StaffDisciplinary' and tl.OriginDocID is not null
THEN 'StaffDisciplinary:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN A.StaffCalendarID is not null
THEN 'Staff Booking:'+CONVERT(varchar(10),A.StaffCalendarID)
WHEN  A.LeadID is not null
THEN 'Lead:'+CONVERT(varchar(10),A.LeadID)
WHEN A.DealID is not null
THEN 'Deal:'+CONVERT(varchar(10),A.DealID)
ELSE ''
END as ModuleDetails,
'' as ResolutionMethod
  FROM Appointment A  
  LEFT JOIN Entity E  
   ON A.EntityID = E.EntityID  
  LEFT JOIN dbo.Lookup AS L ON A.ClientRelID = L.LookupID  
  LEFT JOIN (SELECT UserID, DefaultdivisionID FROM Users) U_5  
   ON A.ForUserID = U_5.UserID  
    -- LEFT OUTER JOIN (SELECT EntityContactID, apptID FROM dbo.AppointmentContacts) AS apc ON apc.apptID = A.AppointmentID  
  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) UN  
   ON UN.UserID = A.CreateUserID  
  LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Appointment') tl  
   on A.AppointmentID = tl.NewDocID  
  WHERE (@EntityId IS NULL OR ISNULL(A.EntityID, 0) = @EntityId) AND  
    (@IsDeal Is NUll OR ((@IsDeal = 0 AND A.LeadID = @LeadId) OR  
    (@IsDeal = 1 AND A.DealID = @LeadId)))  
           AND (@IsJob Is NUll OR  
  (@IsJob = 1 AND A.ProjectID = @ProjectID) OR (@IsJob = 0 AND A.ProjectID = @ProjectID))  
  AND (@TicketID Is NUll OR ((tl.OriginDocID = @TicketID OR ISNULL(tl.OriginDocID,1) = ISNULL(@LinkedTicketID,0)) AND tl.OriginDoc = 'Ticket'))  
  AND (@ActionID is NUll OR A.ActivityID = @ActionID)  
  AND (@OpportunityID Is NUll OR  
  (A.OpportunityId = @OpportunityID))  
  AND (@TaskBillingID is NUll OR @TaskBillingID=-1)  
  AND(@StaffDetailID Is NUll OR @StaffDetailID=-1)  
  AND (@OnboardingID IS NULL OR @OnboardingID = -1)  
  AND(@StaffDisciplinaryID Is NUll OR (tl.OriginDocID = @StaffDisciplinaryID AND tl.OriginDoc = 'StaffDisciplinary'))  
  AND (@StaffID is NUll OR @StaffID=-1)  
  AND(@MachineID Is NUll OR (tl.OriginDocID = @MachineID AND tl.OriginDoc = 'Machine'))  
  AND(@QuoteID Is NUll OR @QuoteID=-1)
  AND(@StaffCalendarID Is NUll OR A.StaffCalendarID= @StaffCalendarID)
  AND(@LeaveID is NUll OR @LeaveID = -1)
  AND(@ClaimID is NUll OR @ClaimID = -1)
   AND(@IsotopeItemID is NUll OR @IsotopeItemID = -1)
AND(@fleetID is NUll OR @fleetID = -1)
  AND(@InvoiceID is NUll OR @InvoiceID = -1)
  AND(@RiskRegisterID is NUll OR @RiskRegisterID = -1)
  AND(@MaintenanceID is NUll OR @MaintenanceID = -1)

  UNION ALL  
                            
  SELECT          
   CONVERT(varchar, A.AppointmentID) + '##' + A.[key] AS [key],  
   A.CreateUserID,  
   ISNULL(A.EntityID, 0) AS Expr4,  
   E.Company,  
   null AS EntityContactID,  
   '' AS EntityContactIDStr,  
   A.[key] AS Expr1,  
   CONVERT(nvarchar, L.Value) AS Expr5,
   '' AS SubSubType,
   CONVERT(nvarchar, A.ForUserID) AS Asignee,  
   A.Notes,  
   A.Subject,  
   A.CreatedDate as DateCreated,  
   A.Date,  
   '' AS Expr3,  
    '' AS Expr6,  
     UN.FirstName + ' ' + UN.Surname AS [Created By],  
     '' AS Expr7,  
     '' AS Perc,  
     A.AppointmentID AS ID,  
     A.Date AS StartDate,  
     A.EndDate,  
     '' as LeadName,  
     '' as DealName,  
     A.Location as Location,  
     '' as Comments  ,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  FROM 
  (
  select 'AppointmentCreated' as [key],AppointmentID,EntityID,CreatedDate,CreateUserID,ForUserID,Notes,Subject,Date,EndDate,ClientRelID,'' as Location from Appointment where AppointmentID = @AppointmentID
  UNION ALL
  select 'AppointmentCompleted' as [key],AppointmentID,EntityID,DateCompleted as CreatedDate,userid as CreateUserID,ForUserID,Notes,Subject,Date,EndDate,ClientRelID,'' as Location from Appointment where DateCompleted IS NOT NULL AND AppointmentID = @AppointmentID
  UNION ALL
  select 'AppointmentCheckIn' as [key],AppointmentID,EntityID,CheckInDate as CreatedDate,ForUserID as CreateUserID,ForUserID,Notes,Subject,Date,EndDate,ClientRelID,CheckInLocation as Location from Appointment where CheckInDate IS NOT NULL AND AppointmentID = @AppointmentID
  UNION ALL
  select 'AppointmentCheckOut' as [key],AppointmentID,EntityID,CheckOutDate as CreatedDate,ForUserID as CreateUserID,ForUserID,Notes,Subject,Date,EndDate,ClientRelID,CheckOutLocation as Location from Appointment where CheckOutDate IS NOT NULL AND AppointmentID = @AppointmentID
  ) A  
  LEFT JOIN Entity E  
   ON A.EntityID = E.EntityID  
  LEFT JOIN dbo.Lookup AS L ON A.ClientRelID = L.LookupID  
  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) UN  
   ON UN.UserID = A.CreateUserID  
  WHERE 
  A.AppointmentID = @AppointmentID

  UNION ALL  
                            
  SELECT          
   CONVERT(varchar, N.NoteID) + '##Note' AS [key],  
   N.createbyid,  
   N.EntityID,  
   E.Company,  
   ISNULL(N.EntityContactID, 0) AS EntitiyContactID,  
   iif(EC.EntityID is not null,EC.FirstName + ' ' + EC.Surname,ST.FirstName + ' ' + ST.Surname) AS EntityContactIDStr,  
   'Note' AS Expr1,  
   L_1_1.Lookup,
   L_1_2.LinkLookup AS SubSubType,
   U_3_1.UserID,  
   N.Description,  
   N.Subject AS Expr2,  
   N.Date as DateCreated,  
   N.Date AS Expr4,  
   (CASE WHEN N.isComplete = 1 THEN 'COMPLETED' ELSE 'OPEN' END) AS Expr5,  
   N.DivID,  
   U_3_1.FirstName + ' ' + U_3_1.Surname AS [Created By],  
   ISNULL(N.AssessmentID, 0) AS 'AssessmentID',  
   (CASE WHEN N.isComplete = 1 THEN '100' ELSE '0' END) AS Perc,  
   N.NoteID AS ID,  
   N.Date AS StartDate,  
   N.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   U_M_B.FirstName + ' ' + U_M_B.Surname as ModifiedBy,
   Case
WHEN N.TicketID is not null
THEN 'Ticket:'+CONVERT(varchar(10),N.TicketID)
WHEN N.ActivityID is not null
THEN 'Action:'+CONVERT(varchar(10),N.ActivityID)
WHEN N.ProjectID is not null
THEN 'Job:'+CONVERT(varchar(10),N.ProjectID)
WHEN N.StaffDisciplinaryID is not null
THEN 'StaffDisciplinary:'+CONVERT(varchar(10),N.StaffDisciplinaryID)
WHEN tl.OriginDoc = 'Staff' and tl.OriginDocID is not null
THEN 'Staff:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN tl.OriginDoc = 'Machine' and tl.OriginDocID is not null
THEN 'Machine:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN N.QuoteID is not null
THEN 'Quote:'+CONVERT(varchar(10),N.QuoteID)
WHEN N.InvoiceID is not null
THEN 'Debtor:'+CONVERT(varchar(10),N.InvoiceID)
WHEN tl.OriginDoc = 'StaffBooking' and tl.OriginDocID is not null
THEN 'StaffBooking:'+CONVERT(varchar(10),tl.OriginDocID)
WHEN N.LeadID is not null
THEN 'Lead:'+CONVERT(varchar(10),N.LeadID)
WHEN N.DealID is not null
THEN 'Deal:'+CONVERT(varchar(10),N.DealID)
ELSE ''
END as ModuleDetails,
'' as ResolutionMethod
  FROM Notes N  
  LEFT JOIN Entity E  
   ON N.EntityID = E.EntityID  
  LEFT JOIN EntityContact EC  
   ON N.EntityContactID = EC.EntityContactID  
  LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) U_3_1  
   ON U_3_1.UserID = N.createbyid  
   LEFT JOIN (SELECT UserID, FirstName, Surname FROM Users) U_M_B  
   ON U_M_B.UserID = N.ModifiedByID  
  LEFT OUTER JOIN (SELECT LookupID, Value AS Lookup FROM Lookup AS Lookup_1) L_1_1  
   ON L_1_1.LookupID = N.NoteTypeID
  LEFT OUTER JOIN (SELECT LinkLookupID, Value AS LinkLookup FROM LinkLookup AS Lookup_2) L_1_2  
   ON L_1_2.LinkLookupID = N.NoteSubTypeID
    LEFt JOIn (select * from dbo.TimelineLink where NewDoc = 'Note') tl  
   on N.NoteID = tl.NewDocID
   LEFT JOIN Staff ST  
   ON N.StaffID = ST.StaffID  
  WHERE (@EntityId IS NULL OR ISNULL(N.EntityID, 0) = @EntityId) AND (@IsDeal Is NUll OR ((@IsDeal = 0 AND N.LeadID = @LeadId) OR (@IsDeal = 1 AND N.DealID = @LeadId)))  
    AND (@TicketID Is NUll OR (N.TicketID = @TicketID OR ISNULL(N.TicketID,1) = ISNULL(@LinkedTicketID,0)))  
  AND (@ActionID is NUll OR N.ActivityID = @ActionID)  
  AND (@IsJob Is NUll OR  
  (@IsJob = 1 AND N.ProjectID = @ProjectID) OR (@IsJob = 0 AND N.ProjectID = @ProjectID))  
  AND (@TaskBillingID is NUll OR @TaskBillingID=-1)  
  AND (@OpportunityID  is NUll OR N.OpportunityID = @OpportunityID)  
  AND (@StaffDetailID is NUll OR N.StaffDetailID = @StaffDetailID)  
  AND (@OnboardingID IS NULL OR @OnboardingID = -1)  
  AND (@StaffDisciplinaryID is NUll OR N.StaffDisciplinaryID = @StaffDisciplinaryID)  
  AND (@StaffID is NUll OR (tl.OriginDocID = @StaffID AND tl.OriginDoc = 'Staff') OR N.StaffID = @StaffID)
  AND(@MachineID Is NUll OR (tl.OriginDocID = @MachineID AND tl.OriginDoc = 'Machine'))  
  AND(@fleetID is NUll OR @fleetID=-1)  
  AND(@QuoteID is NUll OR N.QuoteID = @QuoteID)
  AND(@InvoiceID is NUll OR N.InvoiceID = @InvoiceID)
  AND(@StaffCalendarID Is NUll OR (tl.OriginDocID = @StaffCalendarID AND tl.OriginDoc = 'StaffBooking')
  OR N.StaffCalendarID=@StaffCalendarID)
  AND(@IsPopupNote='false' or (@IsPopupNote='true' and N.isPopup='true'))
  AND(@LeaveID is NUll OR @LeaveID = -1)
   AND(@ClaimID is NUll OR @ClaimID = -1)
     AND(@IsotopeItemID is NUll OR @IsotopeItemID = -1)
	 AND(@RiskRegisterID is NUll OR @RiskRegisterID = -1)
	 AND(@MaintenanceID is NUll OR @MaintenanceID = -1)

  UNION ALL  
  
  select  
   CONVERT(varchar, l.LeadStatusLogID) + '##StatusLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   ISNULL(l.[Type],(CASE WHEN ll.Value != CurrentStatus THEN 'UserChange' ELSE 'StatusLog' END)) AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.StatusDescription,'-') + (CASE WHEN l.SalesBoardFrom IS NULL THEN '' ELSE ' (' + l.SalesBoardFrom + ')' END) + ' => ' + l.CurrentStatus  + (CASE WHEN l.SalesBoardTo IS NULL THEN '' ELSE ' (' + l.SalesBoardTo + ')' END) AS Description, '' AS Subject, l.Date as DateCreated, l.Date as Expr4,  
   isnull(l.StatusDescription,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.LeadStatusLogID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from LeadStatusLog l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  left join (select * from Lookup where Class = 'LeadStatus' OR Class= 'DealStatus') ll  
   on l.StatusID = ll.LookupID  
  WHERE
l.LeadID = @LeadId
  
  UNION ALL  

  -- Handling To DO List
SELECT  
   CONVERT(varchar, td.ToDoID) + '##ToDo' AS [key],  
   td.UserID,  
   NULL AS EntityID,  
   '' AS Company,  
   NULL AS EntityContactID,  
   '' AS EntityContactIDStr, 
   [key] AS Expr1,  
   NULL AS Looup,  
   '' AS SubSubType,  
   u.UserID AS CreatedBy, 
   '' AS Description,  
   '' AS Subject,  
   td.CreatedDate AS DateCreated,  
   td.CreatedDate AS Expr4,  
   '' AS Expr6,  
   NULL AS DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   td.UserID AS AssignedTo,  
   0 AS Perc,  
   CONVERT(int, td.ToDoID) AS ID,  
   td.CreatedDate AS StartDate,  
   td.CreatedDate AS EndDate,  
   '' AS LeadName,  
   '' AS DealName,  
   '' AS Location,  
   '' AS Comments,  
   '' AS ModifiedBy,  
   '' AS ModuleDetails,  
   '' AS ResolutionMethod  
FROM 
(
select 'ToDoAdded' as [key],ToDoID,CreatedDate,UserID,UserModuleID,RecordID from ToDoList
UNION ALL
select 'ToDoRemoved' as [key],ToDoID,RemovedDate as CreatedDate,UserID,UserModuleID,RecordID from ToDoList where ISNULL(IsRemoved,0) = 1 AND RemovedDate IS NOT NULL
UNION ALL
select 'ToDoCompleted' as [key],ToDoID,CompletedDate as CreatedDate,UserID,UserModuleID,RecordID from ToDoList where ISNULL(IsComplete,0) = 1 AND CompletedDate IS NOT NULL
)td  
JOIN UserModule um on td.UserModuleID = td.UserModuleID
LEFT JOIN Users u ON td.UserID = u.UserID
where (um.ModuleName = 'MiLeads' AND td.RecordID = @LeadId) OR
	(um.ModuleName = 'MiDeals' AND td.RecordID = @LeadId) OR
	(um.ModuleName = 'Quote' AND td.RecordID = @QuoteID) OR
	(um.ModuleName = 'JOBS' AND td.RecordID = @ProjectID) OR
	(um.ModuleName = 'TicketReport' AND td.RecordID = @TicketID) OR
	(um.ModuleName = 'Projects' AND td.RecordID = @ProjectID) OR
	(um.ModuleName = 'Action' AND td.RecordID = @ActionID)

UNION ALL

  select  
   CONVERT(varchar, l.TASK_BILLING_MASTER_STATUS_LOG_ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   '' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(os.Value,'-') + ' => ' + isnull(ns.Value,'-') AS Description, '' AS Subject, l.DateChanged as DateCreated, l.DateChanged as Expr4,  
   isnull(os.Value,'-') + ' => ' + isnull(ns.Value,'-') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.TASK_BILLING_MASTER_STATUS_LOG_ID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from TASK_BILLING_STATUS_LOG l  
  left join Lookup ns  
   on l.NewStatusID = ns.LookupID  
  left join Lookup os  
   on l.OldStatusID = os.LookupID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.TaskBillingID = @TaskBillingID  

  UNION ALL

  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.OldValue,'-') + ' => ' + isnull(l.NewValue,'-') AS Description, '' AS Subject, l.Date as DateCreated, l.Date as Expr4,  
   isnull(l.OldValue,'-') + ' => ' + isnull(l.NewValue,'-') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   l.ID AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from RiskRegister_Log l  
  Left Join Users u  
   on l.UserID = u.UserID  
  WHERE l.RiskRegisterID = @RiskRegisterID  

    UNION ALL --RISK CREATED--  
  
  select  
   CONVERT(varchar, cm.RiskRegisterID) + '##RiskCreated' AS [key],  
   cm.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'RiskCreated' AS Expr1,  
   '' as Looup,  
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Risk('+CONVERT(varchar, cm.RiskRegisterID)+')' AS Description,  
   '' AS Subject,  
   cm.DateCreated as DateCreated,  
   cm.DateCreated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   cm.RiskRegisterID AS ID,    
   cm.DateCreated AS StartDate,    
   cm.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from RiskRegister cm  
  LEFt JOIn Users ur  
   on (cm.CreatedBy= ur.UserID)  
  WHERE cm.RiskRegisterID = @RiskRegisterID
  
  UNION ALL --DEAL QUOTE CREATED--  
  
  select  
   CONVERT(varchar, cm.DocID) + '##QuoteCreated' AS [key],  
   cm.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'QuoteCreated' AS Expr1,  
   '' as Looup,  
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Quote('+CONVERT(varchar, cm.DocID)+')' AS Description,  
   '' AS Subject,  
   cm.DateCreated as DateCreated,  
   cm.DateCreated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, cm.DocID) AS ID,    
   cm.DateCreated AS StartDate,    
   cm.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from COST_ESTIMATE_MASTER cm  
  LEFt JOIn Users ur  
   on (cm.CreatedBy= ur.UserID)  
  WHERE (@IsDeal=1 and cm.PipelineLeadFromId=@LeadId)  
  OR (cm.DocID = @QuoteID)  
  
  UNION ALL --QUOTE UPDATED--  
  
  select  
   CONVERT(varchar, cm.DocID) + '##QuoteUpdated' AS [key],  
   cm.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'QuoteUpdated' AS Expr1,  
   '' as Looup,  
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Quote ('+CONVERT(varchar, cm.DocID)+') Updated' AS Description,  
   '' AS Subject,  
   cm.LastUpdated as DateCreated,  
   cm.LastUpdated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, cm.DocID) AS ID,    
   cm.LastUpdated AS StartDate,    
   cm.LastUpdated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from COST_ESTIMATE_MASTER cm  
  LEFt JOIn Users ur  
   on (cm.ModifiedBy= ur.UserID)  
  WHERE cm.DocID = @QuoteID  
  
  UNION ALL --INVOICE CREATED--  
  
  select  
   CONVERT(varchar, cm.DocID) + '##InvoiceCreated' AS [key],  
   cm.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'InvoiceCreated' AS Expr1,  
   '' as Looup,  
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Invoice('+CONVERT(varchar, cm.DocID)+')' AS Description,  
   '' AS Subject,  
   cm.DateCreated as DateCreated,  
   cm.DateCreated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, cm.DocID) AS ID,    
   cm.DateCreated AS StartDate,    
   cm.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from DEBTOR_MASTER cm  
  LEFt JOIn Users ur  
   on (cm.CreatedBy= ur.UserID)  
  WHERE cm.DocID = @InvoiceID
  
  UNION ALL --INVOICE UPDATED--  
  
  select  
   CONVERT(varchar, cm.DocID) + '##InvoiceUpdated' AS [key],  
   cm.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'InvoiceUpdated' AS Expr1,  
   '' as Looup,  
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Invoice ('+CONVERT(varchar, cm.DocID)+') Updated' AS Description,  
   '' AS Subject,  
   cm.LastUpdated as DateCreated,  
   cm.LastUpdated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, cm.DocID) AS ID,    
   cm.LastUpdated AS StartDate,    
   cm.LastUpdated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from DEBTOR_MASTER cm  
  LEFt JOIn Users ur  
   on (cm.ModifiedBy= ur.UserID)  
  WHERE cm.DocID = @InvoiceID  

  UNION ALL --JOB STATUS LOG--  
  
  select  
   CONVERT(varchar, l.TechnicianTimesheetID) + '##JobTechnicianTimesheetLog' AS [key],  
   u.UserID,  
   null as EntityID,  
   null as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'JobTechnicianTimesheetLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   l.Status AS Description,  
   '' AS Subject,  
   ISNULL(l.EndTime,l.StartTime) as DateCreated,  
   ISNULL(l.EndTime,l.StartTime) as Expr4,  
   ISNULL(ISNULL(TLO.Value,OLL.Value),'') + ' => ' +  ISNULL(ISNULL(TLN.Value,ll.value),'') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.TechnicianTimesheetID) AS ID,  
   l.StartTime AS StartDate,  
   l.EndTime AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   null as Location,  
   ll.Value as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from JobTechnicianTimesheet l  
  Left Join JobTechnicianStatus_Log TL  
   ON L.TechnicianTimesheetID = TL.JobTechnicianTimesheetID  
  Left Join Users u  
   on l.StaffID = u.StaffID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  left join Lookup ll  
   on l.JobTimeStatusID = ll.LookupID  
  Left Join Lookup OLL  
   on l.OldJobTimeStatusID = OLL.LookupID  
  Left Join Lookup TLN  
   on TL.ChangedToStatusID = TLN.LookupID  
  Left Join Lookup TLO  
   on TL.ChangedFromStatusID = TLO.LookupID  
  WHERE ISNULL(@IsJob,0) = 1  
   and (l.ProjectID = @ProjectID)  
  
  UNION ALL --DEAL JOB CREATED--  
  
  select  
   CONVERT(varchar, prj.ProjectID) + '##JobCreated' AS [key],  
   prj.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'JobCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Job('+CONVERT(varchar, prj.ProjectID)+')' AS Description,  
   '' AS Subject,  
   prj.DateAdded as DateCreated,  
   prj.DateAdded as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.ProjectID) AS ID,  
   prj.DateAdded AS StartDate,  
   prj.DateAdded AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Projects prj  
  LEFt JOIn Users ur  
   on prj.CreatedBy= ur.UserID  
  WHERE isJob=1  
   and ((@IsDeal=1  
   and prj.LeadID=@LeadId) OR prj.ProjectID = @ProjectID)  

   UNION ALL --COPY JOB CREATED--  
  
  select  
   CONVERT(varchar, lnkJob.ToDocID) + '##CopyJob' AS [key],  
   prj.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'CopyJob' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   IIF(lnkJob.FromDocID = @ProjectID,'Copied job('+CONVERT(varchar, lnkJob.ToDocID)+')','Copied from job('+CONVERT(varchar, lnkJob.FromDocID)+')') AS Description,  
   '' AS Subject,  
   prj.DateAdded as DateCreated,  
   prj.DateAdded as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.ProjectID) AS ID,  
   prj.DateAdded AS StartDate,  
   prj.DateAdded AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from (select * from LinkedActivities where FromDocType='Job' and ToDocType='Job') lnkJob
  JOIN Projects prj  
  ON lnkJob.ToDocID=prj.ProjectID
  LEFt JOIn Users ur  
   on prj.CreatedBy= ur.UserID  
  WHERE isJob=1 and (lnkJob.FromDocID = @ProjectID OR lnkJob.ToDocID=@ProjectID)

   UNION ALL --BOOKING CREATED--  
  
  select  
   CONVERT(varchar, prj.StaffCalendarID) + '##BookingCreated' AS [key],  
   prj.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'BookingCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Booking('+CONVERT(varchar, prj.StaffCalendarID)+')' AS Description,  
   '' AS Subject,  
   prj.DateCreated as DateCreated,  
   prj.DateCreated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.StaffCalendarID) AS ID,  
   prj.DateCreated AS StartDate,  
   prj.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffCalendar prj  
  LEFt JOIn Users ur  
   on prj.CreatedBy= ur.UserID  
  WHERE prj.StaffCalendarID = @StaffCalendarID

   UNION ALL --BOOKING INVOICE CREATED--  
  
  select  
   CONVERT(varchar, prj.StaffCalendarID) + '##InvoiceCreated' AS [key],  
   DM.CreatedBy as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'InvoiceCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Invoice('+CONVERT(varchar, DM.DocNo)+')' AS Description,  
   '' AS Subject,  
   DM.DateCreated as DateCreated,  
   DM.DateCreated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.StaffCalendarID) AS ID,  
   DM.DateCreated AS StartDate,  
   DM.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffCalendar prj  
  join StaffCalendarLinkDocs scld on prj.StaffCalendarID = scld.StaffCalendarID
  join DEBTOR_MASTER DM on scld.DebtorMasterID = DM.DocID
  LEFt JOIn Users ur  
   on DM.CreatedBy= ur.UserID  
  WHERE prj.StaffCalendarID = @StaffCalendarID

  UNION ALL --LEAVE CREATED--  
  
  select  
   CONVERT(varchar, prj.LeaveID) + '##LeaveCreated' AS [key],  
   prj.UserID as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'LeaveCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Leave('+CONVERT(varchar, prj.LeaveID)+')' AS Description,  
   '' AS Subject,  
   prj.Date as DateCreated,  
   prj.Date as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.LeaveID) AS ID,  
   prj.Date AS StartDate,  
   prj.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from LeaveStatus_Log prj  
  LEFt JOIn Users ur  
   on prj.UserID= ur.UserID  
  WHERE prj.Type='LeaveCreated' and prj.LeaveID=@LeaveID
  
  UNION ALL --CLAIM CREATED--  
  
  select  
   CONVERT(varchar, prj.DocID) + '##ClaimCreated' AS [key],  
   prj.UserID as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'ClaimCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Claim('+CONVERT(varchar, prj.DocID)+')' AS Description,  
   '' AS Subject,  
   prj.Date as DateCreated,  
   prj.Date as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.DocID) AS ID,  
   prj.Date AS StartDate,  
   prj.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ClaimStatus_Log prj  
  LEFt JOIn Users ur  
   on prj.UserID= ur.UserID  
  WHERE prj.Type='ClaimCreated' and prj.DocID=@ClaimID

  UNION ALL --STOCK TRANSFER CREATED--  
  
  select  
   CONVERT(varchar, prj.DocID) + '##StockTransferCreated' AS [key],  
   prj.UserID as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StockTransferCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created StockTransfer('+CONVERT(varchar, prj.DocID)+')' AS Description,  
   '' AS Subject,  
   prj.Date as DateCreated,  
   prj.Date as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, prj.DocID) AS ID,  
   prj.Date AS StartDate,  
   prj.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ClaimStatus_Log prj  
  LEFt JOIn Users ur  
   on prj.UserID= ur.UserID  
  WHERE prj.Type='StockTransferCreated' and prj.DocID=@StockTransferID

  UNION ALL  
  
  select  
   CONVERT(varchar, l.IsotopLogID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(os.Value,'-') + ' => ' + isnull(ns.Value,'-') AS Description, '' AS Subject, l.Date as DateCreated, l.Date as Expr4,  
   isnull(os.Value,'-') + ' => ' + isnull(ns.Value,'-') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.IsotopLogID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from IsotopMovementLog l  
  left join Lookup ns  
   on l.LocationID = ns.LookupID  
  left join Lookup os  
   on l.OldLocationID = os.LookupID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.LineID = @IsotopeItemID  

   UNION ALL
  
  select  
   CONVERT(varchar, l.DocID) + '##CreatedByLog' AS [key],  
   l.CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'CreatedByLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   (CASE WHEN u.UserID is null THEN '-' ELSE ISNULL(u.Firstname,'') + ' ' +ISNULL(u.Surname,'') END) AS Description,  
   '' AS Subject,  
   l.DateCreated as DateCreated,  
   l.DateCreated as Expr4,    
   (CASE WHEN u.UserID is null THEN '-' ELSE ISNULL(u.Firstname,'') + ' ' +ISNULL(u.Surname,'') END) AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.CreatedBy as AssignedTo,  
   0 AS Perc, CONVERT(int, l.DocID) AS ID,  
   l.DateCreated AS StartDate,  
   l.DateCreated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from AccMANUFACTURE l  
  Left join AccMANUFACTURE_MATERIALS aman on l.DocID = aman.DocID
  Left Join Users u on l.CreatedBy = u.UserID
  WHERE aman.LineID = @IsotopeItemID

  UNION ALL --JOB STATUS LOG--  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.jStatus,'-') + ' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.jStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   l.GeoLocation as Location,  
   l.Comments as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from JobStatus_Log l  
  join Projects p on l.JobID = p.ProjectID
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE ((ISNULL(@IsJob,0) = 1 AND ISNULL(p.isJob,0) = 1) OR (ISNULL(@IsJob,0) = 0 AND ISNULL(p.isJob,0) = 0))  
   and l.JobID = @ProjectID  
  
  UNION ALL --MAINTENANCE STATUS LOG--  
  
  select  
   CONVERT(varchar, l.LogID) + '##StatusLog' AS [key],  
   l.UserID,  
   p.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(os.Value,'-') + ' => ' + st.Value AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(os.Value,'-') + ' => ' + st.Value AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.LogID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from MaintenanceStatus_Log l  
  join Maintenance p on l.MaintenanceID = p.MaintenanceID
  left join Entity E  
   ON p.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
    left join Lookup os  
   on l.OldStatusID = os.LookupID  
    left join Lookup st  
   on l.StatusID = st.LookupID  
  WHERE l.MaintenanceID = @MaintenanceID  
  
  UNION ALL --JOB STATUS LOG--  
  
  select  
   CONVERT(varchar, l.[ID]) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   l.[Type] AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull((CASE  
    WHEN l.[Type]='ScheduleLog' OR l.[Type] = 'JobDateChanged' OR l.[Type] = 'SignOffComment' THEN l.OldValue  
    WHEN l.[Type]='UserChange' THEN stuff((  
    select ',' + u.FirstName+' '+u.Surname  
    from Users u  
    join Staff s  
    on u.StaffID= s.StaffID  
    where s.StaffID in (SELECT s FROM [dbo].[Split] (',',l.OldValue))  
    for xml path('')),1,1,'')  
    ELSE ''  
    END)  
  
    ,'-') + ' => ' +  
   (CASE  
   WHEN l.[Type]='ScheduleLog' OR l.[Type] = 'JobDateChanged' OR l.[Type] = 'CancelReason' OR l.[Type] = 'SignOffComment' THEN l.NewValue  
   WHEN l.[Type]='UserChange'  
   THEN  
   stuff((  
   select ',' + u.FirstName+' '+u.Surname  
   from Users u  
   join Staff s  
   on u.StaffID= s.StaffID  
   where s.StaffID in (SELECT s FROM [dbo].[Split] (  
      ','  
     ,l.NewValue))  
   for xml path('')  
   ),1,1,'')  
   ELSE ''  
   END) AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.OldValue,'-') + ' => ' + l.NewValue AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from JobDetailLog l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE ISNULL(@IsJob,0) = 1  
   and (l.JobId = @ProjectID)  

   UNION ALL --Project Dates LOG--  
  
  select  
   CONVERT(varchar, l.[ID]) + '##ProjectDatesLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   l.[Type] AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.OldValue,'-') + ' => ' + isnull(l.NewValue,'-') AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.OldValue,'-') + ' => ' + isnull(l.NewValue,'-') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from JobDetailLog l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE ISNULL(@IsJob,0) = 0  
   and (l.JobId = @ProjectID)  
  
  UNION ALL --TICKET STATUS LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,'' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ticketStatus_log l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  
   and isnull(l.Type,'')=''  
  
  UNION ALL --Due Dat STATUS LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ID) + '##DueDateLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'DueDateLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ticketStatus_log l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  
   and l.Type='Due Date'  
  
  UNION ALL --TICKET FIELD LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ID) + '##TicketFieldLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'TicketFieldLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Type as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ticketStatus_log l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  
   and l.Type IN ('Company Type','Ticket Sub Status','Ticket Sub Sub Status','Ticket Type','Severity','Problem Details','Subject','Problem Type','Problem Sub Type','Ticket Priority')  
  
  UNION ALL --NOTIFY USERS LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ID) + '##TicketFieldLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'TicketFieldLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(stuff((  
    select ',' + u.Value  
    from Lookup u  
    where u.LookupID in (SELECT s FROM [dbo].[Split] (',',l.tStatus))  
    for xml path('')),1,1,'')  
    ,'-') + ' => ' +  
   isnull(stuff((  
   select ',' + u.Value  
   from Lookup u  
   where u.LookupID in (SELECT s FROM [dbo].[Split] (  
      ','  
     ,l.CurrentStatus))  
   for xml path('')  
   ),1,1,''),'-')  
   AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Type as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ticketStatus_log l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  
   and l.Type='Ticket Config'  
  
  UNION ALL --NOTIFY USERS LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ID) + '##NotifyUsersLog' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'NotifyUsersLog' AS Expr1,  
   null as Looup,  
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(stuff((  
    select ',' + s.Firstname+' '+s.Surname  
    from Users u  
    join Staff s  
    on u.StaffID= s.StaffID  
    where s.StaffID in (SELECT s FROM [dbo].[Split] (',',l.tStatus))  
    for xml path('')),1,1,'')  
    ,'-') + ' => ' +  
   isnull(stuff((  
   select ',' + s.Firstname+' '+s.Surname  
   from Users u  
   join Staff s  
   on u.StaffID= s.StaffID  
   where s.StaffID in (SELECT s FROM [dbo].[Split] (  
      ','  
     ,l.CurrentStatus))  
   for xml path('')  
   ),1,1,''),'-')  
   AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.tStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ticketStatus_log l  
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  
   and l.Type='Notify Users'  
  
  UNION ALL --TICKET ASSIGNEE LOG-- (2)  
  
    select  
   CONVERT(varchar, l.AssignToLogID) + '##AssigneeLog' AS [key],  
   l.ChangedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
    'AssigneeLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   (CASE WHEN l.OldAssignToID is null THEN '-' ELSE ISNULL(oa.Firstname,'') + ' ' +ISNULL(oa.Surname,'') END) + ' => ' + (CASE WHEN l.NewAssignToID is null THEN '-' ELSE ISNULL(na.Firstname,'') + ' ' +ISNULL(na.Surname,'') END) AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   (CASE WHEN l.OldAssignToID is null THEN '-' ELSE ISNULL(oa.Firstname,'') + ' ' +ISNULL(oa.Surname,'') END) + ' => ' + (CASE WHEN l.NewAssignToID is null THEN '-' ELSE ISNULL(na.Firstname,'') + ' ' +ISNULL(na.Surname,'') END) AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.ChangedBy as AssignedTo,  
   0 AS Perc, CONVERT(int, l.AssignToLogID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Reason as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from assignto_logs l  
  Left Join Users u  
   on l.ChangedBy = u.UserID  
  left join Users oa  
   on l.OldAssignToID = oa.UserID  
  left join Users na  
   on l.NewAssignToID = na.UserID  
  WHERE (@TicketID is not null and (l.DocID = @TicketID OR ISNULL(l.DocID,1) = ISNULL(@LinkedTicketID,0)) and l.Module = 'Ticket')  
  or (@OnboardingID is not null and l.DocID = @OnboardingID and l.Module = 'OnboardAssignTo')

    UNION ALL --REPORTTO LOG--  
  
  select  
   CONVERT(varchar, l.AssignToLogID) + '##ReportingToLog' AS [key],  
   l.ChangedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'ReportingToLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   (CASE WHEN os.StaffID is null THEN '-' ELSE ISNULL(os.Firstname,'') + ' ' +ISNULL(os.Surname,'') END) + ' => ' + (CASE WHEN ns.StaffID is null THEN '-' ELSE ISNULL(ns.Firstname,'') + ' ' +ISNULL(ns.Surname,'') END) AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   (CASE WHEN os.StaffID is null THEN '-' ELSE ISNULL(os.Firstname,'') + ' ' +ISNULL(os.Surname,'') END) + ' => ' + (CASE WHEN ns.StaffID is null THEN '-' ELSE ISNULL(ns.Firstname,'') + ' ' +ISNULL(ns.Surname,'') END) AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.ChangedBy as AssignedTo,  
   0 AS Perc, CONVERT(int, l.AssignToLogID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Reason as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from assignto_logs l  
  Left Join Users u  
   on l.ChangedBy = u.UserID  
  left join Staff os  
   on l.OldAssignToID = os.StaffID  
  left join Staff ns  
   on l.NewAssignToID = ns.StaffID  
  WHERE @OnboardingID is not null and l.DocID = @OnboardingID and l.Module = 'OnboardReportingTo'
  
  UNION ALL --TICKET RESOLUTION LOG-- (2)  
  
  select  
   CONVERT(varchar, l.ticketID) + '##ResolutionDetails' AS [key],  
   l.UserID,  
   l.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'ResolutionDetails' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.tResults,'') AS Description,  
   ISNULL(ll.Value,'') AS Subject,  
   l.DateCompleted as DateCreated,  
   l.DateCompleted as Expr4,  
   isnull(l.tResults,'') AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.LastModifiedBy as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ticketID) AS ID,  
   l.DateCompleted AS StartDate,  
   l.DateCompleted AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
rm.Value ResolutionMethod
  from Tickets l  
  left join lookup rm on l.ResolutionMethodID=rm.LookupID and rm.Class='ResolutionMethod'
  left join Entity E  
   ON l.EntityID = E.EntityID  
  Left Join Users u  
   on l.LastModifiedBy = u.UserID  
  left join Lookup ll  
   on l.ResolutionType = ll.LookupID  
  WHERE (l.TicketID = @TicketID OR ISNULL(l.TicketID,1) = ISNULL(@LinkedTicketID,0))  
   and l.TicketID is not null  

   Union ALL --Created Ticket Status Log
  
  select  
   CONVERT(varchar, tk.ticketID) + '##TicketCreated' AS [key],  
   tk.LogByID as UserID,  
   null as EntityID,  
   '' as Company,
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'TicketCreated' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   'Created Ticket('+CONVERT(varchar, tk.ticketID)+')'+
   iif(tk.FleetInsuranceClaimID is not null and @fleetID is not null,'(Linked Claim:'+fc.ClaimDescription+')','') AS Description,  
   tk.tSubj AS Subject,  
   tk.DateCaptured as DateCreated,  
   tk.DateCaptured as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, tk.ticketID) AS ID,  
   tk.DateCaptured AS StartDate,  
   tk.DateCaptured AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
   rm.Value as ResolutionMethod
  from Tickets tk
  left join lookup rm on tk.ResolutionMethodID=rm.LookupID and rm.Class='ResolutionMethod'
  LEFt JOIn Users ur  
   on tk.LogByID= ur.UserID
   left join FleetInsuranceClaim fc
   on tk.FleetInsuranceClaimID=fc.FleetInsuranceClaimID
  WHERE (tk.ticketID =isnull(@TicketID,0) OR
  fc.FleetID=isnull(@fleetID,0))  

    UNION ALL

	SELECT CONVERT(varchar, l.DocID) + '##Quote' AS [key],
	l.CreatedBy as UserID,   
   null as EntityID,  
   '' as Company, 
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'Quote' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy, 
   l.Descr AS Description,   
   '' AS Subject,   
   l.DateCreated as DateCreated,   
   l.DateCreated as Expr4,    
   '' AS Expr6,   
   null as DivID,   
   ur.Firstname + ' ' + ur.Surname AS  Created_By,   
   null as AssignedTo,   
   0 AS Perc,   
   CONVERT(int, l.DocID) AS ID,   
   l.DateCreated AS StartDate,   
   l.DateCreated AS EndDate,  
   '' as LeadName,   
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
	from Cost_Estimate_Master l
	 LEFt JOIn Users ur   
    on l.CreatedBy= ur.UserID 
	LEFT JOIN Tickets t 
	on l.DocID = t.CEDocID
	where (@TicketID IS NOT NULL AND (l.TicketID = @TicketID OR t.ticketID = @TicketID))

	UNION ALL

	select  
   CONVERT(varchar, tk.ticketID) + '##Ticket' AS [key],  
   tk.LogByID as UserID,   
   null as EntityID,  
   '' as Company, 
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'Ticket' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,   
   '' AS Description,   
   tk.tSubj AS Subject,   
   tk.DateCaptured as DateCreated,   
   tk.DateCaptured as Expr4,    
   '' AS Expr6,   
   null as DivID,   
   ur.Firstname + ' ' + ur.Surname AS  Created_By,   
   null as AssignedTo,   
   0 AS Perc,   
   CONVERT(int, tk.ticketID) AS ID,   
   tk.DateCaptured AS StartDate,   
   tk.DateCaptured AS EndDate,  
   '' as LeadName,   
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Tickets tk  
  LEFt JOIn Users ur   
   on tk.LogByID= ur.UserID 
   left join COST_ESTIMATE_MASTER cem
   on tk.ticketID=cem.TicketID
  WHERE (@QuoteID IS NOT NULL AND (tk.CEDocID =@QuoteID OR cem.DocID = @QuoteID))
 
  UNION ALL --ACTION STATUS LOG--  
  
  select  
   CONVERT(varchar, al.ActivityOutcomeLogID) + '##StatusLog' AS [key],  
   al.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(ol.Value,'-') + (CASE WHEN fas.Value IS NULL THEN '' ELSE ' (' + fas.Value + ')' END) + ' => ' + nw.Value  + (CASE WHEN tas.Value IS NULL THEN '' ELSE ' (' + tas.Value + ')' END) AS Description,  
   '' AS Subject,  
   al.DateChanged as DateCreated,  
   al.DateChanged as Expr4,    
   isnull(ol.Value,'-') + ' => ' + nw.Value AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   al.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, al.ActivityOutcomeLogID) AS ID,  
   al.DateChanged AS StartDate,  
   al.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ActivityOutcomeLog al  
  left join lookup nw  
   on al.NewOutcomeID = nw.LookupID  
  left join Lookup ol  
   on al.OldOutcomeID = ol.LookupID  
  left join lookup fas  
   on al.ActionBoardFrom = fas.LookupID  
  left join Lookup tas  
   on al.ActionBoardTo = tas.LookupID  
  left join Users u  
   on al.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE al.ActivityID = @ActionID  
   and al.ActivityID is not null  
  
  Union All  
  
  select  
   CONVERT(varchar,ed.EntityDocumentID) + '##DocumentLog' AS [key],  
   usr.UserID,  
   ed.EntityID,  
   E.Company as Company,  
   ed.EntityContactID,'' as EntityContactIDStr,  
   'DocumentLog' as Type,  
   '' as SubType,
   '' AS SubSubType,
   Null AS AssignedTo,  
   'Document Added ('+Name+')' as Description,  
   dt.Value as Subject,  
   ed.DateLinked as DateCreated,  
   ed.DateLinked AS Expr4,  
   s.Value as Expr6,  
   null as DivID,  
   usr.FirstName + ' ' + usr.Surname AS [Created By],  
   null as AssessmentID,  
   0 AS Perc,  
   ed.EntityDocumentID AS ID,  
   ed.DateLinked AS StartDate,  
   ed.DateLinked AS EndDate,  
   null as LeadName,  
   null as DealName,  
   (CASE WHEN ed.Name IS NOT NULL THEN ed.Path + '/' + ed.Name ELSE null END) as Location,  
   ed.Description as Comments ,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from EntityDocument ed  
  left join Entity E  
   ON ed.EntityID = E.EntityID  
  left join Staff stf  
   on stf.StaffID= ed.staffid  
  join Users usr  
   on usr.StaffID= stf.StaffID  
  left join Lookup s  
   ON ed.DocStatusID = s.LookupID  
  left join Lookup dt  
   ON ed.DocTypeID = dt.LookupID  
LEFT JOIN EntityDocumentLink EDL
	ON ED.EntityDocumentID = EDL.EntityDocumentID
  WHERE
  (@EntityId IS NULL OR ISNULL(ed.EntityID, 0) = @EntityId)
  AND (@IsDeal Is NUll OR ((@IsDeal = 0 AND ed.LeadID = @LeadId) OR (@IsDeal = 1 AND ed.DealID = @LeadId)))  
  AND (@TicketID Is NUll OR (ed.TicketID = @TicketID OR ISNULL(ed.TicketID,1) = ISNULL(@LinkedTicketID,0)))  
  AND (@ActionID is NUll OR ed.actionid = @ActionID)  
  AND (@ProjectID Is NUll OR ed.ProjectID = @ProjectID)  
  AND (@TaskBillingID is NUll OR @TaskBillingID=-1)  
  AND (@OpportunityID  is NUll OR ed.OpportunityID = @OpportunityID)  
  AND (@StaffDetailID is NUll OR ed.StaffDetailID = @StaffDetailID)  
  AND (@OnboardingID IS NULL OR @OnboardingID = -1)  
  AND (@StaffDisciplinaryID is NUll OR ed.StaffDisciplinaryID = @StaffDisciplinaryID)  
  AND (@StaffID is NUll OR @StaffID=-1)  
  AND (@MachineID Is NUll OR @MachineID=-1)  
  AND (@fleetID is NUll OR @fleetID=-1)  
  AND (@QuoteID is NUll OR ed.LinkedCostEstimateDetailID = @QuoteID)  
  AND (@StaffCalendarID Is NUll OR @StaffCalendarID=-1)  
  AND (@LeaveID is NUll OR @LeaveID = -1)
  AND (@ClaimID is NUll OR @ClaimID = -1)
  AND (@IsotopeItemID is NUll OR @IsotopeItemID = -1)
  AND (@InvoiceID is NUll OR ed.InvoiceID = @InvoiceID)
  AND (@RiskRegisterID is NUll OR EDL.RiskRegisterID = @RiskRegisterID)
  AND (@MaintenanceID is NUll OR EDL.MaintenanceID = @MaintenanceID)

Union All  
  
  select  
   CONVERT(varchar,elc.NoteID) + '##EmailLogComment' AS [key],  
   usr.UserID,  
   ed.EntityID,  
   E.Company as Company,  
   ed.EntityContactID,'' as EntityContactIDStr,  
   'EmailLogComment' as Type,  
   '' as SubType,
   '' AS SubSubType,
   ISNULL(elc.ModifiedByID,elc.createbyid) AS AssignedTo,  
   elc.Description as Description,  
   '' as Subject,  
   elc.Date as DateCreated,  
   elc.Date AS Expr4,  
   '' as Expr6,  
   null as DivID,  
   usr.FirstName + ' ' + usr.Surname AS [Created By],  
   null as AssessmentID,  
   0 AS Perc,  
   elc.NoteID AS ID,  
   elc.Date AS StartDate,  
   elc.Date AS EndDate,  
   null as LeadName,  
   null as DealName,  
   '' as Location,  
   '' as Comments ,
    mo.FirstName + ' ' + mo.Surname as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Notes elc
  join EntityDocument ed  
  ON elc.EmailLogID = ed.EntityDocumentID
  left join Entity E  
   ON ed.EntityID = E.EntityID  
  left join Users usr  
   on usr.UserID= elc.createbyid
    left join Users mo  
   on mo.UserID= elc.ModifiedByID
  WHERE ISNULL(elc.IsInternal,0) = 0
  AND @Module = 'Ticket'
    AND (ed.TicketID = @TicketID OR ISNULL(ed.TicketID,1) = ISNULL(@LinkedTicketID,0))
UNION ALL  
  
  select  
   CONVERT(varchar,elc.NoteID) + '##EmailLogComment' AS [key],  
   usr.UserID,  
   e.EntityID,  
   EE.Company as Company,  
   null,  
   '' as EntityContactIDStr,  
   'EmailLogComment' as Type,  
   '' as SubType,
   '' AS SubSubType,
     ISNULL(elc.ModifiedByID,elc.createbyid) AS AssignedTo,
   elc.Description as Description,  
   '' as Subject,  
   elc.Date as DateCreated,  
   elc.Date AS Expr4,  
   '' as Expr6,  
   null as DivID,  
   usr.FirstName + ' ' + usr.Surname AS [Created By],  
   null as AssessmentID,  
   0 AS Perc,  
   elc.NoteID AS ID,  
   elc.Date AS StartDate,  
   elc.Date AS EndDate,  
   null as LeadName,  
   null as DealName,  
   '' as Location,  
   '' as Comments ,
    mo.FirstName + ' ' + mo.Surname as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Notes elc
  join EmailSentLog e  
  ON elc.EmailLogID = e.EmailSentLogID
  left join Entity EE  
   ON e.EntityID = EE.EntityID  
  join Users usr  
   on usr.UserID= elc.createbyid
  left  join Users mo  
   on mo.UserID= elc.ModifiedByID
  WHERE ISNULL(elc.IsInternal,0) = 1
   AND (@Module = 'Ticket' AND e.ModuleName = 'Ticket' AND (e.DocID = @TicketID OR ISNULL(e.DocID,1) = @LinkedTicketID))

  Union All

    select  
   CONVERT(varchar, l.[ID]) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   l.[Type] AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   Case when l.Type != 'DateCreatedLog' then isnull(l.OldValue,'-') + ' => '+l.NewValue
   ELSE 'Disciplinary Created' END  AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   Case when l.Type != 'DateCreatedLog' then isnull(l.OldValue,'-') + ' => '+l.NewValue
   ELSE 'Disciplinary Created' END AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod

  from DisciplinaryDetailLog l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE @StaffDisciplinaryID is not null and l.StaffDisciplinaryID = @StaffDisciplinaryID
  
  Union All --Timesheet Logs  
  
  select  
   CONVERT(varchar, d.DevApptID) + '##TimesheetLog' AS [key],  
   u.UserID,  
   d.EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'TimesheetLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   d.ForUserId as CreatedBy,  
   isnull(l.Value,'-') + ' => ' +convert(varchar, d.Date,1) AS Description,  
   '' AS Subject,  
   d.Date as DateCreated,  
   d.Date as Expr4,    
   isnull(l.Value,'-') + ' => ' + l.Value AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   d.CreateUserId as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, d.DevApptID) AS ID,  
   d.Date AS StartDate,  
   d.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from DevAppointment d  
  left join Entity E  
   ON d.EntityID = E.EntityID  
  Left Join Users u  
   on u.UserID = d.ForUserId  
  left join Lookup l  
   on l.LookupID = d.DevApptStatus  
  WHERE (d.GeneralDescription = convert(varchar,@TicketID) OR ISNULL(d.GeneralDescription,1) = convert(varchar,ISNULL(@LinkedTicketID,0)))  
   and d.GeneralDescription is not null  
   and ISNULL(d.GeneralDescription,'0') <> '0'
  
  UNION ALL  
  
  select  
   CONVERT(varchar,e.EmailSentLogID) + '##EmailLog' AS [key],  
   usr.UserID,  
   e.EntityID,  
   EE.Company as Company,  
   null,  
   '' as EntityContactIDStr,  
   'EmailLog' as Type,  
   e.EmailTo as SubType ,
   e.EmailCC AS SubSubType,
   e.SentByUserID AS AssignedTo,  
   e.ModuleName as Description,  
   e.EmailSubject as Subject,  
   e.DateSent as DateCreated,  
   e.DateSent AS Date,  
   e.EmailFrom as Status,  
   null as DivID,  
   usr.FirstName + ' ' + usr.Surname AS [Created By],  
   null as AssessmentID,  
   0 AS Perc,  
   e.EmailSentLogID AS ID,  
   e.DateSent AS StartDate,  
   e.DateSent AS EndDate,  
   null as LeadName,  
   null as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from EmailSentLog e  
  left join Entity EE  
   ON e.EntityID = EE.EntityID  
  join Users usr  
   on usr.UserID= e.SentByUserID  
  WHERE  
   (@Module = 'Ticket' AND e.ModuleName = 'Ticket' AND (e.DocID = @TicketID OR ISNULL(e.DocID,1) = @LinkedTicketID)) OR  
   (@Module = 'Deal' AND e.ModuleName = 'Deals' AND e.DocID = @LeadId) OR  
   (@Module = 'Lead' AND e.ModuleName = 'Leads' AND e.DocID = @LeadId) OR  
   (@Module = 'Job' AND e.ModuleName = 'Job' AND e.DocID = @ProjectID) OR  
   (@Module = 'Action' AND e.ModuleName = 'Action' AND e.DocID = @ActionID) OR  
   (@Module = 'Company' AND e.ModuleName = 'CRMCompanies' AND e.DocID = @EntityId) OR  
   (@Module = 'Onboard' AND (e.ModuleName = 'Onboard' OR e.ModuleName = 'Onboarding') AND e.DocID = @StaffDetailID) OR  
   (@Module = 'Disciplinary' AND e.ModuleName = 'Disciplinary' AND e.DocID = @StaffDisciplinaryID) OR  
      (@Module = 'Staff' AND e.ModuleName = 'Staff' AND e.DocID = @StaffID) OR  
   (@Module = 'Machine' AND e.ModuleName = 'Machine' AND e.DocID = @MachineID)  OR
   (@Module = 'Quote' AND e.ModuleName = 'Quote' AND e.DocID = @QuoteID)  OR
   ((@Module = 'StaffBooking' OR @Module = 'STAFF' OR @Module = 'DETAILS')
   AND (((e.ModuleName = 'StaffBooking' OR e.ModuleName = 'BookingInvoice') AND e.DocID = @StaffCalendarID) OR (e.ModuleName = 'Invoice' AND e.DocID IN (select InvoiceID from @InvoiceIDs)))) OR
   (@Module = 'Leave' AND e.ModuleName = 'Leave' AND e.DocID = @LeaveID) OR
   (@Module = 'Claim' AND e.ModuleName = 'Claim' AND e.DocID = @ClaimID) OR
   (@Module = 'Invoice' AND e.ModuleName = 'Invoice' AND e.DocID = @InvoiceID) OR
   (@Module = 'Stock' AND e.ModuleName = 'Stock' AND e.DocID = @EntityId) OR
   (@Module = 'Project' AND e.ModuleName = 'Project' AND e.DocID = @ProjectID) OR
   (@Module = 'Fleet' AND e.ModuleName = 'Fleet' AND e.DocID = @fleetID) OR
   (@Module = 'Client' AND e.ModuleName = 'Client' AND e.DocID = @EntityId) OR
    (@Module = 'RiskRegister' AND e.ModuleName = 'RiskRegister' AND e.DocID = @RiskRegisterID) OR
	(@Module = 'Maintenance' AND e.ModuleName = 'Maintenance' AND e.DocID = @MaintenanceID)
  UNION ALL  
  
  select  
   CONVERT(varchar,s.SMSLogID) + '##SMSLog' AS [key],  
   usr.UserID,  
   null,  
   null,  
   null,  
   '' as EntityContactIDStr,  
   'SMSLog' as Type,  
   S.SMSNumber as SubType ,
   '' AS SubSubType,
   s.SMSUserID AS AssignedTo,  
   S.SMSMsg as Description,  
   s.SMSMsg as Subject,  
   s.SMSTime as DateCreated,  
   s.SMSTime AS Date,  
   '' as Status,  
   null as DivID,  
   usr.FirstName + ' ' + usr.Surname AS [Created By],  
   null as AssessmentID,  
   0 AS Perc,  
   s.SMSLogID AS ID,  
   s.SMSTime AS StartDate,  
   s.SMSTime AS EndDate,  
   null as LeadName,  
   null as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from SMSLog s  
  left join Users usr  
   on usr.UserID= s.SMSUserID  
  WHERE  
   (@Module = 'Ticket' AND s.Module = 'Ticket' AND (s.DocID = @TicketID OR ISNULL(s.DocID,1) = ISNULL(@LinkedTicketID,0))) OR  
   (@Module = 'Deal' AND s.Module = 'Deals' AND s.DocID = @LeadId) OR  
   (@Module = 'Lead' AND s.Module = 'Leads' AND s.DocID = @LeadId) OR  
   (@Module = 'Job' AND s.Module = 'Job' AND s.DocID = @ProjectID) OR  
   (@Module = 'Action' AND s.Module = 'Action' AND s.DocID = @ActionID) OR  
   (@Module = 'Company' AND s.Module = 'CRMCompanies' AND s.DocID = @EntityId) OR  
   (@Module = 'Onboard' AND (LOWER(s.Module) = 'onboard' OR LOWER(s.Module) = 'onboarding') AND s.DocID = @StaffDetailID) OR  
   (@Module = 'Disciplinary' AND s.Module = 'Disciplinary' AND s.DocID = @StaffDisciplinaryID) OR  
   ((@Module = 'Staff' AND s.Module = 'Staff' AND s.DocID = @StaffID) OR
(@Module = 'Staff' AND s.Module = 'StaffBooking' AND S.StaffID=@StaffID AND S.StaffID is not null)) OR  
   (@Module = 'Machine' AND s.Module = 'Machine' AND s.DocID = @MachineID)  OR
    (@Module = 'Quote' AND s.Module = 'Quote' AND s.DocID = @QuoteID)  OR
((@Module = 'StaffBooking' OR @Module = 'STAFF' OR @Module = 'DETAILS')
AND s.Module = 'StaffBooking' AND s.DocID = @StaffCalendarID) OR
(@Module = 'Leave' AND s.Module = 'Leave' AND s.DocID = @LeaveID) OR
   (@Module = 'Claim' AND s.Module = 'Claim' AND s.DocID = @ClaimID)  OR
   (@Module = 'Invoice' AND s.Module = 'Invoice' AND s.DocID = @InvoiceID) OR
   (@Module = 'Stock' AND s.Module = 'Stock' AND s.DocID = @EntityId) OR
   (@Module = 'Project' AND s.Module = 'Project' AND s.DocID = @ProjectID) OR
   (@Module = 'Fleet' AND s.Module = 'Fleet' AND s.DocID = @fleetID) OR
   (@Module = 'Client' AND s.Module = 'Client' AND s.DocID = @EntityId) OR
   (@Module = 'Maintenance' AND s.Module = 'Maintenance' AND s.DocID = @MaintenanceID)
  
  UNION ALL --ONBOARD STATUS LOG--  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   Case when l.StatusType = 'OnboardStaff' then 'OnboardStatusLog' when l.StatusType = 'Onboard' then 'StatusLog' when l.StatusType = 'InterviewBoard' then 'InterviewBoardLog' else l.StatusType end AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   Case when l.StatusType != 'IDNumberVerified' AND l.StatusType != 'BankAccountVerified' THEN isnull(l.sStatus,'-') + (CASE WHEN l.InterviewBoardFrom IS NULL THEN '' ELSE ' (' + l.InterviewBoardFrom + ')' END) + ' => ' + l.CurrentStatus +  (CASE WHEN l.InterviewBoardTo IS NULL THEN '' ELSE ' (' + l.InterviewBoardTo + ')' END) else '' end AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.sStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   Case when l.StatusType = 'IDNumberVerified' OR l.StatusType = 'BankAccountVerified' then l.CurrentStatus else '' end  as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from OnboardStatus_Log l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE (l.StaffDetailID = @StaffDetailID AND (l.OnboardingID IS NULL OR l.OnboardingID = @OnboardingID))  
  
  UNION ALL --Staff Disciplinary status log  
  
  select  
   CONVERT(varchar, l.DisciplinaryStatusLogID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   s.StaffID as CreatedBy,  
   isnull(lkp2.Value,'-') + (CASE WHEN l.DisciplinaryBoardFromID IS NULL THEN '' ELSE ' (' + dbd1.Value + ')' END) + ' => ' + lkp1.Value +  (CASE WHEN l.DisciplinaryBoardToID IS NULL THEN '' ELSE ' (' + dbd2.Value + ')' END) AS Description,  
   '' AS Subject,  
   l.[Date] as DateCreated,  
   l.[Date] as Expr4,    
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Expr6,  
   null as DivID,  
   s.Firstname + ' ' + s.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.DisciplinaryStatusLogID) AS ID,  
   l.[Date] AS StartDate,  
   l.[Date] AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffDisciplinaryStatus_Log l  
  left join Staff s  
   on l.UserID = s.StaffID  
  left join lookup lkp1  
   on l.StatusID=lkp1.LookupID  
  left join lookup lkp2  
   on l.OldStatusID=lkp2.LookupID
  left join lookup dbd1  
   on l.DisciplinaryBoardFromID=dbd1.LookupID  
  left join lookup dbd2  
   on l.DisciplinaryBoardToID=dbd2.LookupID
  Where l.StaffDisciplinaryID = @StaffDisciplinaryID  
  
  UNION ALL --Opportunity status log  
  
  select  
   CONVERT(varchar, l.LogID) + '##StatusLog' AS [key],  
   l.UserID,  
   opp.entityID as EntityID,  
   E.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.LogID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from OppertunityStatusLog l  
  LEFT JOIN dbo.Opportunities  opp  
   on l.oppertunityID = opp.OpportunityID  
  left join Entity  E  
   ON opp.EntityID = E.EntityID  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  left join lookup lkp1  
   on l.StatusID=lkp1.LookupID  
  left join lookup lkp2  
   on l.OldStatusID=lkp2.LookupID  
  Where l.oppertunityID=@OpportunityID  
  
  UNION ALL --Machine status log  
  
  select  
   CONVERT(varchar, l.MachineID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   s.StaffID as CreatedBy,  
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Description,  
   '' AS Subject,  
   l.[Date] as DateCreated,  
   l.[Date] as Expr4,    
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Expr6,  
   null as DivID,  
   s.Firstname + ' ' + s.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.MachineID) AS ID,  
   l.[Date] AS StartDate,  
   l.[Date] AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from MachineStatus_Log l  
  left join Staff s  
   on l.UserID = s.StaffID  
  left join lookup lkp1  
   on l.StatusID=lkp1.LookupID  
  left join lookup lkp2  
   on l.OldStatusID=lkp2.LookupID  
  Where l.MachineID=@MachineID  

  UNION ALL --Staff Booking status log  
  
  select  
   CONVERT(varchar, l.StaffCalendarID) + '##StatusLog' AS [key],  
   u.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Description,  
   '' AS Subject,  
   l.[Date] as DateCreated,  
   l.[Date] as Expr4,    
   isnull(lkp2.Value,'-') + ' => ' + lkp1.Value AS Expr6,  
   null as DivID,  
   s.Firstname + ' ' + s.Surname AS  Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.StaffCalendarID) AS ID,  
   l.[Date] AS StartDate,  
   l.[Date] AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Reason as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffBookingStatus_Log l  
    left join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  left join lookup lkp1  
   on l.NewStatusID=lkp1.LookupID  
  left join lookup lkp2  
   on l.OldStatusID=lkp2.LookupID  
  Where l.StaffCalendarID=@StaffCalendarID  

  UNION ALL --STAFF BOOKING CREATED BY LOG-- (2)  
  
  select  
   CONVERT(varchar, l.AssignToLogID) + '##CreatedByLog' AS [key],  
   l.ChangedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'CreatedByLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   (CASE WHEN oa.UserID is null THEN '-' ELSE ISNULL(oa.Firstname,'') + ' ' +ISNULL(oa.Surname,'') END) + ' => ' + (CASE WHEN na.UserID is null THEN '-' ELSE ISNULL(na.Firstname,'') + ' ' +ISNULL(na.Surname,'') END) AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   (CASE WHEN oa.UserID is null THEN '-' ELSE ISNULL(oa.Firstname,'') + ' ' +ISNULL(oa.Surname,'') END) + ' => ' + (CASE WHEN na.UserID is null THEN '-' ELSE ISNULL(na.Firstname,'') + ' ' +ISNULL(na.Surname,'') END) AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   l.ChangedBy as AssignedTo,  
   0 AS Perc, CONVERT(int, l.AssignToLogID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   l.Reason as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from assignto_logs l  
  Left Join Users u  
   on l.ChangedBy = u.UserID  
  left join Users oa  
   on l.OldAssignToID = oa.UserID  
  left join Users na  
   on l.NewAssignToID = na.UserID
  WHERE l.DocID = @StaffCalendarID  
   and l.Module = 'StaffBooking'  
  
  UNION ALL --JOB STATUS LOG--  
  
  select  
   CONVERT(varchar, l.MachineDetailLogID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   l.[Type] AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   s.StaffID as CreatedBy,  
   isnull(  
   (CASE  
   WHEN l.[Type]='DateReceived' OR l.[Type]='DateCollected' THEN l.OldValue  
   WHEN l.[Type]='CurrentUser' OR l.[Type]='StaffMember'  
   THEN  
   (select ss.FirstName+' '+ss.Surname  
   from  Staff ss  
   where ss.StaffID = l.OldValue)  
   ELSE ''  
   END)  
   ,'-') + (CASE WHEN l.[Type] != 'AddStock' AND l.[Type] !='DeleteStock' THEN ' => ' ELSE '' END) +  
   (CASE  
   WHEN l.[Type]='DateReceived' OR l.[Type]='DateCollected' THEN l.NewValue  
   WHEN l.[Type]='CurrentUser' OR l.[Type]='StaffMember'  
   THEN  
   (select ss.FirstName+' '+ss.Surname  
   from  Staff ss  
   where ss.StaffID = l.NewValue)  
   ELSE l.NewValue  
   END)  
   AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.OldValue,'-') + ' => ' + l.NewValue AS Expr6,  
   null as DivID,  
   s.FirstName + ' ' + s.Surname AS  Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.MachineDetailLogID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from MachineDetailLog l  
  left join Staff s  
   on l.UserID = s.StaffID  
  WHERE l.MachineID = @MachineID  
  
  UNION ALL --REGISTRATION DATE LOG--  
  
  select  
   CONVERT(varchar, r.ID) + '##RegistrationLog' AS [key],  
   r.CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'Registration' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   '' AS Description,  
   '' AS Subject,  
   r.CreatedDate as DateCreated,  
   r.CreatedDate as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, r.ID) AS ID,  
   r.CreatedDate AS StartDate,  
   r.CreatedDate AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Register r  
  LEFt JOIn StaffDetails sd  
   on (r.ID = sd.CreatedBy)  
  Left Join Users u  
   on r.CreatedBy = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE sd.StaffDetailsID = @StaffDetailID  
  
  UNION ALL --REGISTRATION DATE LOG--  
  
  select  
   CONVERT(varchar, sd.StaffDisciplinaryID) + '##DisciplinaryLog' AS [key],  
   sd.CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'Disciplinary' AS Expr1,  
   dt.Value as Looup,
   '' AS SubSubType,
   ur.UserID as CreatedBy,  
   sd.CaseDescription AS Description,  
   '' AS Subject,  
   sd.CreatedDate as DateCreated,  
   sd.CreatedDate as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, sd.StaffDisciplinaryID) AS ID,  
   sd.CreatedDate AS StartDate,  
   sd.CreatedDate AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffDisciplinary sd  
  LEFt JOIn Users ur  
   on (ur.StaffID= sd.StaffID)  
  left join Lookup ds  
   on (sd.DisciplinaryStatusID=ds.LookupID)
   left join Lookup dt  
   on (sd.DisciplinaryTypeID=dt.LookupID)
  WHERE sd.StaffID = @StaffID  
  
  UNION ALL --CONTINUAL PERFORMANCE LOG--  
  
  select  
   CONVERT(varchar, scp.ContinualPerformanceID) + '##ContinualPerformanceLog' AS [key],  
   scp.AddedBy as CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'ContinualPerformance' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   u.UserID as AssignedTo,  
   scp.Description AS Description,  
   '' AS Subject,  
   scp.DateAdded as DateCreated,  
   scp.DateAdded as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   s.Firstname + ' ' + s.Surname AS  Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, scp.ContinualPerformanceID) AS ID,  
   scp.DateAdded AS StartDate,  
   scp.DateAdded AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffContinualPerformance scp  
  LEFt JOIn Staff s  
   on (s.StaffID= scp.AddedBy)  
  LEFt JOIn Users u  
   on (s.StaffID= u.StaffID)  
  left join Lookup ds  
   on (scp.Type=ds.LookupID)  
  WHERE scp.StaffID = @StaffID  
  
  UNION ALL --Staff Termination Log--  
  
  select  
   CONVERT(varchar, s.StaffID) + '##StaffTermination' AS [key],  
   s.StaffID as CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StaffTermination' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   u.UserID as AssignedTo,  
   'Staff Terminated' AS Description,  
   '' AS Subject,  
   s.TerminationDate as DateCreated,  
   s.TerminationDate as Expr4,  
   '' AS Expr6,  
   null as DivID,  
   s.Firstname + ' ' + s.Surname AS  Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, s.StaffID) AS ID,  
   s.TerminationDate AS StartDate,  
   s.TerminationDate AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from Staff s  
  LEFt JOIn Users u  
   on (s.StaffID= u.StaffID)  
  WHERE s.StaffID = @StaffID  
   and s.TerminationDate is not null  
  
  UNION ALL --Staff Dates Log--  
  
  select  
   CONVERT(varchar, s.StaffID) + '##StaffDate' AS [key],  
   s.StaffID as CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StaffDate' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   u.UserID as AssignedTo,  
   CONVERT(varchar,s.Date,103) AS Description,  
   '' AS Subject,  
   s.DateAdded as DateCreated,  
   s.DateAdded as Expr4,  
   '' AS Expr6,  
   null as DivID,  
   u.Firstname + ' ' + u.Surname AS  Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, s.StaffID) AS ID,  
   s.Date AS StartDate,  
   s.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffDates s  
  LEFt JOIn Users u  
   on (s.AddedBy= u.UserID)  
  WHERE s.StaffID = @StaffID  
  
  UNION ALL --Common Audit Log--  
  
  select  
   CONVERT(varchar, s.TableID) + '##CommonAuditLog' AS [key],  
   u.StaffID as CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'AuditLog' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   u.UserID as AssignedTo,  
   isnull(s.FieldName,'')+' : '+isnull(s.OLDValue,'')+' => '+isnull(s.NewValue,'') AS Description,  
   '' AS Subject,  
   s.UpdatedDate as DateCreated,  
   s.UpdatedDate as Expr4,  
   '' AS Expr6,  
   null as DivID,  
   u.FirstName + ' ' + u.Surname AS Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, s.CommonAuditLogID) AS ID,  
   s.UpdatedDate AS StartDate,  
   s.UpdatedDate AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from CommonAuditLog s  
  LEFt JOIn Users u  
   on s.UpdatedBy= u.UserID  
  WHERE s.TYPE ='Staff'  
   and s.TableID = @StaffID  
  
  UNION ALL --Staff Calendar Appointment Log--  
  
  select  
   CONVERT(varchar, s.StaffID) + '##StaffCalendarAppointment' AS [key],  
   s.StaffID as CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'StaffCalendarAppointment' AS Expr1,  
   '' as Looup,
   '' AS SubSubType,
   u.UserID as AssignedTo,  
   l.Value+'-'+s.Description AS Description,  
   '' AS Subject,  
   s.StartDate as DateCreated,  
   s.StartDate as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   u.FirstName + ' ' + u.Surname AS Created_By,  
   u.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, s.StaffID) AS ID,  
   s.StartDate AS StartDate,  
   s.EndDate AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from StaffCalendar s  
  LEFt JOIn Users u  
   on s.StaffID= u.StaffID  
  LEFt JOIn Lookup l  
   on s.StaffCalendarTypeID= l.LookupID  
  WHERE s.StaffID = @StaffID  
  
  UNION ALL --OTP MESSAGE LOG--  
  
  select  
   CONVERT(varchar, sd.OTPID) + '##OTPMessageLog' AS [key],  
   sd.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'OTPMessages' AS Expr1,  
   sd.CellNumber as Looup,
   d.DocumentName AS SubSubType,
   ur.UserID as CreatedBy,  
   sd.OTPMessage AS Description,  
   '' AS Subject,  
   sd.DateValidated as DateCreated,  
   sd.DateValidated as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   ur.Firstname + ' ' + ur.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, sd.OTPID) AS ID,  
   sd.DateValidated AS StartDate,  
   sd.DateValidated AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from OTP_Messages sd  
  JOIN Documents d  
   on sd.TempID = d.DocumentID  
  LEFt JOIn Users ur  
   on (ur.StaffID= sd.DocID)  
  WHERE sd.DocID = @StaffID  
   AND sd.Status = 'Validated'  
  
  UNION ALL --ONBOARD VALIDATION DATE LOG--  
  
  select  
   CONVERT(varchar, ov.OnboardValidationID) + '##OnboardValidationLog' AS [key],  
   sd.CreatedBy,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   'OnboardValidation' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   ov.ValidationMessage AS Description,  
   ov.Validation AS Subject,  
   ov.ValidationDatetime as DateCreated,  
   ov.ValidationDatetime as Expr4,    
   '' AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS  Created_By,  
   null as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, ov.OnboardValidationID) AS ID,  
   ov.ValidationDatetime AS StartDate,  
   ov.ValidationDatetime AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from OnboardValidation ov  
  LEFt JOIn StaffDetails sd  
   on ov.StaffDetailID = sd.StaffDetailsID  
  Left Join Users u  
   on sd.CreatedBy = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE sd.StaffDetailsID = @StaffDetailID  
  
  UNION ALL --Fleet STATUS LOG--  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
   Case when l.StatusType = 'FleetStatus' then 'FleetStatusLog' when l.StatusType = 'ODOHourNewLine' then 'ODOHourNewLineLog' end AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   Case when l.StatusType = 'FleetStatus' then isnull(l.sStatus,'-') +' => ' + l.CurrentStatus when l.StatusType = 'ODOHourNewLine' then l.CurrentStatus end AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.sStatus,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from FleetStatus_Log l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.fleetID = @fleetID  
  
  UNION ALL --Quote STATUS LOG--  
  
  select  
   CONVERT(varchar, l.COST_ESTIMATE_STATUS_LOG_ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
      'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.OldDocStatus,'-') +' => ' + l.NewDocStatus AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   isnull(l.OldDocStatus,'-') + ' => ' + l.NewDocStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.COST_ESTIMATE_STATUS_LOG_ID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from COST_ESTIMATE_STATUS_LOG l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.DocID = @QuoteID

  UNION ALL --INVOICE STATUS LOG--  
  
  select  
   CONVERT(varchar, l.DEBTOR_STATUS_LOG_ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
      'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.OldDocStatus,'-') +' => ' + l.NewDocStatus AS Description,  
   '' AS Subject,  
   l.DateChanged as DateCreated,  
   l.DateChanged as Expr4,    
   isnull(l.OldDocStatus,'-') + ' => ' + l.NewDocStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.DEBTOR_STATUS_LOG_ID) AS ID,  
   l.DateChanged AS StartDate,  
   l.DateChanged AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from DEBTOR_STATUS_LOG l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.DocID = @InvoiceID
  
  UNION ALL --Leave STATUS LOG--  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   null as EntityID,  
   '' as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
      'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.Status,'-') +' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.Status,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from LeaveStatus_Log l  
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.Type ='Status' and l.LeaveID = @LeaveID

    UNION ALL --Claim STATUS LOG--  
  
  select  
   CONVERT(varchar, l.ID) + '##StatusLog' AS [key],  
   l.UserID,  
   l.EntityID as EntityID,  
   et.Company as Company,  
   null as EntityContactID,  
   '' AS EntityContactIDStr,  
      'StatusLog' AS Expr1,  
   null as Looup,
   '' AS SubSubType,
   u.UserID as CreatedBy,  
   isnull(l.Status,'-') +' => ' + l.CurrentStatus AS Description,  
   '' AS Subject,  
   l.Date as DateCreated,  
   l.Date as Expr4,    
   isnull(l.Status,'-') + ' => ' + l.CurrentStatus AS Expr6,  
   null as DivID,  
   U.FirstName + ' ' + U.Surname AS Created_By,  
   l.UserID as AssignedTo,  
   0 AS Perc,  
   CONVERT(int, l.ID) AS ID,  
   l.Date AS StartDate,  
   l.Date AS EndDate,  
   '' as LeadName,  
   '' as DealName,  
   '' as Location,  
   '' as Comments,
   '' as ModifiedBy,
   '' as ModuleDetails,
'' as ResolutionMethod
  from ClaimStatus_Log l  
  Left Join Entity et  
   on l.EntityID = et.EntityID
  Left Join Users u  
   on l.UserID = u.UserID  
  left join Staff s  
   on u.StaffID = s.StaffID  
  WHERE l.Type ='Status' and l.DocID = (case when @StockTransferID is null then @ClaimID else @StockTransferID end)
) AS A_1  
LEFT JOIN Lookup LD  
  ON A_1.DivID = LD.LookupID  
LEFT JOIN (SELECT UserID, ISNULL(u.FirstName, '') + ' ' + ISNULL(u.Surname, '') AS Assignee,u.Firstname, u.Surname,u.StaffID, s.JobDepartment, s.StaffPicture FROM Users u JOIN Staff s on  u.StaffID = s.StaffID) U_1  
  ON A_1.AssignedTo = U_1.UserID  
WHERE  
  (@Filter IS NULL OR @Filter = 0 OR A_1.StartDate >= DATEADD(day, -@Filter, GetDate()))  
  AND (@Type IS NULL OR A_1.[Type] = @Type)  
  AND (@FromDate IS NULL OR CAST(A_1.StartDate as DATE) >= CAST(@FromDate as Date))  
  AND (@ToDate IS NULL OR CAST(A_1.EndDate AS DATE) <= CAST(@ToDate as Date))
  AND (isnull(@Search,'')='' OR ((A_1.AssignedTo like '%'+@Search+'%') OR (A_1.Company like '%'+@Search+'%')
      OR (A_1.EntityContactIDStr like '%'+@Search+'%') OR (A_1.CreatedBy like '%'+@Search+'%') OR (A_1.DealName like '%'+@Search+'%')
  OR (A_1.Description like '%'+@Search+'%') OR (LD.Value like '%'+@Search+'%') OR (A_1.LeadName like '%'+@Search+'%')
      OR (A_1.Subject like '%'+@Search+'%') OR (A_1.Type like '%'+@Search+'%') OR (A_1.SubType like '%'+@Search+'%')
  OR (A_1.SubSubType like '%'+@Search+'%')))
) AS OuterQ  
Order by OuterQ.DateCreated Desc
OFFSET @Start ROWS FETCH NEXT @Length ROWS ONLY
GO