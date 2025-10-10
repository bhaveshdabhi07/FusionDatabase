SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Process_Flow_Trigger] (@TriggerArea varchar(500), @TriggerID bigint, @TriggerField varchar(500), @TriggerValue varchar(4000),  @TriggerUserID int)
AS


--Created by		:      Hal Fynn
--Created date      :      2019/04/12 13:10
--Modified by		:      Dylan Auton
--Last modified     :      2025/04/25
--Comment			:	   Added handling for Inactive Process Flow Templates

/*
--SP Test Params
DECLARE @TriggerArea as varchar(500) = 'Ticket'
DECLARE @TriggerID as bigint = 94
DECLARE @TriggerField as varchar(500) = 'Status'
DECLARE @TriggerValue as varchar(4000) = 'New'
DECLARE @TriggerUserID as int =1
*/


set nocount on

DECLARE @DocPath as varchar(8000)
SET @DocPath = (SELECT top 1 custValue   FROM crmSetup where [Description] = 'AccPrint' AND Variable = 'StoreDocumentPath')

DECLARE @Trigger as TABLE
(
[ID] bigint identity(1,1),
[TriggerArea] varchar(500),
[TriggerID] bigint,
[TriggerField] varchar(500),
[TriggerValue] varchar(4000),
[TriggerUserID] int,
[DivisionID] int,
[ClientID] bigint,
[ClientEntityContactID] bigint,
[SupplierID] bigint,
[SupplierEntityContactID] bigint,
[AssigneeUserID] bigint,
[ManagerUserID] bigint,
[ClientManagerUserID] bigint,
[FormName]  varchar(1000),
[DocNo] bigint,
[DocType] varchar(4000),
[DocStatus] varchar(1000),
[DocNotes] varchar (4000),
[Address] varchar (8000),
[RequiresDelivery] bit,
[DeliveryAddress] varchar (8000),
[City] varchar (1000),
[Region] varchar (1000),
[Country] Varchar (1000),
[PostalCode] varchar (1000),
[Memo] varchar (4000)
)

/*************************************************************************************************************************************************************************
--Populate a Temp table based on triggering form's module:
*************************************************************************************************************************************************************************/

--TICKET
IF lower(@TriggerArea) = 'ticket' 
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address] , [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode] )
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	T.DivID  ,T.EntityID, TEC.EntityContactID, T.SupplierID, TSEC.TicketSupplierContactID,
	T.UserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID], 
	'frmLogTicketnew' as [FormName], T.ticketID, LS.Value as [Status], LT.Value as [Type], T.Reference, A.[Address],
	1 as [RequiresDelivery],  A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Tickets T
	LEFT JOIN (SELECT * FROM TicketContacts) TEC
		ON T.ticketID = TEC.TicketID 
	LEFT JOIN (SELECT * FROM TicketSupplierContacts) TSEC
		ON T.ticketID = TSEC.TicketID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON T.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LS 
		ON T.tStatus = LS.LookupID 
	LEFT JOIN Lookup LT 
		ON T.TicketType = LT.LookupID 
	LEFT JOIN (SELECT Max(TicketAddressID ) as [TicketAddressID], ticketID  FROM TicketAddress GROUP BY ticketID) TTA
		ON T.ticketID = TTa.TicketID 
	LEFT JOIN (SELECT [TicketAddressID], isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'') as [Address],
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code  
				FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%'
				) A
		ON A.[TicketAddressID] = TTA.[TicketAddressID]
	WHERE T.TicketID = @TriggerID 
END

--Appointments
IF lower(@TriggerArea) = 'appointment' 
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	UA.DefaultdivisionID ,App.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	App.ForUserID , null  as [ManagerUserID], U.UserID as [ClientManagerUserID], 
	'frmapptdetails' as [FormName], App.AppointmentID as [DocNo], 
	CASE WHEN isnull(App.NotHeld,0) = 1 THEN 'Not Held' ELSE ( CASE WHEN isnull(App.Held,0) = 1 THEN 'Held' ELSE 'Pending' END)  END   as [Status], 
	null as [Type], App.[Subject] , isnull(App.[Location], A.[Address]) as [Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code 
	FROM Appointment App
	LEFT JOIN (SELECT * FROM AppointmentContacts  ) EC
		ON App.AppointmentID   = EC.ApptID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON App.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
		ON App.ForUserID = UA.UserID
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE App.AppointmentID  = @TriggerID 
END



--TASK
IF lower(@TriggerArea) = 'task'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode] )
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	TR.DivID, E.EntityID, TR.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	TR.UserID, null as [ManagerUserID], U.UserID as [ClientManagerUserID],
	'frmTaskDetails',TR.TaskReminderID, CASE WHEN Isnull(TR.PercentageID ,0) = 100 THEN 'Completed' ELSE 'Open' END  as [Status] , LT.Value as [Type], TR.TaskName, A.[Address] ,
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM TaskReminder TR
	LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
		ON TR.EntityContactID = EC.EntityContactID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON EC.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LT
		ON TR.TaskTypeID = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE TR.TaskReminderID = @TriggerID 
END


IF lower(@TriggerArea) = 'action' 
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],
[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	A.DivID, E.EntityID, A.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	A.UserID as [AssigneeID], null as [ManagerUserId],  null as [ClientManagerUserID],
	'frmActivityDetails',A.ActivityID, LTO.Value as [Status], LT.Value as [Type], A.OutcomeDetails [DocNotes]  
	FROM Activity A	
	LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
		ON A.EntityContactID = EC.EntityContactID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON EC.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LT
		ON A.ActivityTypeID = LT.LookupID	
	LEFT JOIN Lookup LTO ON 
		A.ActivityOutcomeID = LT.LookupID
	WHERE A.ActivityID = @TriggerID 


	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],
[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	A.DivID, E.EntityID, A.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	null as [AssigneeID],  null as ManagerUserId, un.UserID as [ClientManagerUserID],
	'frmActivityDetails',A.ActivityID, LTO.value as [Status], LT.Value as [Type], A.OutcomeDetails [DocNotes]  
	FROM Activity A	
	LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
		ON A.EntityContactID = EC.EntityContactID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON EC.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LT
		ON A.ActivityTypeID = LT.LookupID
	LEFT JOIN Lookup LTO ON 
		A.ActivityOutcomeID = LT.LookupID
	OUTER APPLY STRING_SPLIT(A.NotifyUserIDs, ',') AS split_ids
		LEFT JOIN Users un ON un.UserID = TRY_CAST(split_ids.value AS INT)
	WHERE A.ActivityID = @TriggerID AND split_ids.value is not null
END



--SUB TASK
IF lower(@TriggerArea) = 'sub task'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	TR.DivID, E.EntityID, TR.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	A.AssignedTo as [AssigneeID], TR.OwnerID as [ManagerUserID], U.UserID as [ClientManagerUserID],
	'frmActionDetails',A.Actionid,  CASE WHEN Isnull(A.PercentageID ,0) = 100 THEN 'Completed' ELSE 'Open' END  as [Status], LT.Value as [Type], A.SubTaskName, AD.[Address],
	0 as [RequiresDelivery], AD.[DeliveryAddress], AD.City, AD.Region, AD.Country, AD.Code
	FROM Actions A
	LEFT JOIN (SELECT TaskReminderID, EntityContactID, OwnerID, DivID FROM TaskReminder ) TR
		ON A.taskreminderid = TR.TaskReminderID 
	LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
		ON TR.EntityContactID = EC.EntityContactID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON EC.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN Lookup LT
		ON A.bittypeID = LT.LookupID
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) AD
		ON  EA.EntityAddressID = AD.EntityAddressID 
	WHERE A.ActionID = @TriggerID 
END

--CLIENT ACTIVITY LIST (TASK LIST)
IF lower(@TriggerArea) = 'task list'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	P.DivID, P.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	CAL.OwnerID , CAL.IssuedByID as [ManagerUserID], USR.UserID as [ClientManagerUserID],
	'frmClientActivityListDetails',CAL.ClientActivityListID , LS.Value as [Status], LT.Value as [Type], CAL.GeneralDescription , A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM ClientActivityList  CAL
	LEFT JOIN (SELECT ProjectID, DivID, EntityID  FROM Projects) P
		ON CAL.ProjectID = P.ProjectID 
	LEFT JOIN (SELECT EntityID, InvoiceTo , SalesconsID FROM Entity) E
		ON P.EntityID = E.EntityID 
	LEFT JOIN (SELECT StafFID, USerID FROM users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
		ON E.InvoiceTo = EC.EntityContactID 
	LEFT JOIN Lookup LT
		ON CAL.ActivityType  = LT.LookupID 
	LEFT JOIN Lookup LS
		ON CAL.StatusID  = LS.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE CAL.ClientActivityListID  = @TriggerID 
END



--LEAD
IF lower(@TriggerArea) = 'lead'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	LD.SalesConsID as [AssigneeID], null  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],
	'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.[Description], A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM LeadDetails LD
	LEFT JOIN Lookup LS
		ON LD.StatusID = LS.LookupID 
	LEFT JOIN Lookup LT
		ON LD.EntityTypeID = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON LD.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE LD.LeadID  = @TriggerID 
	AND isnull(isDeal,0) = 0
END

--DEAL
IF lower(@TriggerArea) = 'deal'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],
	LD.SalesConsID as [AssigneeID], null  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],
	'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.[Description] , A.[Address] ,
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM LeadDetails LD
	LEFT JOIN Lookup LS
		ON LD.StatusID = LS.LookupID 
	LEFT JOIN Lookup LT
		ON LD.EntityTypeID = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON LD.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE LD.LeadID  = @TriggerID 
	AND isnull(isDeal,0) = 1
END

--OPPORTUNITY 
IF lower(@TriggerArea) = 'opportunity'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	O.DivisionID, O.EntityID, null as [EntityContactID], null as [SupplierID], null as [SupplierContactID],
	O.SalesConsID as [AssigneeID], null   as [ManagerUserID], USR.UserID as [ClientManagerUserID],
	'frmOpportunitiesDetails', O.OpportunityID , LS.Value as [Status], LT.Value as [Type], O.Notes, A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Opportunities O
	LEFT JOIN (SELECT EntityID, SalesConsID, InvoiceTo, EntityTypeID  FROM Entity) E
		ON O.entityID = E.EntityID 
	LEFT JOIN (SELECT StafFID, USerID FROM users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN Lookup LS
		ON O.StatusID = LS.LookupID 
	LEFT JOIN Lookup LT
		ON E.EntityTypeID = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON O.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE O.OpportunityID   = @TriggerID 
END


--JOB
IF lower(@TriggerArea) = 'job'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	P.DivID, P.EntityID, PEC.EntityContactID, P.SupplierID as [SupplierID], null as [SupplierContactID],
	UJT.UserID  as [AssigneeID], UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
	'frmJobDetails', P.ProjectID  , LS.Value as [Status], LT.Value as [Type], P.ProjectName, A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Projects P 
	LEFT JOIN (SELECT * FROM ProjContacts ) PEC
		ON P.ProjectID = PEC.ProjectID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
		ON P.SalesRepID = USR.StaffID 
	LEFT JOIN (SELECT * FROM JobTechnician where IsTechnician=1) JT
		ON P.ProjectID = JT.ProjectID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UJT
		ON JT.StaffID = UJT.StaffID
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
		ON UPM.StaffID = P.ProjectManagerID 
	LEFT JOIN Lookup LS
		ON P.ProjectStateID  = LS.LookupID 
	LEFT JOIN Lookup LT
		ON P.ProjectTypeID  = LT.LookupID 
	LEFT JOIN (SELECT ProjectID, MAx(JobAddressID) as [JobAddressID] FROM JobAddress  Group By ProjectID ) EA
		ON P.ProjectID = EA.ProjectID 
	LEFT JOIN (SELECT JobAddressID ,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM JobAddress  ) A
		ON  EA.JobAddressID = A.JobAddressID 
	WHERE P.ProjectID   = @TriggerID 
	AND isnull(isJob,0) = 1
END
 

--PROJECT
IF lower(@TriggerArea) = 'project'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	P.DivID, P.EntityID, P.EntityContactID, P.SupplierID as [SupplierID], null as [SupplierContactID],
	UPM.UserID  as [AssigneeID], UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
	'frmProjectDetailsNew', P.ProjectID  , PS.ProjectState  as [Status], LT.Value as [Type], P.ProjectName, A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Projects P 
	LEFT JOIN (SELECT * FROM ProjectManagers ) PM
		ON P.ProjectID = PM.ProjectID
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
		ON UPM.StaffID = PM.StaffID
	LEFT JOIN (SELECT EntityID, salesConsID FROM Entity) E
		ON P.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT * FROM ProjectState)  PS
		ON P.ProjectStateID  = PS.ProjectStateID 
	LEFT JOIN Lookup LT
		ON P.ProjectTypeID  = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON P.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE P.ProjectID   = @TriggerID 
	AND isnull(isJob,0) = 0
END

--MODULE
IF lower(@TriggerArea) = 'module'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	P.DivID, P.EntityID, P.EntityContactID, P.SupplierID as [SupplierID], null as [SupplierContactID],
	UMA.UserID  as [AssigneeID], UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
	'frmModuleDetails', M.ModuleID  , LS.Value   as [Status], LT.Value as [Type], M.ModuleName, A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Modules M
	LEFT JOIN (SELECT * FROM ModuleAssignees ) MA
		ON M.ModuleID = MA.ModuleID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UMA
		ON MA.StaffID = UMA.StaffID 
	LEFT JOIN (SELECT ProjectID, DivID, EntityID, EntityContactID, SupplierID FROM Projects) P
		ON M.ProjectID = P.ProjectID 
	LEFT JOIN (SELECT * FROM ProjectManagers ) PM
		ON P.ProjectID = PM.ProjectID
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
		ON UPM.StaffID = PM.StaffID
	LEFT JOIN (SELECT EntityID, salesConsID FROM Entity) E
		ON P.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT * FROM Lookup)  LS
		ON M.[Status] = LS.LookupID
	LEFT JOIN Lookup LT
		ON M.TimesheetReportCatID  = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON P.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE M.ModuleID    = @TriggerID 
END


--CLIENT
IF lower(@TriggerArea) = 'client'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	ED.DivisionID, E.EntityID, E.InvoiceTo, E.AccountSupplierID as [SupplierID], null as [SupplierContactID],
	USR.UserID  as [AssigneeID], null  as [ManagerUserID], USR.UserID  as [ClientManagerUserID],
	'frmEntityDetails', E.EntityID, LS.Value as [Status], LT.Value as [Type], E.Company as [Notes], A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Entity E
	LEFT JOIN (SELECT Max(DivisionID) as [DivisionID], EntityID FROM EntityDivision GROUP BY EntityID ) ED
		ON E.EntityID = ED.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN Lookup LS
		ON E.AccStatID = LS.LookupID 
	LEFT JOIN Lookup LT
		ON E.EntityTypeID  = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE E.EntityID  = @TriggerID 
	AND isnull(isSupplier,0) = 0
END

--SUPPLIER
IF lower(@TriggerArea) = 'supplier'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	ED.DivisionID, E.EntityID, E.InvoiceTo, E.AccountSupplierID as [SupplierID], null as [SupplierContactID],
	USR.UserID  as [AssigneeID], null  as [ManagerUserID], USR.UserID  as [ClientManagerUserID],
	'frmSupplierDetails', E.EntityID, LS.Value as [Status], LT.Value as [Type], E.Company as [Notes], A.[Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM Entity E
	LEFT JOIN (SELECT Max(DivisionID) as [DivisionID], EntityID FROM EntityDivision GROUP BY EntityID ) ED
		ON E.EntityID = ED.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN Lookup LS
		ON E.AccStatID = LS.LookupID 
	LEFT JOIN Lookup LT
		ON E.EntityTypeID  = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE E.EntityID  = @TriggerID 
	AND isnull(isSupplier,0) = 1
END

--STAFF
IF lower(@TriggerArea) = 'staff'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	S.Departmentid, null as [ClientID], null as [ContactID],null as [SupplierID], null as [SupplierContactID],
	U.UserID as [AssigneeID],  null   as [ManagerUserID], null  as [ClientManagerUserID],
	'frmStaffDetails', S.StaffID, CASE WHEN Isnull(S.isActive,0) = 1 THEN 'Active' ELSE 'Terminated' END as [Status], CASE WHEN isnull(isContract,0) = 1 Then 'Contractor' ELSE 'Permanent' END as [Type], S.FullName  as [Notes], 
	(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + CityID,'') + isnull(', ' + StateID,'')) as [Address],
	0 as [RequiresDelivery], A.DeliveryAddress , isnull(  A.City,''), isnull(A.Region,''), A.Country  , A.Code 
	FROM Staff S 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON S.StaffID = U.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, MAx(StaffAddressID) as [StaffAddressID] FROM StaffAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By StaffID ) EA
		ON S.StaffID = EA.StaffID  
	LEFT JOIN (SELECT StaffAddressID,[StaffID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM StaffAddress ) A
		ON  EA.StaffAddressID = A.StaffAddressID 
	WHERE S.StaffID = @TriggerID 
	SELECT *  FROM Staff
END

--LEAVE
IF lower(@TriggerArea) = 'leave'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	L.DivID, null as [ClientID], null as [ContactID],null as [SupplierID], null as [SupplierContactID],
	U.StaffID as [AssigneeID],  UM.UserID   as [ManagerUserID], null  as [ClientManagerUserID],
	'frmLeaveRequest', L.LeaveID, 
	CASE WHEN ISNULL(L.IsRejected,0) =1 THEN 'Rejected' ELSE CASE WHEN isnull(L.isGranted,0) = 1 THEN 'Approved' ELSE 'Pending' END END  as [Status], 
	LT.LeaveType as [Type], convert(varchar,L.StartDate,103) + ' to ' + convert(varchar,L.EndDate,103)    as [Notes], S.[Address],
	0 as [RequiresDelivery], A.DeliveryAddress , isnull(  A.City,''), isnull(A.Region,''), A.Country  , A.Code 
	FROM Leave L
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON L.UserID  = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1, Appr2, Appr3, (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + CityID,'') + isnull(', ' + StateID ,'')) as [Address] FROM Staff) S
		ON L.UserID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT * FROM LeaveType) LT
		ON L.LeaveTypeID = LT.LeaveTypeID 
	LEFT JOIN (SELECT StaffID, MAx(StaffAddressID) as [StaffAddressID] FROM StaffAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By StaffID ) EA
		ON S.StaffID = EA.StaffID  
	LEFT JOIN (SELECT StaffAddressID,[StaffID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM StaffAddress ) A
		ON  EA.StaffAddressID = A.StaffAddressID 
	WHERE L.LeaveID  = @TriggerID 
END


--QUOTE
IF lower(@TriggerArea) = 'quote'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCostEstimateDetails', M.DocID , M.DocStatus as [Status], @TriggerArea  as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM COST_ESTIMATE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	WHERE M.DocID = @TriggerID 
END

--SALES ORDER
IF lower(@TriggerArea) = 'sales order'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],  null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccDebtorQuote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM DEBTOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	WHERE M.DocID = @TriggerID 
END

--INVOICE
IF lower(@TriggerArea) = 'invoice'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccDebtorInvoice', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM DEBTOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--CREDIT NOTE
IF lower(@TriggerArea) = 'credit note'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],  null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccDebtorCreditNote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM DEBTOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--PAYMENT RECEIPT
IF lower(@TriggerArea) = 'payment receipt'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],  null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccDebtorPayment', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes], 
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM DEBTOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--DISPATCH NOTE
IF lower(@TriggerArea) = 'dispatch note'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccDispatchStock', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes], 
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM DEBTOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--PURCHASE ORDER
IF lower(@TriggerArea) = 'purchase order'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCreditorOrder', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--Request for Quote
IF lower(@TriggerArea) = 'request for quote'
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCreditorOrder', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocType = 'Request For Quote' AND M.DocID = @TriggerID 
END

--SUPPLIER INVOICE
IF lower(@TriggerArea) = 'supplier invoice'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCreditorPurchaseOrder', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--SUPPLIER CREDIT NOTE
IF lower(@TriggerArea) = 'supplier credit note'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCreditorCreditNote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--SUPPLIER PAYMENT
IF lower(@TriggerArea) = 'supplier payment'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccCreditorPayment', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--GOODS RECEIVED NOTE
IF lower(@TriggerArea) = 'goods received note'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
	M.SalesRepID as [AssigneeID],   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccReceiptStock', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
	CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE  	isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
	M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code], M.[Memo]
	FROM CREDITOR_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) U
		ON M.SalesRepID = U.StaffID 
	LEFT JOIN (SELECT StaffID, Appr1,Appr2,Appr3 FROM Staff) S
		ON U.StaffID = S.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT [EntityID], max(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' GROUP BY EntityID) A
		ON E.EntityID = A.EntityID 
	WHERE M.DocID = @TriggerID 
END

--REQUISITION
IF lower(@TriggerArea) = 'requisition'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
	M.CreatedBy as [AssigneeID],   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccExpenditureRequisition', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes], M.[Memo]
	FROM EXPENDITURE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.ClientID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
		ON M.SupplierID = S.EntityID 
	WHERE M.DocID = @TriggerID 
END

--EXPENSE CLAIM
IF lower(@TriggerArea) = 'expense claim'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
	M.CreatedBy as [AssigneeID],   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccExpenditureClaim', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes], M.[Memo]
	FROM EXPENDITURE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.ClientID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
		ON M.SupplierID = S.EntityID 
	WHERE M.DocID = @TriggerID 
END

--PURCHASE
IF lower(@TriggerArea) = 'purchase'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
	M.CreatedBy as [AssigneeID],   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccExpenditurePurchase', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes], M.[Memo]
	FROM EXPENDITURE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.ClientID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
		ON M.SupplierID = S.EntityID 
	WHERE M.DocID = @TriggerID 
END

--STOCK DISBURSEMENT
IF lower(@TriggerArea) = 'stock disbursement'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
	M.CreatedBy as [AssigneeID],   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccExpenditureDisbursement', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes], M.[Memo]
	FROM EXPENDITURE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.ClientID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
		ON M.SupplierID = S.EntityID 
	WHERE M.DocID = @TriggerID 
END

--STOCK TRANSFER
IF lower(@TriggerArea) = 'stock transfer'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], M.[Memo])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
	M.CreatedBy as [AssigneeID],   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
	'frmAccExpenditureTransfer', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes], M.[Memo]
	FROM EXPENDITURE_MASTER M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
		ON M.ClientID = E.EntityID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
		ON M.SupplierID = S.EntityID 
	WHERE M.DocID = @TriggerID 
END

--MANUFACTURING
IF lower(@TriggerArea) = 'manufacturing'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	M.DivisionID , M.EntityID , E.InvoiceTo , null as [SupplierID], null as [SupplierContactID],
	USO.UserID  as [AssigneeID], UM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
	'frmAccManufactureDetails', M.ProjectID  , LS.Value as [Status], LT.Value as [Type], M.Notes
	FROM AccMANUFACTURE M
	LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity) E
		ON M.EntityID = E.EntityID 
	LEFT JOIN (SELECT * FROM EntityContact  ) EC
		ON E.InvoiceTo = EC.EntityContactID 
	LEFT JOIN (SELECT * FROM AccMANUFACTURE_PROCESS ) MP
		ON M.DocID = MP.DocID 
	LEFT JOIN (SELECT  * FROM AccMANUFACTURE_SCHEDULE  ) MS
		ON MS.StockManufTypeID = MP.StockManufTypeID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) USO
		ON MS.OperatorStaffID  = USO.StaffID 
	LEFT JOIN (SELECT StaffID, ManagerstaffID FROM Staff) SM
		ON MS.OperatorStaffID = SM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) UM
		ON SM.ManagerStaffID  = UM.StaffID 
	LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
		ON E.SalesConsID = USR.StaffID 
	LEFT JOIN Lookup LS
		ON M.OverallStatus   = LS.LookupID 
	LEFT JOIN Lookup LT
		ON M.ManufType  = LT.LookupID 
	WHERE M.DocID    = @TriggerID 
	
END


--Disciplinary
IF lower(@TriggerArea) = 'disciplinary'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	SD.DivID , NULL , NULL , null , null,
	U.UserID  as [AssigneeID], UM.UserID  as [ManagerUserID],  NULL as [ClientManagerUserID],
	'frmStaffDisciplinary', NULL, LS.Value as [Status], LT.Value as [Type], SD.CaseDescription
	FROM StaffDisciplinary SD
	LEFT JOIN USers U
		ON U.StaffID = SD.StaffID
	LEFT JOIN USers UM
		ON UM.StaffID = SD.investigatedBy
	LEFT JOIN Lookup LS
		ON LS.LookupID = SD.disciplinaryStatusID
	LEFT JOIN Lookup LT
		ON LT.LookupID = SD.DisciplinaryTypeID
	WHERE SD.StaffDisciplinaryID = @TriggerID 
END

--Onboarding
IF lower(@TriggerArea) = 'onboarding'  
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
	SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	O.DivID , NULL , NULL , null , null,
	O.StaffDetailID as [AssigneeID], UM.UserID  as [ManagerUserID],  NULL as [ClientManagerUserID],
	'frmStaffDisciplinary', NULL, LS.Value as [Status], LT.Value as [Type], NULL
	FROM Onboarding O
	LEFT JOIN USers UM
		ON UM.StaffID = O.InterviewerID
	LEFT JOIN Lookup LS
		ON LS.LookupID = O.StatusID
	LEFT JOIN Lookup LT
		ON LT.LookupID = O.InterviewTypeID 
	WHERE O.OnboardingID = @TriggerID 
END


/*************************************************************************************************************************************************************************
--Filter based on whether or not there is a matching Process Flow rule for the passed record (also get message templates at the same time:
*************************************************************************************************************************************************************************/
DECLARE @ProcessFlow as TABLE
(
ProcessFlowID int,
ID bigint,
[EmailMessageSubject] varchar(max),
[EmailMessageContent] varchar(max),
[EmailMessageBody] nvarchar(max),
[SMSTemplate]  varchar(max),
[ActionComments] varchar(max),
[ClientEmail] varchar(500),
[ClientCell] varchar(200),
[SupplierEmail] varchar(500),
[SupplierCell] varchar(200),
[AssigneeEmail] varchar(500),
[AssigneeCell] varchar(200),
[ManagerEmail] varchar(500),
[ManagerCell] varchar(200),
[ClientManagerEmail] varchar(500),
[ClientManagerCell] varchar(200),
[CreatorEmail] varchar(500),
[CreatorCell] varchar(200),
[AttachDocument] bit,
[AllwaysEmail] VARCHAR(1000)
)
INSERT INTO @ProcessFlow (ProcessFlowID, ID, [EmailMessageSubject],[EmailMessageContent], EmailMessageBody, SMSTemplate, ActionComments, AttachDocument ,AllwaysEmail)
SELECT PF.ProcessFlowID, T.ID, 
PF.EmailSubject, PF.EmailContent, HT.HtmlTemplate, CASE WHEN PF.SendSMS = 1 THEN  PF.SMSTemplate ELSE null END, 
CASE WHEN PF.SendAction = 1 THEN  PF.ActionComments  ELSE null END, 
isnull(PF.AttachDocument ,0),
ISNULL(PF.AllwaysEmail,'')
FROM @Trigger T
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON T.TriggerArea like PF.TriggerArea and T.TriggerField like PF.Triggerfield AND (PF.TriggerValue is null OR T.TriggerValue like PF.TriggerValue) AND (T.DivisionID = PF.DivisionID  OR IsNull(PF.DivisionID,0) = 0)
LEFT JOIN (SELECT * FROM Templates) HT
	ON PF.EmailTemplateID = HT.TemplateID AND isnull(PF.SendEmail,0) = 1
WHERE PF.ProcessFlowID is not null
AND ISNULL(PF.InActive,0) = 0

DELETE FROM @Trigger WHERE ID not in (SELECT ID FROM @ProcessFlow )

UPDATE @Trigger
SET ManagerUserID =  SMU.UserID 
FROM @Trigger T
LEFT JOIN (SELECT UserID, StaffID FROM Users) UU
	ON T.[AssigneeUserID] = UU.UserID 
LEFT JOIN (SELECT StaffID, ManagerStaffID FROM Staff) SM
	ON UU.StaffID = SM.StaffID 
LEFT JOIN (SELECT StaffID, UserID FROM Users) SMU
	ON SM.ManagerStaffID = SMU.StaffID 
WHERE T.ManagerUserID is null

/*************************************************************************************************************************************************************************
--Magically generate tag replacements for the SMS's and email's body and subject:
*************************************************************************************************************************************************************************/
--Content tag
UPDATE @ProcessFlow
SET [EmailMessageBody]= replace( [EmailMessageBody],'<%content%>', replace(isnull(EmailMessageContent,''), char(13), '<BR>'))


--Client tags
UPDATE @ProcessFlow
SET 
[ClientEmail] = isnull(EC.Email, E.Email),
[ClientCell] = EC.Cell,
[SupplierEmail] = isnull(SEC.Email, S.Email),
[SupplierCell] = SEC.Cell,
[AssigneeEmail] = UA.Email,
[AssigneeCell] = UA.Cell,
[ManagerEmail] = UM.Email,
[ManagerCell] = UM.Cell,
[ClientManagerEmail] = USR.Email,
[ClientManagerCell] =USR.Cell,
[CreatorEmail] = [USER].Email,
[CreatorCell] = [USER].Cell,
[EmailMessageBody]=
		replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace([EmailMessageBody]
			,'<%client%>', isnull(E.Company,'')
		)
			,'<%supplier%>', isnull(S.Company,'')
		)
			,'<%clientphone%>', isnull(E.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%clientemail%>', isnull(E.Email,'')
		)
			,'<%supplieremail%>', isnull(S.Email,'')
		)
			,'<%clientcontact%>', isnull(EC.ClientContact ,'')
		)
			,'<%suppliercontact%>', isnull(SEC.SupplierContact ,'')
		)
			,'<%assignee%>', isnull(UA.[User]  ,'')
		)
			,'<%assigneeemail%>', isnull(UA.[Email]  ,'')
		)
			,'<%assigneecell%>', isnull(UA.[Cell]  ,'')
		)
			,'<%manager%>', isnull(UM.[User]  ,'')
		)
			,'<%manageremail%>', isnull(UM.[Email]  ,'')
		)
			,'<%managercell%>', isnull(UM.[Cell]  ,'')
		)
			,'<%clientmanager%>', isnull(USR.[User]  ,'')
		)
			,'<%clientmanageremail%>', isnull(USR.[Email]  ,'')
		)
			,'<%clientmanagercell%>', isnull(USR.[Cell]  ,'')
		)
			,'<%date%>', convert(varchar,getdate(),103)
		)
			,'<%subject%>', @TriggerArea + ' ' + @TriggerField  +  ' has been set to ' + @TriggerValue 
		)
			,'<%docno%>', isnull(T.DocNo,'')
		)
			,'<%status%>', isnull(T.DocStatus,'')
		)
			,'<%type%>', isnull(T.DocType,'')
		)
			,'<%notes%>', isnull(T.DocNotes,'')
		)
			,'<%address%>', isnull(T.[Address],'')
		)
			,'<%lastnote%>', isnull(LN.[LastNote],'')
		)
			,'<%lastnotetype%>', isnull(LNT.[Value],'')
		)
			,'<%memo%>', isnull(T.Memo,'')
		),
[EmailMessageSubject] =
		replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace([EmailMessageSubject]
			,'<%client%>', isnull(E.Company,'')
		)
			,'<%replace(%>', isnull(S.Company,'')
		)
			,'<%clientphone%>', isnull(E.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%clientemail%>', isnull(E.Email,'')
		)
			,'<%supplieremail%>', isnull(S.Email,'')
		)
			,'<%clientcontact%>', isnull(EC.ClientContact ,'')
		)
			,'<%suppliercontact%>', isnull(SEC.SupplierContact ,'')
		)
			,'<%assignee%>', isnull(UA.[User]  ,'')
		)
			,'<%assigneeemail%>', isnull(UA.[Email]  ,'')
		)
			,'<%assigneecell%>', isnull(UA.[Cell]  ,'')
		)
			,'<%manager%>', isnull(UM.[User]  ,'')
		)
			,'<%manageremail%>', isnull(UM.[Email]  ,'')
		)
			,'<%managercell%>', isnull(UM.[Cell]  ,'')
		)
			,'<%clientmanager%>', isnull(USR.[User]  ,'')
		)
			,'<%clientmanageremail%>', isnull(USR.[Email]  ,'')
		)
			,'<%clientmanagercell%>', isnull(USR.[Cell]  ,'')
		)
			,'<%date%>', convert(varchar,getdate(),103)
		)
			,'<%subject%>', @TriggerArea + ' ' + @TriggerField  +  ' has been set to ' + @TriggerValue 
		)
			,'<%docno%>', isnull(T.DocNo,'')
		)
			,'<%status%>', isnull(T.DocStatus,'')
		)
			,'<%type%>', isnull(T.DocType,'')
		)
			,'<%notes%>', isnull(T.DocNotes,'')
		)
			,'<%address%>', isnull(T.[Address],'')
		)
			,'<%lastnote%>', isnull(LN.[LastNote],'')
		)
			,'<%lastnotetype%>', isnull(LNT.[Value],'')
		)
			,'<%memo%>', isnull(T.Memo,'')
		),
[SMSTemplate] =
		replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace([SMSTemplate]
			,'<%client%>', isnull(E.Company,'')
		)
			,'<%supplier%>', isnull(S.Company,'')
		)
			,'<%clientphone%>', isnull(E.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%clientemail%>', isnull(E.Email,'')
		)
			,'<%supplieremail%>', isnull(S.Email,'')
		)
			,'<%clientcontact%>', isnull(EC.ClientContact ,'')
		)
			,'<%suppliercontact%>', isnull(SEC.SupplierContact ,'')
		)
			,'<%assignee%>', isnull(UA.[User]  ,'')
		)
			,'<%assigneeemail%>', isnull(UA.[Email]  ,'')
		)
			,'<%assigneecell%>', isnull(UA.[Cell]  ,'')
		)
			,'<%manager%>', isnull(UM.[User]  ,'')
		)
			,'<%manageremail%>', isnull(UM.[Email]  ,'')
		)
			,'<%managercell%>', isnull(UM.[Cell]  ,'')
		)
			,'<%clientmanager%>', isnull(USR.[User]  ,'')
		)
			,'<%clientmanageremail%>', isnull(USR.[Email]  ,'')
		)
			,'<%clientmanagercell%>', isnull(USR.[Cell]  ,'')
		)
			,'<%date%>', convert(varchar,getdate(),103)
		)
			,'<%subject%>', @TriggerArea + ' ' + @TriggerField  +  ' has been set to ' + @TriggerValue 
		)
			,'<%docno%>', isnull(T.DocNo,'')
		)
			,'<%status%>', isnull(T.DocStatus,'')
		)
			,'<%type%>', isnull(T.DocType,'')
		)
			,'<%notes%>', isnull(T.DocNotes,'')
		)
			,'<%address%>', isnull(T.[Address],'')
		)
			,'<%lastnote%>', isnull(LN.[LastNote],'')
		)
			,'<%lastnotetype%>', isnull(LNT.[Value],'')
		)
			,'<%memo%>', isnull(T.Memo,'')
		),
[ActionComments] =
		replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(isnull([ActionComments],'')
			,'<%client%>', isnull(E.Company,'')
		)
			,'<%supplier%>', isnull(S.Company,'')
		)
			,'<%clientphone%>', isnull(E.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%supplierphone%>', isnull(S.Switchboard,'')
		)
			,'<%clientemail%>', isnull(E.Email,'')
		)
			,'<%supplieremail%>', isnull(S.Email,'')
		)
			,'<%clientcontact%>', isnull(EC.ClientContact ,'')
		)
			,'<%suppliercontact%>', isnull(SEC.SupplierContact ,'')
		)
			,'<%assignee%>', isnull(UA.[User]  ,'')
		)
			,'<%assigneeemail%>', isnull(UA.[Email]  ,'')
		)
			,'<%assigneecell%>', isnull(UA.[Cell]  ,'')
		)
			,'<%manager%>', isnull(UM.[User]  ,'')
		)
			,'<%manageremail%>', isnull(UM.[Email]  ,'')
		)
			,'<%managercell%>', isnull(UM.[Cell]  ,'')
		)
			,'<%clientmanager%>', isnull(USR.[User]  ,'')
		)
			,'<%clientmanageremail%>', isnull(USR.[Email]  ,'')
		)
			,'<%clientmanagercell%>', isnull(USR.[Cell]  ,'')
		)
			,'<%date%>', convert(varchar,getdate(),103)
		)
			,'<%subject%>', @TriggerArea + ' ' + @TriggerField  +  ' has been set to ' + @TriggerValue 
		)
			,'<%docno%>', isnull(Convert(varchar,T.DocNo),'')
		)
			,'<%status%>', isnull(T.DocStatus,'')
		)
			,'<%type%>', isnull(T.DocType,'')
		)
			,'<%notes%>', isnull(T.DocNotes,'')
		)
			,'<%address%>', isnull(T.[Address],'')
		)
			,'<%lastnote%>', isnull(LN.[LastNote],'')
		)
			,'<%lastnotetype%>', isnull(LNT.[Value],'')
		)
			,'<%memo%>', isnull(T.Memo,'')
		)
FROM  @ProcessFlow P
LEFT JOIN @Trigger T
	ON T.ID = P.ID 
LEFT JOIN (SELECT * FROM Entity) E
	ON T.ClientID = E.EntityID 
LEFT JOIN (SELECT entityContactID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [ClientContact], isnull(cell, phone1) as [Cell], email FROM EntityContact) EC
	ON T.ClientEntityContactID  = EC.EntityContactID 
LEFT JOIN (SELECT * FROM Entity ) S
	ON T.SupplierID = S.EntityID 
LEFT JOIN (SELECT entityContactID, isnull(Firstname,'') + ' ' + isnull(Surname,'') as [SupplierContact],  isnull(cell, phone1) as [Cell], email  FROM EntityContact ) SEC
	ON T.SupplierEntityContactID  = SEC.EntityContactID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			WHERE lower(@TriggerArea) <> 'onboarding'
			
			--ugly hack for onboarding
			UNION ALL
			SELECT StaffDetailsID, isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], EmailAddress ,TelNumber1 FROM StaffDetails WHERE lower(@TriggerArea) = 'onboarding'  
			) UA
	ON T.AssigneeUserID = UA.UserID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) UM
	ON T.ManagerUserID  = UM.UserID 
LEFT JOIN (	SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
			FROM Users U 
			LEFT JOIN (SELECT StaffID, Cell , Email FROM Staff) S
			ON U.StaffID = S.StaffID 
			) USR
	ON T.ClientManagerUserID  = USR.UserID 
LEFT JOIN (SELECT Max(NoteID) as [NoteID]  FROM Notes 
			WHERE 
			isnull(CASE @TriggerArea 
				WHEN 'Appointment' THEN AppointmentID
				WHEN 'Client' THEN EntityID
				WHEN 'Module' THEN ModuleID
				WHEN 'Project' THEN ProjectId
				WHEN 'Job' THEN ProjectID
				WHEN 'Ticket' THEN TicketID
				WHEN 'Deal' THEN DealID
				WHEN 'Quote' THEN QuoteID
				WHEN 'Sales Order' THEN InvoiceID
				WHEN 'Invoice' THEN InvoiceID
				WHEN 'Credit Note' THEN InvoiceID
				WHEN 'Dispatch Note' THEN InvoiceID
				WHEN 'Payment Receipt' THEN InvoiceID
				WHEN 'Activity' THEN ActivityID
			END,-1) = @TriggerID) N
	ON N.NoteID is not null
LEFT JOIN (SELECT NoteID, isnull([Description],'') + isnull(char(13) + char(13) + [Notes] ,'') as [LastNote], NoteTypeID   FROM Notes) LN
	ON N.NoteID = LN.NoteID 
LEFT JOIN Lookup LNT
	ON LN.NoteTypeID = LNT.LookupID 
LEFT JOIN (SELECT StaffID AS [ID], Cell , Email FROM Staff) AS [USER] ON [USER].ID = @TriggerUserID



/*************************************************************************************************************************************************************************
--Create Actions:
*************************************************************************************************************************************************************************/
INSERT INTO Activity( AddedByID, DivID, DateAdded,EntityId,  EntityContactID, Comments,CommentsNextAction, DateAction, DateNextAction, ActivityTypeID, UserID )
SELECT Distinct  @TriggerUserID, T.DivisionID, getdate(), T.ClientID, T.ClientEntityContactID, P.ActionComments, '' , 
DateAdd(Hour, isnull(PF.ActionDelayHours,0),getdate()),
DateAdd(Hour, isnull(PF.ActionDelayHours,0),getdate()), 
PF.ActionTypeID,  
CASE PF.ActionAssignee
	WHEN -1 THEN @TriggerUserID 
	WHEN -2 THEN T.AssigneeUserID
	WHEN -3 THEN T.ManagerUserID
	WHEN -4 THEN T.ClientManagerUserID 
ELSE PF.ActionAssignee END AS [Assignee]
FROM  @ProcessFlow P
LEFT JOIN @Trigger T
	ON T.ID = P.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID 
WHERE isnull(PF.SendAction,0) = 1


/*************************************************************************************************************************************************************************
--Create Reminders:
*************************************************************************************************************************************************************************/	
INSERT INTO Reminders (ReminderDate, MinsBeforeRemind, UserID, CreatedBy, [Subject], CreatedFromForm, CreatedFromID )
SELECT distinct 
DateAdd(hour, isnull(PF.ReminderDelayHours,0),getdate()),
15, 
CASE PF.ReminderAssignee 
	WHEN -1 THEN @TriggerUserID 
	WHEN -2 THEN T.AssigneeUserID
	WHEN -3 THEN T.ManagerUserID
	WHEN -4 THEN T.ClientManagerUserID 
ELSE PF.ReminderAssignee END AS [Assignee],
@TriggerUserID, 
@TriggerArea + ' Reminder: ' + @TriggerArea + ' ' + @TriggerField  +  ' was set to ' + @TriggerValue ,
T.[FormName],
@TriggerID 
FROM  @ProcessFlow P
LEFT JOIN @Trigger T
	ON T.ID = P.ID 
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID 
WHERE isnull(PF.SendReminder ,0) = 1


/*************************************************************************************************************************************************************************
--If document is to be attached, create the record to use in the BulkStatement table :
*************************************************************************************************************************************************************************/
INSERT INTO BulkStatement (Params, DocID, DocType, [Sent], Email)
SELECT 
'/Doctype '+ T.TriggerArea  + ' /DocID '+ convert(varchar, T.TriggerID ) +' /Verb Save /DivID '+ convert(varchar,T.DivisionID)  +' /filename ' + Case T.FormName WHEN 'frmLeaveRequest' THEN U.Name ELSE E.Company END  + '_' + replace(@TriggerArea,' ','_')  + '_' + convert(varchar,T.DocNo) + '_'  + convert(varchar,getdate(),112)  + '.pdf' + ' /userid ' + Convert(VARCHAR,ISNULL(T.TriggerUserID,0)), 
T.TriggerID,
null as [DocType],
null as [Sent],
null as [Email]
FROM @Trigger T
LEFT JOIN (SELECT * FROM @ProcessFlow) P
	ON T.ID = P.ID
LEFT JOIN (SELECT EntityID, replace(replace(replace(replace(Company,' ','_'), '/', ''),'\',''),'.','') as [Company] FROM Entity) E
	ON isnull(T.ClientID, T.SupplierID) = E.EntityID 
LEFT JOIN (SELECT UserID, replace(replace(replace(replace(isnull(FirstName,'') + isnull(Surname,''),' ','_'), '/', ''),'\',''),'.','') as [Name] FROM Users) U
	ON U.UserID = T.AssigneeUserID
WHERE isnull(P.AttachDocument,0) = 1


/*************************************************************************************************************************************************************************
--Finally, save to the ServiceMessage table for collection by the Fusion Unified Service:
*************************************************************************************************************************************************************************/
--EMAILS
INSERT INTO Messaging (SendEmail, SendSMS, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService, CreatedByUserID, AttachDocument, AttachmentFiles, FromDocID, FromDocType)
SELECT distinct  
	1 as [SendEmail],  
	0 as [SendSMS], 
	ST.Email  as [SendTo], 
	null as [SentFrom],
	P.EmailMessageSubject, 
	P.EmailMessageBody, 
	getdate(), 
	PF.SendViaService,
	@TriggerUserID, 
	P.AttachDocument,
	CASE WHEN isnull(P.AttachDocument ,0) = 1 THEN @DocPath + '\' + E.Company   + '_' + replace(@TriggerArea,' ','_') + '_' + convert(varchar,T.DocNo) + '_'  + convert(varchar,getdate(),112)  + '.pdf'   END,
	T.TriggerID,
	T.DocType
FROM @Trigger T
LEFT JOIN (SELECT * FROM @ProcessFlow) P
	ON T.ID = P.ID
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN (SELECT EntityID, replace(replace(replace(replace(Company,' ','_'), '/', ''),'\',''),'.','') as [Company] FROM Entity) E
	ON isnull(T.ClientID, T.SupplierID) = E.EntityID 
LEFT JOIN (
		SELECT ID, [AllwaysEmail] + ClientEmail as [Email], ClientCell as [Cell], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, [AllwaysEmail] + SupplierEmail as [Email], SupplierCell as [Cell], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, [AllwaysEmail] + AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, [AllwaysEmail] + ManagerEmail as [Email], ManagerCell as [Cell], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, [AllwaysEmail] + ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, [AllwaysEmail] + CreatorEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 1 AS [SendToCreator] FROM @ProcessFlow
	) ST
	ON  ST.ID  = T.ID
	AND (
		(isnull(PF.[SendToClient],0) = 1 AND isnull(ST.SendToClient,0) =1 )
		OR 
		(isnull(PF.[SendToSupplier],0) = 1 AND isnull(ST.[SendToSupplier],0) =1)
		OR 
		(isnull(PF.[SendToAssignee],0) = 1 AND isnull(ST.[SendToAssignee],0) =1)
		OR 
		(isnull(PF.[SendToManager],0) = 1 AND isnull(ST.[SendToManager],0) =1)
		OR 
		(isnull(PF.[SendToClientManager],0) =1 AND isnull(ST.[SendToClientManager],0) =1)
		OR 
		(isnull(PF.[SendToCreator],0) =1 AND isnull(ST.[SendToCreator],0) =1)
	)
WHERE PF.SendEmail = 1
AND isnull(ST.Email,'') like '%@%.%'

--SMS 
INSERT INTO Messaging (SendEmail, SendSMS, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService ,CreatedByUserID)
SELECT distinct 0 as [SendEmail],  1 as [SendSMS], ST.Cell  as [SendTo], null as [SentFrom],
P.EmailMessageSubject, P.SMSTemplate , getdate(), PF.SendViaService, @TriggerUserID 
FROM @Trigger T
LEFT JOIN (SELECT * FROM @ProcessFlow) P
	ON T.ID = P.ID
LEFT JOIN (SELECT * FROM ProcessFlow) PF
	ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN (
		SELECT ID, ClientEmail as [Email], ClientCell as [Cell], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager], 0 AS [SendToCreator]  FROM @ProcessFlow
		UNION ALL
		SELECT ID, CreatorEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager], 1 AS [SendToCreator]  FROM @ProcessFlow
	) ST
	ON  ST.ID  = T.ID
	AND (
		(isnull(PF.[SendToClient],0) = 1 AND isnull(ST.SendToClient,0) = 1 )
		OR 
		(isnull(PF.[SendToSupplier],0) = 1 AND isnull(ST.[SendToSupplier],0) = 1)
		OR 
		(isnull(PF.[SendToAssignee],0) = 1 AND isnull(ST.[SendToAssignee],0) = 1)
		OR 
		(isnull(PF.[SendToManager],0) = 1 AND isnull(ST.[SendToManager],0) = 1)
		OR 
		(isnull(PF.[SendToClientManager],0) = 1 AND isnull(ST.[SendToClientManager],0) = 1)
		OR 
		(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.[SendToCreator],0) = 1)
	)
WHERE PF.SendSMS  = 1
AND  len(isnull(ST.Cell,'')) > 9

SELECT 
	trig.*, src.SendAPI, src.ApiURL
From 
	@ProcessFlow trig
	left join ProcessFlow src
		on trig.ProcessFlowID = src.ProcessFlowID
GO