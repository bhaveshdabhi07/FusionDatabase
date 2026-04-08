SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Process_Flow_Trigger_Online]
(
@TriggerArea varchar(500),
@TriggerID bigint,
@TriggerField varchar(500),
@TriggerValue varchar(4000),
@TriggerUserID int,
@TriggerTypeID int = null
)
AS

--Created by		:	   Bhavesh Dabhi
--Created date      :      2021/06/24 13:10
--Modified by		:      Bhavesh Dabhi
--Last modified     :      2026/04/07
--Comment			:	   Added TriggerTypeID parameter

/*
--SP Test Params
DECLARE @TriggerArea as varchar(500) = 'Ticket'
DECLARE @TriggerID as bigint = 94
DECLARE @TriggerField as varchar(500) = 'Status'
DECLARE @TriggerValue as varchar(4000) = 'New'
DECLARE @TriggerUserID as int =1
*/


--DECLARE @DocPath as varchar(8000)
--SET @DocPath = (SELECT top 1 custValue   FROM crmSetup where [Description] = 'AccPrint' AND Variable = 'StoreDocumentPath')

DECLARE @EnableJobTypeConfig varchar(50) = (select SettingValue from SystemSetting where SettingName = 'LOAD_JOBS_BASED_ON_JOB_TYPES')  
DECLARE @enableTypeConfig bit = 0
IF((@EnableJobTypeConfig = 'TRUE' AND @TriggerArea = 'Job'))
BEGIN
	set @enableTypeConfig = 1
END

DECLARE @EnableProject varchar(50)
set @EnableProject = (select SettingValue from SystemSetting where SettingName = 'ENABLE_CUSTOMER_PROJECT_WORKCODE_SITEMANAGER')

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
[CreatorUserID] bigint,
[ManagerUserID] bigint,
[ClientManagerUserID] bigint,
[LinkedStaffUserID] bigint,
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
[TriggerTypeID] int
)

/*************************************************************************************************************************************************************************
--Populate a Temp table based on triggering form's module:
*************************************************************************************************************************************************************************/

--TICKET
IF lower(@TriggerArea) = 'ticket'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[LinkedStaffUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address] , [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode] )
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
T.DivID  ,T.EntityID, TEC.EntityContactID, T.SupplierID, TSEC.TicketSupplierContactID,
T.UserID,T.LogByID, manusr.UserID  as [ManagerUserID], U.UserID as [ClientManagerUserID], linkstf.UserID  as [LinkedStaffUserID],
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
LEFT JOIN Users manusr
ON T.TicketManagerID = manusr.StaffID
LEFT JOIN Users linkstf
ON T.LinkedStaffID = linkstf.StaffID
LEFT JOIN (SELECT Max(TicketAddressID ) as [TicketAddressID], ticketID  FROM TicketAddress GROUP BY ticketID) TTA
ON T.ticketID = TTa.TicketID
LEFT JOIN (SELECT [TicketAddressID], isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'') as [Address],
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code  
FROM TicketAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%'
) A
ON A.[TicketAddressID] = TTA.[TicketAddressID]
WHERE T.TicketID = @TriggerID
END

--TICKET
IF lower(@TriggerArea) = 'document' 
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address] , [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode] )
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	null as DivID  ,ed.EntityID, ed.EntityContactID, null as SupplierID, null as SupplierContactID,
	null as UserID,cb.UserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID], 
	'frmLogDocument' as [FormName], ed.EntityDocumentID, LS.Value as [Status], LT.Value as [Type], ed.Description, A.[Address],
	1 as [RequiresDelivery],  A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
	FROM EntityDocument ed
	LEFT JOIN (SELECT * FROM EntityContact) EC
		ON ed.EntityContactID = EC.EntityContactID 
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON ed.EntityID = E.EntityID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) U
		ON E.SalesConsID = U.StaffID 
	LEFT JOIN (SELECT UserID, StaffID FROM Users) cb
		ON ed.staffid = cb.StaffID 
	LEFT JOIN Lookup LS 
		ON ed.DocumentStatus = LS.LookupID 
	LEFT JOIN Lookup LT 
		ON ed.DocTypeID = LT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE ed.EntityDocumentID = @TriggerID 
END

--Appointments
IF lower(@TriggerArea) = 'appointment'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,App.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
App.ForUserID,App.CreateUserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmapptdetails' as [FormName], App.AppointmentID as [DocNo],
CASE WHEN isnull(App.NotHeld,0) = 1 THEN 'NotHeld'
WHEN isnull(App.Cancelled,0) = 1 THEN 'Cancelled'
WHEN isnull(App.IsConfirmed,0) = 1 THEN 'Confirmed'
WHEN isnull(App.newSale,0) = 1 THEN 'NewSale'
WHEN isnull(App.Held,0) = 1 THEN 'Held'
ELSE 'Pending'
END   as [Status],
ATT.Value as [Type], App.[Subject] , isnull(App.[Location], A.[Address]) as [Address],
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
LEFT JOIN Lookup ATT
ON App.AppointmentType = ATT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE App.AppointmentID  = @TriggerID
END

--Actions
IF lower(@TriggerArea) = 'action'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,Act.EntityID, Act.EntityContactID, null as [SupplierID], null as [SupplierContactID],
Act.UserID,Act.AddedByID as CreatorUserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmapptdetails' as [FormName], Act.ActivityID as [DocNo],
LS.Value + '-'+LBS.Value as [Status],
ATT.Value as [Type], Act.Comments , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM Activity Act
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON Act.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
ON Act.UserID = UA.UserID
LEFT JOIN Lookup LS
ON Act.ActivityOutcomeID = LS.LookupID
LEFT JOIN Lookup LBS
ON LS.TempID = LBS.LookupID
LEFT JOIN Lookup ATT
ON Act.ActivityTypeID = ATT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE Act.ActivityID  = @TriggerID
END


--ActionTasks
IF lower(@TriggerArea) = 'actiontask'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,Act.EntityID, Act.EntityContactID, null as [SupplierID], null as [SupplierContactID],
Act.AssignedTo,Act.createbyid as CreatorUserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmapptdetails' as [FormName], Act.ActivityID as [DocNo],
LS.Value as [Status],
ATT.Value as [Type], Act.Description , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM ActionTask Act
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON Act.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
ON Act.AssignedTo = UA.UserID
LEFT JOIN Lookup LS
ON Act.Status = LS.LookupID
LEFT JOIN Lookup ATT
ON Act.TaskTypeID = ATT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE Act.ActionTaskID  = @TriggerID
END

--Calllog
IF lower(@TriggerArea) = 'calllog'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,E.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
cl.UserID,cl.CreateByID , null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmcalldetails' as [FormName], cl.CallLogID as [DocNo],
CASE WHEN isnull(cl.isComplete,0) = 1 THEN 'Completed'
ELSE 'Pending'
END   as [Status],
CT.Value as [Type], cl.CallSubject , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM CallLog cl
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
ON cl.EntityContactID = EC.EntityID
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON EC.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
ON cl.UserID = UA.UserID
LEFT JOIN Lookup CT
ON cl.CallTypeID = CT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE cl.CallLogID  = @TriggerID
END

--Note
IF lower(@TriggerArea) = 'note'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
N.DivID ,E.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
null,N.CreateByID , null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmnotedetails' as [FormName], N.NoteID as [DocNo],
CASE WHEN isnull(N.isComplete,0) = 1 THEN 'Completed'
ELSE 'Pending'
END   as [Status],
NT.Value as [Type], N.Subject , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM Notes N
LEFT JOIN (SELECT EntityContactID, EntityID FROM EntityContact) EC
ON N.EntityContactID = EC.EntityID
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON EC.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN Lookup NT
ON N.NoteTypeID = NT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE N.NoteID  = @TriggerID
END

--Timesheet
IF lower(@TriggerArea) = 'timesheet'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,dev.EntityID, null, null as [SupplierID], null as [SupplierContactID],
dev.ForUserID,dev.CreateUserID, null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmtimesheetdetails' as [FormName], dev.DevApptID as [DocNo],
ATT.Value as [Status],
null as [Type], dev.[Notes] , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM DevAppointment dev
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON dev.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
ON dev.ForUserID = UA.UserID
LEFT JOIN Lookup ATT
ON dev.DevApptStatus = ATT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE dev.DevApptID  = @TriggerID
END

--Task Billing
IF lower(@TriggerArea) = 'taskbilling'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
UA.DefaultdivisionID ,tb.EntityID, tb.EntityContactID, null as [SupplierID], null as [SupplierContactID],
null as ForUserID,tb.CreatedBy as CreateUserID, UPM.UserID  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmtimesheetdetails' as [FormName], tb.TaskBillingID as [DocNo],
ATT.Value as [Status],
null as [Type], tb.Description , A.[Address] as [Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM TASK_BILLING_MASTER tb
LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
ON tb.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT * FROM ProjectManagers ) PM
ON tb.ProjectID = PM.ProjectID
LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
ON UPM.StaffID = PM.StaffID
LEFT JOIN (SELECT UserID, StaffID, DefaultdivisionID  FROM Users) UA
ON tb.CreatedBy = UA.UserID
LEFT JOIN Lookup ATT
ON tb.StatusID = ATT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON E.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE tb.TaskBillingID  = @TriggerID
END

--TASK
IF lower(@TriggerArea) = 'task'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode] )
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
TR.DivID, E.EntityID, TR.EntityContactID, null as [SupplierID], null as [SupplierContactID],
TR.UserID,TR.createbyID, null as [ManagerUserID], U.UserID as [ClientManagerUserID],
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

--SUB TASK
IF lower(@TriggerArea) = 'sub task'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
TR.DivID, E.EntityID, TR.EntityContactID, null as [SupplierID], null as [SupplierContactID],
A.AssignedTo as [AssigneeID],A.userid, TR.OwnerID as [ManagerUserID], U.UserID as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
P.DivID, P.EntityID, EC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
CAL.OwnerID,CAL.CreatedBy, CAL.IssuedByID as [ManagerUserID], USR.UserID as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,  
LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],  
UA.UserID as [AssigneeID],(select TOP 1 UserID from LeadStatusLog where LeadID = LD.LeadID order by Date), null  as [ManagerUserID], LD.SalesConsID as [ClientManagerUserID],  
'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.[Description], A.[Address],  
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code  
FROM LeadDetails LD  
LEFT JOIN Lookup LS  
  ON LD.StatusID = LS.LookupID  
LEFT JOIN Lookup LT  
  ON LD.EntityTypeID = LT.LookupID  
LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E  
  ON LD.EntityID = E.EntityID  
LEFT JOIN (SELECT UserID, StaffID FROM Users) U  
  ON E.SalesConsID = U.StaffID  
LEFT JOIN (SELECT UserID, StaffID From Users) UA
ON LD.SalesConsID = UA.StaffID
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
LD.DivisionID, LD.EntityID, LD.EntityContactID, null as [SupplierID], null as [SupplierContactID],
UU.UserID as [AssigneeID],(select TOP 1 UserID from LeadStatusLog where LeadID = LD.LeadID order by Date), null  as [ManagerUserID], U.UserID as [ClientManagerUserID],
'frmLeadDetails', LD.LeadID , LS.Value as [Status], LT.Value as [Type], LD.[Description] , A.[Address] ,
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM LeadDetails LD
LEFT JOIN Lookup LS
ON LD.StatusID = LS.LookupID
LEFT JOIN Lookup LT
ON LD.EntityTypeID = LT.LookupID
LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E
ON LD.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) U
ON E.SalesConsID = U.StaffID
LEFT JOIN (SELECT UserID, StaffID FROM Users) UU
ON LD.SalesConsID = UU.StaffID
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
O.DivisionID, O.EntityID, null as [EntityContactID], null as [SupplierID], null as [SupplierContactID],
O.SalesConsID as [AssigneeID],O.CreatedBy, null   as [ManagerUserID], USR.UserID as [ClientManagerUserID],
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
IF (lower(@TriggerArea) = 'job' AND lower(@TriggerField) != 'job machine status')   
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[TriggerTypeID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID, @TriggerTypeID,
P.DivID, P.EntityID, PEC.EntityContactID, P.SupplierID as [SupplierID], (select TOP 1 EntityContactID from EntityContact where EntityID = P.EntityID) as [SupplierContactID],
UJT.UserID  as [AssigneeID],P.CreatedBy, UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
'frmJobDetails', P.ProjectID  , LS.Value as [Status], LT.Value as [Type], P.ProjectName, A.[Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM Projects P with (nolock)
LEFT JOIN (SELECT * FROM ProjContacts ) PEC
ON P.ProjectID = PEC.ProjectID
left join Entity E on P.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
ON E.SalesConsID = USR.StaffID
	LEFT JOIN (SELECT * FROM JobTechnician with (nolock) where IsTechnician=1) JT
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

IF (lower(@TriggerArea) = 'job' AND lower(@TriggerField) = 'job machine status')  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
P.DivID, P.EntityID, PEC.EntityContactID, P.SupplierID as [SupplierID], (select TOP 1 EntityContactID from EntityContact where EntityID = P.EntityID) as [SupplierContactID],
UJT.UserID  as [AssigneeID],P.CreatedBy, UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
'frmJobDetails', P.ProjectID  , LS.Value as [Status], null as [Type], P.ProjectName, A.[Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM JobMachine jm
join Projects P on jm.JOBID = P.ProjectID
LEFT JOIN (SELECT * FROM ProjContacts ) PEC
ON P.ProjectID = PEC.ProjectID
left join Entity E on P.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
ON E.SalesConsID = USR.StaffID
	LEFT JOIN (SELECT * FROM JobTechnician with (nolock) where IsTechnician=1) JT
ON P.ProjectID = JT.ProjectID
LEFT JOIN (SELECT StaffID, UserID FROM Users) UJT
ON JT.StaffID = UJT.StaffID
LEFT JOIN (SELECT StaffID, UserID FROM Users) UPM
ON UPM.StaffID = P.ProjectManagerID
LEFT JOIN Lookup LS
ON jm.JobMachineStatusID  = LS.LookupID
LEFT JOIN (SELECT ProjectID, MAx(JobAddressID) as [JobAddressID] FROM JobAddress  Group By ProjectID ) EA
ON P.ProjectID = EA.ProjectID
LEFT JOIN (SELECT JobAddressID ,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM JobAddress  ) A
ON  EA.JobAddressID = A.JobAddressID
WHERE jm.JobMachineID = @TriggerID
END

--STAFF BOOKING
IF (lower(@TriggerArea) = 'staff booking' AND lower(@TriggerField) != 'staffbookingstatus')
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
null, SC.EntityID, SC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
JT.StaffID  as [AssigneeID],SC.CreatedBy, null  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
'frmStaffDetails', SC.StaffCalendarID  , LS.Value as [Status], LT.Value as [Type], SC.Description, A.[Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM StaffCalendar SC
LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E
ON SC.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
ON E.SalesConsID = USR.StaffID
LEFT JOIN (SELECT * FROM StaffCalendarAssignee ) JT
ON sc.StaffCalendarID = JT.StaffCalendarID
LEFT JOIN Lookup LS
ON SC.StaffCalendarStatusID  = LS.LookupID
LEFT JOIN Lookup LT
ON SC.BookingTypeID  = LT.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON SC.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE SC.StaffCalendarID   = @TriggerID
END

IF (lower(@TriggerArea) = 'staff booking' AND lower(@TriggerField) = 'staffbookingstatus')
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, sbd.StaffCalendarID, @TriggerField, @TriggerValue, @TriggerUserID,
null, SC.EntityID, SC.EntityContactID, null as [SupplierID], null as [SupplierContactID],
JT.StaffID  as [AssigneeID],SC.CreatedBy, null  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
'frmStaffDetails', sbd.BookingDateID  , LS.Value as [Status], null as [Type], sbd.Notes, A.[Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM StaffBookingDate sbd
JOIN StaffCalendar SC on sbd.StaffCalendarID = SC.StaffCalendarID
LEFT JOIN (SELECT EntityID,SalesConsID FROM Entity) E
ON SC.EntityID = E.EntityID
LEFT JOIN (SELECT UserID, StaffID FROM Users) USR
ON E.SalesConsID = USR.StaffID
LEFT JOIN (SELECT * FROM StaffCalendarAssignee ) JT
ON sc.StaffCalendarID = JT.StaffCalendarID
LEFT JOIN Lookup LS
ON sbd.StatusID  = LS.LookupID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON SC.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE sbd.BookingDateID = @TriggerID
END

--PROJECT
IF lower(@TriggerArea) = 'project'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
P.DivID, P.EntityID, P.EntityContactID, P.SupplierID as [SupplierID], (select TOP 1 EntityContactID from EntityContact where EntityID = P.EntityID) as [SupplierContactID],
UPM.UserID  as [AssigneeID],P.CreatedBy, UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
P.DivID, P.EntityID, P.EntityContactID, P.SupplierID as [SupplierID], null as [SupplierContactID],
UMA.UserID  as [AssigneeID],null as [CreatorUserID], UPM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
ED.DivisionID, E.EntityID, E.InvoiceTo, E.AccountSupplierID as [SupplierID], (select TOP 1 EntityContactID from EntityContact where EntityID = E.AccountSupplierID) as [SupplierContactID],
USR.UserID  as [AssigneeID],E.EntityCreatorID, null  as [ManagerUserID], USR.UserID  as [ClientManagerUserID],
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

--CLIENT
IF lower(@TriggerArea) = 'contact'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
ED.DivisionID, EC.EntityContactID, null, null as [SupplierID], null as [SupplierContactID],
USR.UserID  as [AssigneeID],null, null  as [ManagerUserID], null  as [ClientManagerUserID],
'frmContactDetails', EC.EntityContactID, null as [Status], null as [Type], EC.FirstName + ' ' + EC.Surname as [Notes], A.[Address],
0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code
FROM EntityContact EC
LEFT JOIN (SELECT Max(DivisionID) as [DivisionID], EntitycontactID FROM EntityContactDivision GROUP BY EntitycontactID ) ED
ON EC.EntitycontactID = ED.EntitycontactID
LEFT JOIN (SELECT StaffID, UserID FROM USers) USR
ON EC.SalesConsID = USR.StaffID
LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
ON EC.EntityID = EA.EntityID
LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM EntityAddress ) A
ON  EA.EntityAddressID = A.EntityAddressID
WHERE EC.EntityContactID  = @TriggerID
END

--SUPPLIER
IF lower(@TriggerArea) = 'supplier'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
ED.DivisionID, E.EntityID, E.InvoiceTo, E.AccountSupplierID as [SupplierID], null as [SupplierContactID],
USR.UserID  as [AssigneeID],E.EntityCreatorID, null  as [ManagerUserID], USR.UserID  as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
S.Departmentid, null as [ClientID], null as [ContactID],null as [SupplierID], null as [SupplierContactID],
U.UserID as [AssigneeID],CB.UserID,  null   as [ManagerUserID], null  as [ClientManagerUserID],
'frmStaffDetails', S.StaffID, CASE WHEN Isnull(S.isActive,0) = 1 THEN 'Active' ELSE 'Terminated' END as [Status], CASE WHEN isnull(isContract,0) = 1 Then 'Contractor' ELSE 'Permanent' END as [Type], S.FullName  as [Notes],
(isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + CityID,'') + isnull(', ' + StateID,'')) as [Address],
0 as [RequiresDelivery], A.DeliveryAddress , isnull(  A.City,''), isnull(A.Region,''), A.Country  , A.Code
FROM Staff S
LEFT JOIN (SELECT StaffID, UserID FROM USers) U
ON S.StaffID = U.StaffID
LEFT JOIN (SELECT StaffID, UserID FROM USers) UM
ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID
LEFT JOIN (SELECT FirstName + ' ' + Surname as [name], UserID FROM USers) CB
ON S.CreatedBy = CB.name
LEFT JOIN (SELECT StaffID, MAx(StaffAddressID) as [StaffAddressID] FROM StaffAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By StaffID ) EA
ON S.StaffID = EA.StaffID  
LEFT JOIN (SELECT StaffAddressID,[StaffID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code
FROM StaffAddress ) A
ON  EA.StaffAddressID = A.StaffAddressID
WHERE S.StaffID = @TriggerID
END

--LEAVE
IF lower(@TriggerArea) = 'leave' and LOWER(@TriggerValue)='pending'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
L.DivID, null as [ClientID], null as [ContactID],null as [SupplierID], null as [SupplierContactID],
U.UserID as [AssigneeID],null as [CreatorUserID],  
CASE WHEN ISNULL(L.Appr1,0) > 0 AND ISNULL(L.isAppr1,0) = 0 THEN Appr1.UserID
WHEN ISNULL(L.Appr2,0) > 0 AND ISNULL(L.isAppr1,0) = 1 AND ISNULL(L.isAppr2,0) = 0 THEN Appr2.UserID
WHEN ISNULL(L.Appr3,0) > 0 AND ISNULL(L.isAppr1,0) = 1 AND ISNULL(L.isAppr2,0) = 1 AND ISNULL(L.IsAppr3,0) = 0 THEN Appr3.UserID
ELSE Appr1.UserID END as [ManagerUserID],
null  as [ClientManagerUserID],
'frmLeaveRequest', L.LeaveID,
CASE WHEN ISNULL(L.IsRejected,0) =1 THEN 'Rejected' ELSE CASE WHEN isnull(L.isGranted,0) = 1 THEN 'Approved' ELSE 'Pending' END END  as [Status],
LT.LeaveType as [Type], convert(varchar,L.StartDate,103) + ' to ' + convert(varchar,L.EndDate,103)    as [Notes], S.[Address],
0 as [RequiresDelivery], A.DeliveryAddress , isnull(  A.City,''), isnull(A.Region,''), A.Country  , A.Code
FROM Leave L
LEFT JOIN (SELECT StaffID, UserID FROM USers) U
ON L.UserID  = U.StaffID
LEFT JOIN (SELECT StaffID, Appr1, Appr2, Appr3, (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + CityID,'') + isnull(', ' + StateID ,'')) as [Address] FROM Staff) S
ON L.UserID = S.StaffID
LEFT JOIN (SELECT StaffID, UserID FROM USers) Appr1
ON S.Appr1 = Appr1.StaffID  
Left Join (Select StaffID, UserID From Users) Appr2
ON S.Appr2 = Appr2.StaffID
Left Join (Select StaffID, UserID From Users) Appr3
ON S.Appr3 = Appr3.StaffID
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

IF lower(@TriggerArea) = 'leave' and LOWER(@TriggerValue)!='pending'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],
[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],
[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
[FormName],[DocNo],
[DocStatus],
[DocType],[DocNotes], [Address],
[RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
L.DivID, null as [ClientID], null as [ContactID],null as [SupplierID], null as [SupplierContactID],
U.UserID as [AssigneeID],null as [CreatorUserID],  UM.UserID   as [ManagerUserID], null  as [ClientManagerUserID],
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
IF (lower(@TriggerArea) = 'quote' OR lower(@TriggerArea) = 'b2b')  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccCostEstimateDetails', M.DocID , M.DocStatus as [Status], @TriggerArea  as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,  null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccDebtorQuote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccDebtorInvoice', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,  null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccDebtorCreditNote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,  null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccDebtorPayment', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.EntityID as [ClientID], isnull(M.AttentionOf, E.InvoiceTo)  as [ContactID], null as [SupplierID], null as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccDispatchStock', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Client collecting' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccCreditorOrder', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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

--SUPPLIER INVOICE
IF lower(@TriggerArea) = 'supplier invoice'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccCreditorPurchaseOrder', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccCreditorCreditNote', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccCreditorPayment', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes],[Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null as [ClientID], null as [ContactID], M.EntityID as [SupplierID], isnull(M.AttentionOf, E.InvoiceTo)  as [SupplierContactID],
M.SalesRepID as [AssigneeID],M.CreatedBy,   null  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccReceiptStock', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], isnull(M.Descr,M.ClientPO )   as [Notes],
CASE WHEN isnull(M.Delivery ,0) = 0 THEN 'Supplier delivering' ELSE   isnull(M.[Address],'') + isnull(', ' + M.City,'') + isnull(', ' + M.[Region],'')+ isnull(', ' + M.[Code],'') END as [Address],
M.Delivery as  [RequiresDelivery], M.[Address], M.[City], M.[Region], M.[Country], M.[Code]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
M.CreatedBy as [AssigneeID],M.CreatedBy,   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccExpenditureRequisition', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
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
IF lower(@TriggerArea) = 'expense claim' and LOWER(@TriggerValue)='pending'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
    SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
    M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
    M.CreatedBy as [AssigneeID],M.CreatedBy,
    CASE WHEN ISNULL(M.Appr1,0) > 0 AND ISNULL(M.isAppr1,0) = 0 THEN Appr1.UserID
        WHEN ISNULL(M.Appr2,0) > 0 AND ISNULL(M.isAppr1,0) = 1 AND ISNULL(M.isAppr2,0) = 0 THEN Appr2.UserID
        WHEN ISNULL(M.Appr3,0) > 0 AND ISNULL(M.isAppr1,0) = 1 AND ISNULL(M.isAppr2,0) = 1 AND ISNULL(M.IsAppr3,0) = 0 THEN Appr3.UserID
        ELSE Appr1.UserID END as [ManagerUserID],USR.UserID   as [ClientManagerUserID],
    'frmAccExpenditureClaim', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
    FROM EXPENDITURE_MASTER M
    LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
        ON M.ClientID = E.EntityID
    LEFT JOIN (SELECT StaffID, UserID FROM USers) Appr1
        ON M.Appr1 = Appr1.StaffID
    Left Join (Select StaffID, UserID From Users) Appr2
        ON M.Appr2 = Appr2.StaffID
    Left Join (Select StaffID, UserID From Users) Appr3
    ON M.Appr3 = Appr3.StaffID
    LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
        ON E.SalesConsID = USR.StaffID
    LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
        ON M.SupplierID = S.EntityID
    WHERE M.DocID = @TriggerID
END

IF lower(@TriggerArea) = 'expense claim' and LOWER(@TriggerValue)!='pending'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],
[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],
[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],
[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
    M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], EN.InvoiceTo  as [SupplierContactID],
    M.CreatedBy as [AssigneeID],M.CreatedBy,UM.UserID   as [ManagerUserID],null   as [ClientManagerUserID],
    'frmAccExpenditureClaim', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
    FROM EXPENDITURE_MASTER M
    LEFT JOIN (SELECT EntityID, InvoiceTo, SalesConsID  FROM Entity ) E
        ON M.ClientID = E.EntityID
LEFT JOIN (SELECT StaffID, UserID FROM USers) CB
ON M.CreatedBy=CB.UserID
LEFT JOIN (SELECT StaffID, Appr1, Appr2, Appr3, (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + CityID,'') + isnull(', ' + StateID ,'')) as [Address] FROM Staff) S
ON CB.UserID = S.StaffID
LEFT JOIN (SELECT StaffID, UserID FROM USers) UM
ON S.Appr1 = UM.StaffID OR S.Appr2 = UM.StaffID OR S.Appr3 = UM.StaffID
    LEFT JOIN (SELECT StaffID, UserID FROM Users) USR
        ON E.SalesConsID = USR.StaffID
    LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) EN
        ON M.SupplierID = EN.EntityID
    WHERE M.DocID = @TriggerID
END

--PURCHASE
IF lower(@TriggerArea) = 'purchase'  
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
M.CreatedBy as [AssigneeID],M.CreatedBy,   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccExpenditurePurchase', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
M.CreatedBy as [AssigneeID],M.CreatedBy,   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccExpenditureDisbursement', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, M.ClientID  as [ClientID], E.InvoiceTo as [ContactID], M.SupplierID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
M.CreatedBy as [AssigneeID],M.CreatedBy,   M.ProcessedBy  as [ManagerUserID], USR.UserID   as [ClientManagerUserID],
'frmAccExpenditureTransfer', M.DocNo , M.DocStatus as [Status], @TriggerArea as [Type], M.ClientPO   as [Notes]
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID , M.EntityID , E.InvoiceTo , null as [SupplierID], null as [SupplierContactID],
USO.UserID  as [AssigneeID],M.CreatedBy, UM.UserID  as [ManagerUserID],  USR.UserID as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
SD.DivID , NULL , NULL , null , null,
U.UserID  as [AssigneeID],SD.CreatedBy, UM.UserID  as [ManagerUserID],  NULL as [ClientManagerUserID],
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
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, O.StaffDetailID, @TriggerField, @TriggerValue, @TriggerUserID,
isnull(od.DivisionID,sd.DepartmentID) , NULL , NULL , null , null,
O.AssignedTo as [AssigneeID],O.StaffDetailID as [CreatorUserID], UM.UserID  as [ManagerUserID],
(CASE WHEN @EnableProject = 'TRUE' THEN sm.UserID ELSE nu.UserID END) as [ClientManagerUserID],
'frmStaffOnboarding', NULL, LS.Value as [Status], LT.Value as [Type], NULL
FROM Onboarding O
LEFT JOIN StaffDetails sd on o.StaffDetailID = sd.StaffDetailsID
LEFT JOIN OnboardJobDeparment od on O.DepartmentID = od.OnboardJobDepID
LEFT JOIN OnboardSiteManager osm on od.OnboardJobDepID = osm.DepartmentID
LEFT JOIN Users sm on osm.StaffID = sm.StaffID
LEFT JOIN OnboardDepNotifyUsers onu on od.OnboardJobDepID = onu.DepartmentID
LEFT JOIN Users nu on onu.StaffID = nu.StaffID
LEFT JOIN USers UM
ON UM.StaffID = O.InterviewerID
LEFT JOIN Lookup LS
ON LS.LookupID = O.StatusID
LEFT JOIN Lookup LT
ON LT.LookupID = O.InterviewTypeID
WHERE O.OnboardingID = @TriggerID
END

--REQUISITION
IF lower(@TriggerArea) = 'fleet'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null  as [ClientID], null as [ContactID], M.ServicePartnerID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
U.UserID as [AssigneeID],null as CreatedBy,   UMU.UserID  as [ManagerUserID], null   as [ClientManagerUserID],
'frmFleet',null DocNo , LS.Value as [Status], LT.Value as [Type], null   as [Notes]
FROM FleetDetails M
LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
ON M.ServicePartnerID = S.EntityID
LEFT JOIN Lookup LS
ON LS.LookupID = M.StatusID
LEFT JOIN Lookup LT
ON LT.LookupID = M.ServiceInterval
LEFT JOIN Staff Stf
ON Stf.StaffID = M.DriverID
LEFT JOIN Users U
ON STF.StaffID = U.StaffID
LEFT JOIN Staff UM
ON UM.StaffID=M.FleetAdminID
LEFT JOIN Users UMU
ON UM.StaffID = UMU.StaffID
WHERE M.fleetID = @TriggerID
END

IF lower(@TriggerArea) = 'fleetfine'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null  as [ClientID], null as [ContactID], M.ServicePartnerID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
U.UserID as [AssigneeID],null as CreatedBy,  UMU.UserID  as [ManagerUserID], null   as [ClientManagerUserID],
'frmFleetFine',null DocNo , LS.Value as [Status], LT.Value as [Type], null   as [Notes]
FROM FleetFine FF
JOIN FleetDetails M
ON FF.FleetID = M.fleetID
LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
ON M.ServicePartnerID = S.EntityID
LEFT JOIN Lookup LS
ON LS.LookupID = FF.FineStatusID
LEFT JOIN Lookup LT
ON LT.LookupID = FF.FineTypeID
LEFT JOIN Staff Stf
ON Stf.StaffID = FF.DriverStaffID
LEFT JOIN Users U
ON STF.StaffID = U.StaffID
LEFT JOIN Staff UM
ON UM.StaffID=M.FleetAdminID
LEFT JOIN Users UMU
ON UM.StaffID = UMU.StaffID
WHERE FF.FleetFineID = @TriggerID
END

IF lower(@TriggerArea) = 'fleetclaim'
BEGIN
INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes])
SELECT DISTINCT @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
M.DivisionID, null  as [ClientID], null as [ContactID], M.ServicePartnerID as [SupplierID], S.InvoiceTo  as [SupplierContactID],
U.UserID as [AssigneeID],null as CreatedBy,  UMU.UserID  as [ManagerUserID], null   as [ClientManagerUserID],
'frmFleetClaim',null DocNo , LS.Value as [Status], LT.Value as [Type], null   as [Notes]
FROM FleetInsuranceClaim FC
JOIN FleetDetails M
ON FC.FleetID = M.fleetID
LEFT JOIN (SELECT EntityID, InvoiceTo  FROM Entity ) S
ON M.ServicePartnerID = S.EntityID
LEFT JOIN Lookup LS
ON LS.LookupID = FC.FleetClaimStatusID
LEFT JOIN Lookup LT
ON LT.LookupID = FC.FleetClaimTypeID
LEFT JOIN Staff Stf
ON Stf.StaffID = M.DriverID
LEFT JOIN Users U
ON STF.StaffID = U.StaffID
LEFT JOIN Staff UM
ON UM.StaffID=M.FleetAdminID
LEFT JOIN Users UMU
ON UM.StaffID = UMU.StaffID
WHERE FC.FleetInsuranceClaimID = @TriggerID
END

--ActionTasks
IF lower(@TriggerArea) = 'projectorlineitem' 
BEGIN
	INSERT INTO @Trigger ([TriggerArea],[TriggerID],[TriggerField],[TriggerValue],[TriggerUserID],[DivisionID],[ClientID],[ClientEntityContactID],[SupplierID],[SupplierEntityContactID],[AssigneeUserID],[CreatorUserID],[ManagerUserID],[ClientManagerUserID],[FormName],[DocNo], [DocStatus],[DocType],[DocNotes], [Address], [RequiresDelivery],[DeliveryAddress], [City], [Region], [Country], [PostalCode])
	SELECT DISTINCT  @TriggerArea, @TriggerID, @TriggerField, @TriggerValue, @TriggerUserID,
	null DefaultdivisionID ,Act.EntityID, null EntityContactID, null as [SupplierID], null as [SupplierContactID],
	null as AssignedTo,Act.CreatedBy as CreatorUserID, null  as [ManagerUserID], null as [ClientManagerUserID], 
	'frmapptdetails' as [FormName], Act.LineID as [DocNo], 
	LS.Value as [Status],
	ATT.Value as [Type], 
	'' Description, 
	A.[Address] as [Address],
	0 as [RequiresDelivery], A.[DeliveryAddress], A.City, A.Region, A.Country, A.Code 
	FROM AccMANUFACTURE_MATERIALS Act
	LEFT JOIN (SELECT EntityID, SalesConsID FROM Entity) E
		ON Act.EntityID = E.EntityID 
	LEFT JOIN Lookup LS 
		ON Act.Additional10 = LS.LookupID 
	LEFT JOIN Lookup ATT 
		ON Act.Additional9 = ATT.LookupID 
	LEFT JOIN (SELECT EntityID, MAx(EntityAddressID) as [EntityAddressID] FROM EntityAddress where AddressType like '%Phys%' or AddressType like '%deliver%' OR AddressType like '%street%' Group By EntityID ) EA
		ON E.EntityID = EA.EntityID 
	LEFT JOIN (SELECT EntityAddressID,[EntityID], (isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') + isnull(', ' + City,'') + isnull(', ' + Region,'')) as [Address] ,
				isnull(Address1,'') + isnull(' ' + Address2,'') + isnull(' ' + Address3,'') as [DeliveryAddress], City, Region, Country, Code 
				FROM EntityAddress ) A
		ON  EA.EntityAddressID = A.EntityAddressID 
	WHERE Act.LineID  = @TriggerID 
END

/*************************************************************************************************************************************************************************
--Filter based on whether or not there is a matching Process Flow rule for the passed record (also get message templates at the same time:
*************************************************************************************************************************************************************************/
DECLARE @ProcessFlow as TABLE
(
ProcessFlowID int,
ID bigint,
[MessageSubject] varchar(max),
[MessageContent] varchar(max),
[MessageBody] nvarchar(max),
[SMSBody] nvarchar(max),
[WhatsAppBody] nvarchar(max),
[ActionComments] varchar(max),
[CreatorEmail] varchar(500),
[CreatorCell] varchar(200),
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
[LinkedStaffEmail] varchar(500),
[LinkedStaffCell] varchar(200),
[AttachDocument] bit,
[BCCTo] VARCHAR(max),
ModuleID int,
[NotifyLinkedTicket] bit,
TriggerArea varchar(200),
TriggerID bigint,
AllwaysEmail varchar(5000)
)
INSERT INTO @ProcessFlow (ProcessFlowID, ID, [MessageSubject],[MessageContent], MessageBody,SMSBody,WhatsAppBody, ActionComments, AttachDocument ,BCCTo,ModuleID,NotifyLinkedTicket,AllwaysEmail)
SELECT
PF.ProcessFlowID,
T.ID,
DT.Subject,
'',
DT.Data,
CASE WHEN PF.SendSMS = 1 THEN  ST.Data WHEN PF.IsNotificationToUser = 1 THEN  STN.Data ELSE NULL END,
CASE WHEN PF.Iswhatsapp = 1 THEN WT.Data ELSE NULL END,
CASE WHEN PF.SendAction = 1 THEN  PF.ActionComments  ELSE null END,
isnull(PF.AttachDocument ,0),
DT.Bcc,
CASE WHEN DT.ModuleID IS NOT NULL THEN  DT.ModuleID
WHEN ST.ModuleID IS NOT NULL THEN  ST.ModuleID
WHEN WT.ModuleID IS NOT NULL THEN  WT.ModuleID
WHEN STN.ModuleID IS NOT NULL THEN  STN.ModuleID ELSE 0 END as ModuleID,
isnull(PF.NotifyLinkedTicket ,0),
PF.AllwaysEmail
FROM @Trigger T
JOIN (select * from ProcessFlow where ((@enableTypeConfig = 1 AND @TriggerField = 'Status' AND TriggerTypeID = @TriggerTypeID) OR TriggerTypeID IS NULL)) PF
ON T.TriggerArea = PF.TriggerArea
and T.TriggerField = PF.Triggerfield
AND (ISNULL(PF.TriggerValue,'') = '' OR (T.TriggerValue = PF.TriggerValue))
AND (T.DivisionID = PF.DivisionID OR PF.DivisionID = 0)
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 6) DT
ON PF.EmailTemplateID = DT.ID
AND isnull(PF.SendEmail,0) = 1
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 5) ST
ON PF.SMSTemplateID = ST.ID
AND isnull(PF.SendSMS,0) = 1
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 5) STN
ON PF.SMSTemplateID = STN.ID
AND isnull(PF.IsNotificationToUser,0) = 1
LEFT JOIN (SELECT * FROM DocumentTemplate where TemplateType = 7) WT
ON PF.WhatsAppTemplateID = WT.ID
AND isnull(PF.Iswhatsapp,0) = 1
WHERE PF.ProcessFlowID is not null
AND ISNULL(PF.InActive,1) = 0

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
--UPDATE @ProcessFlow
--SET [EmailMessageBody]= replace( [EmailMessageBody],'<%content%>', replace(isnull(EmailMessageContent,''), char(13), '<BR>'))
--Client tags
UPDATE @ProcessFlow
SET
[CreatorEmail] = CR.Email,
[CreatorCell] = CR.Cell,
[ClientEmail] = ISNULL(EC.Email,E.Email),
[ClientCell] = EC.Cell,
[SupplierEmail] = ISNULL(SEC.Email,S.email),
[SupplierCell] = SEC.Cell,
[AssigneeEmail] = UA.Email,
[AssigneeCell] = UA.Cell,
[ManagerEmail] = UM.Email,
[ManagerCell] = UM.Cell,
[ClientManagerEmail] = USR.Email,
[ClientManagerCell] =USR.Cell,
[LinkedStaffEmail] = LSTF.Email,
[LinkedStaffCell] =LSTF.Cell,
[TriggerArea] = T.TriggerArea,
[TriggerID] = T.TriggerID,
[ActionComments] =
replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(isnull([ActionComments],'')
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
LEFT JOIN ( SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
FROM Users U
LEFT JOIN (SELECT StaffID, Cell , isnull(BusinessEmail,Email) Email FROM Staff) S
ON U.StaffID = S.StaffID
) UA
ON T.AssigneeUserID = UA.UserID
LEFT JOIN ( SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
FROM Users U
LEFT JOIN (SELECT StaffID, Cell , isnull(BusinessEmail,Email) Email FROM Staff) S
ON U.StaffID = S.StaffID
WHERE lower(@TriggerArea) <> 'onboarding'

--ugly hack for onboarding
UNION ALL
SELECT StaffDetailsID, isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], EmailAddress ,TelNumber1 FROM StaffDetails WHERE lower(@TriggerArea) = 'onboarding' 
) CR
ON T.CreatorUserID  = CR.UserID
LEFT JOIN ( SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
FROM Users U
LEFT JOIN (SELECT StaffID, Cell , isnull(BusinessEmail,Email) Email FROM Staff) S
ON U.StaffID = S.StaffID
) UM
ON T.ManagerUserID  = UM.UserID
LEFT JOIN ( SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
FROM Users U
LEFT JOIN (SELECT StaffID, Cell , isnull(BusinessEmail,Email) Email FROM Staff) S
ON U.StaffID = S.StaffID
) USR
ON T.ClientManagerUserID  = USR.UserID
LEFT JOIN ( SELECT UserID,isnull( Firstname,'') + ' ' + isnull(surname,'') as [User], S.Email, S.Cell
FROM Users U
LEFT JOIN (SELECT StaffID, Cell , isnull(BusinessEmail,Email) Email FROM Staff) S
ON U.StaffID = S.StaffID
) LSTF
ON T.LinkedStaffUserID  = LSTF.UserID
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

DECLARE @CUrrentDate as datetime
set @CUrrentDate = GETDATE()

/*************************************************************************************************************************************************************************
--Create Actions:
*************************************************************************************************************************************************************************/
INSERT INTO Activity( AddedByID, DivID, DateAdded,EntityId,  EntityContactID, Comments,CommentsNextAction, DateAction, DateNextAction,ActionSectionID,ActivityOutcomeID, ActivityTypeID, UserID)
SELECT Distinct  @TriggerUserID, T.DivisionID, @CUrrentDate, T.ClientID, T.ClientEntityContactID, P.ActionComments, '' ,
DateAdd(Hour, isnull(PF.ActionDelayHours,0),@CUrrentDate),
DateAdd(Hour, isnull(PF.ActionDelayHours,0),@CUrrentDate),
PF.ActionGroupID,PF.ActionStatusID,PF.ActionTypeID,  
CASE PF.ActionAssignee
WHEN -1 THEN @TriggerUserID
WHEN -2 THEN T.AssigneeUserID
WHEN -3 THEN T.ManagerUserID
WHEN -4 THEN T.ClientManagerUserID
ELSE PF.ActionAssignee END AS [Assignee]
FROM @ProcessFlow P
JOIN @Trigger T
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
WHERE isnull(PF.SendAction,0) = 1


/*************************************************************************************************************************************************************************
--Create Reminders:
*************************************************************************************************************************************************************************/
INSERT INTO Reminders (ReminderDate, MinsBeforeRemind, UserID, CreatedBy, [Subject], CreatedFromForm, CreatedFromID )
SELECT distinct
DateAdd(hour, isnull(PF.ReminderDelayHours,0),@CUrrentDate),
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
JOIN @Trigger T
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
WHERE isnull(PF.SendReminder ,0) = 1


/*************************************************************************************************************************************************************************
--If document is to be attached, create the record to use in the BulkStatement table :
*************************************************************************************************************************************************************************/
INSERT INTO BulkStatement (Params, DocID, DocType, [Sent], Email)
SELECT
'/Doctype '+ T.TriggerArea  + ' /DocID '+ convert(varchar, T.TriggerID ) +' /Verb Save /DivID '+ convert(varchar,T.DivisionID)  +' /filename ' + Case T.FormName WHEN 'frmLeaveRequest' THEN U.Name ELSE E.Company END  + '_' + replace(@TriggerArea,' ','_')  + '_' + convert(varchar,T.DocNo) + '_'  + convert(varchar,@CUrrentDate,112)  + '.pdf' + ' /userid ' + Convert(VARCHAR,ISNULL(T.TriggerUserID,0)),
T.TriggerID,
null as [DocType],
null as [Sent],
null as [Email]
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
LEFT JOIN (SELECT EntityID, replace(replace(replace(replace(Company,' ','_'), '/', ''),'\',''),'.','') as [Company] FROM Entity) E
ON isnull(T.ClientID, T.SupplierID) = E.EntityID
LEFT JOIN (SELECT UserID, replace(replace(replace(replace(isnull(FirstName,'') + isnull(Surname,''),' ','_'), '/', ''),'\',''),'.','') as [Name] FROM Users) U
ON U.UserID = T.AssigneeUserID
WHERE isnull(P.AttachDocument,0) = 1


/*************************************************************************************************************************************************************************
--Finally, save to the ServiceMessage table for collection by the Fusion Unified Service:
*************************************************************************************************************************************************************************/

DECLARE @MessageList as TABLE
(
MessageType int,
SendEmail bit,
SendSMS bit,
SendWhatsApp bit,
SendAPI BIT,
SendTo varchar(max),
SentFrom varchar(max),
MessageSubject varchar(max),
MessageBody  nvarchar(max),
DateCreated datetime,
SendViaService bit,
CreatedByUserID int,
AttachDocument bit,
AttachmentFiles varchar(max),
BccTo varchar(max),
ModuleID int,
TemplateName varchar(max),
TemplateID int,
DocID bigint,
DocType varchar(max),
SendNotification bit,
ProcessFlowID int,
TriggerValueID int
)

DECLARE @FromDisplayName varchar(500)
set @FromDisplayName = (select SettingValue from SystemSetting where SettingName = 'PROCESSFLOW_EMAIL_DISPLAY_NAME')

--EMAILS
INSERT INTO @MessageList (MessageType,SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService, CreatedByUserID, AttachDocument, AttachmentFiles,BccTo,ModuleID,TemplateName,TemplateID,DocID,DocType,SendNotification,TriggerValueID)
SELECT DISTINCT 
	ST.[Type],
	1 as [SendEmail],  
	0 as [SendSMS],  
	0 as [SendWhatsApp], 
	ST.Email  as [SendTo], 
	@FromDisplayName as [SentFrom],
	P.MessageSubject as MessageSubject, 
	P.MessageBody,
	@CUrrentDate as DateCreated, 
	PF.SendViaService,
	@TriggerUserID as CreatedByUserID, 
	P.AttachDocument as AttachDocument,
	'' as AttachmentFiles,
	P.BCCTo,
	P.ModuleID,
	DT.UniqueTemplateName as TemplateName,
	DT.ID,
	T.TriggerID,
	T.DocType,
	0 as [SendNotification],
	PF.TempID
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate DT
ON PF.EmailTemplateID = DT.ID
LEFT JOIN (SELECT EntityID, replace(replace(replace(replace(Company,' ','_'), '/', ''),'\',''),'.','') as [Company] FROM Entity) E
ON isnull(T.ClientID, T.SupplierID) = E.EntityID
LEFT JOIN (
SELECT 1 [Type],ID, CreatorEmail as [Email], CreatorCell as [Cell], 1 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 2 [Type],ID, ClientEmail as [Email], ClientCell as [Cell], 0 as [SendToCreator], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 3 [Type],ID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 4 [Type],ID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 5 [Type],ID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 6 [Type],ID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT 7 [Type],ID, isnull(TRAS.BusinessEmail,TRAS.Email) as [Email], TRAS.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],1 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN TicketReportAssignee TRA ON PFF.TriggerID = TRA.TicketID
JOIN Staff TRAS ON TRA.AssigneeID = TRAS.StaffID
where PFF.TriggerArea = 'Ticket'
UNION ALL
SELECT 8 [Type],ID, Item as [Email], null as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],1 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff] 
FROM @ProcessFlow PFF
CROSS APPLY SplitString(AllwaysEmail, ';')
UNION ALL
SELECT 9 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],1 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder1,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 10 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],1 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder2,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 11 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],1 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder3,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 12 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],1 as [SendToUser4],0 as [SendToUser5] ,0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder4,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 13 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],1 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder5,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 14 [Type],ID, LinkedStaffEmail as [Email], LinkedStaffCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [EmailTo],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],1 as [SendToLinkedStaff]  FROM @ProcessFlow
) ST
ON  ST.ID  = T.ID
AND (
(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.SendToCreator,0) =1 )
OR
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
(isnull(PF.[SendToNotifyUsers],0) =1 AND isnull(ST.[SendToNotifyUsers],0) =1)
OR
(isnull(PF.AllwaysEmail,'') != '' AND isnull(ST.[EmailTo],0) =1)
OR
(isnull(PF.[SendToUser1],0) =1 AND isnull(ST.[SendToUser1],0) =1)
OR
(isnull(PF.[SendToUser2],0) =1 AND isnull(ST.[SendToUser2],0) =1)
OR
(isnull(PF.[SendToUser3],0) =1 AND isnull(ST.[SendToUser3],0) =1)
OR
(isnull(PF.[SendToUser4],0) =1 AND isnull(ST.[SendToUser4],0) =1)
OR
(isnull(PF.[SendToUser5],0) =1 AND isnull(ST.[SendToUser5],0) =1)
OR
(isnull(PF.[SendToLinkedStaff],0) =1 AND isnull(ST.[SendToLinkedStaff],0) =1)
)
WHERE PF.SendEmail = 1
AND isnull(ST.Email,'') like '%@%.%' OR P.BCCTo LIKE '%@%.%'


INSERT INTO @MessageList (MessageType,SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService, CreatedByUserID, AttachDocument, AttachmentFiles,BccTo,ModuleID,TemplateName,TemplateID,DocID,DocType,SendNotification,TriggerValueID)
SELECT  ST.[Type],1 as [SendEmail],  0 as [SendSMS],  0 as [SendWhatsApp], ST.Email  as [SendTo], @FromDisplayName as [SentFrom],
P.MessageSubject as MessageSubject, P.MessageBody, @CUrrentDate as DateCreated, PF.SendViaService,@TriggerUserID as CreatedByUserID, P.AttachDocument as AttachDocument,
'' as AttachmentFiles,
P.BCCTo,P.ModuleID,DT.UniqueTemplateName as TemplateName,DT.ID,T.TriggerID,T.TriggerArea,0 as [SendNotification], PF.TempID
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate DT
ON PF.EmailTemplateID = DT.ID
LEFT JOIN (
select DISTINCT 8 [Type],act.ActivityID as ID, isnull(sss.BusinessEmail,sss.Email) Email from Activity act join Tickets ttt on act.TicketID = ttt.ticketID join Users uuu on ttt.userID = uuu.UserID join Staff sss on uuu.StaffID = sss.StaffID
UNION ALL
select DISTINCT 9 [Type],act.ActivityID as ID, isnull(sss.BusinessEmail,sss.Email) Email from Activity act join TicketReportAssignee taa on act.TicketID = taa.ticketID join Staff sss on taa.AssigneeID = sss.StaffID
) ST
ON  ST.ID  = T.TriggerID
WHERE PF.SendEmail = 1 AND ISNULL(P.NotifyLinkedTicket,0) = 1
AND ST.Email IS NOT NULL AND (isnull(ST.Email,'') like '%@%.%' OR P.BCCTo LIKE '%@%.%')

--SMS
INSERT INTO @MessageList (MessageType,SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService ,CreatedByUserID,ModuleID,TemplateName,TemplateID,DocID,DocType,AttachDocument,AttachmentFiles,SendNotification,TriggerValueID)
SELECT ST.[Type],0 as [SendEmail],  1 as [SendSMS],  0 as [SendWhatsApp], ST.Cell  as [SendTo], null as [SentFrom],
P.MessageSubject, P.SMSBody , @CUrrentDate, PF.SendViaService, @TriggerUserID ,
P.ModuleID, SST.UniqueTemplateName as TemplateName,SST.ID,T.TriggerID,T.TriggerArea,0,'',0 as [SendNotification], PF.TempID
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate SST
ON PF.SMSTemplateID = SST.ID
LEFT JOIN (
SELECT DISTINCT 1 [Type],ID, CreatorEmail as [Email], CreatorCell as [Cell], 1 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 2 [Type],ID, ClientEmail as [Email], ClientCell as [Cell], 0 as [SendToCreator], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 3 [Type],ID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 4 [Type],ID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 5 [Type],ID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 6 [Type],ID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 7 [Type],ID, isnull(TRAS.BusinessEmail,TRAS.Email) as [Email], TRAS.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],1 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN TicketReportAssignee TRA ON PFF.TriggerID = TRA.TicketID
JOIN Staff TRAS ON TRA.AssigneeID = TRAS.StaffID
where PFF.TriggerArea = 'Ticket'
UNION ALL
SELECT 9 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],1 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder1,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 10 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],1 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder2,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 11 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],1 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder3,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 12 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],1 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder4,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 13 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],1 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder5,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT DISTINCT 14 [Type],ID, LinkedStaffEmail as [Email], LinkedStaffCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],1 as [SendToLinkedStaff]  FROM @ProcessFlow
) ST
ON  ST.ID  = T.ID
AND (
(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.SendToCreator,0) =1 )
OR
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
(isnull(PF.[SendToNotifyUsers],0) =1 AND isnull(ST.[SendToNotifyUsers],0) =1)
OR
(isnull(PF.[SendToUser1],0) =1 AND isnull(ST.[SendToUser1],0) =1)
OR
(isnull(PF.[SendToUser2],0) =1 AND isnull(ST.[SendToUser2],0) =1)
OR
(isnull(PF.[SendToUser3],0) =1 AND isnull(ST.[SendToUser3],0) =1)
OR
(isnull(PF.[SendToUser4],0) =1 AND isnull(ST.[SendToUser4],0) =1)
OR
(isnull(PF.[SendToUser5],0) =1 AND isnull(ST.[SendToUser5],0) =1)
OR
(isnull(PF.[SendToLinkedStaff],0) =1 AND isnull(ST.[SendToLinkedStaff],0) =1)
)
WHERE PF.SendSMS  = 1
AND  len(isnull(ST.Cell,'')) > 9



--Notification
INSERT INTO @MessageList (MessageType,SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService ,CreatedByUserID,ModuleID,TemplateName,TemplateID,DocID,DocType,AttachDocument,AttachmentFiles,SendNotification,ProcessFlowID,TriggerValueID)
SELECT 14,0 as [SendEmail],  0 as [SendSMS],  0 as [SendWhatsApp], null as [SendTo], null as [SentFrom],
P.MessageSubject, P.SMSBody , @CUrrentDate, PF.SendViaService, @TriggerUserID ,
P.ModuleID, SST.UniqueTemplateName as TemplateName,SST.ID,T.TriggerID,T.TriggerArea,0,'',1 as [SendNotification],PF.ProcessFlowID, PF.TempID
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate SST
ON PF.SMSTemplateID = SST.ID
WHERE PF.IsNotificationToUser  = 1
AND PF.SMSTemplateID IS NOT NULL

--Whatsapp
INSERT INTO @MessageList (MessageType,SendEmail, SendSMS,SendWhatsApp, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated,SendViaService ,CreatedByUserID,ModuleID,TemplateName,TemplateID,DocID,DocType,AttachDocument,AttachmentFiles,TriggerValueID)
SELECT ST.[Type],0 as [SendEmail],  0 as [SendSMS],  1 as [SendWhatsApp], ST.Cell  as [SendTo], null as [SentFrom],
P.MessageSubject, P.WhatsAppBody , @CUrrentDate, PF.SendViaService, @TriggerUserID ,
P.ModuleID, WT.UniqueTemplateName as TemplateName,WT.ID,T.TriggerID,T.TriggerArea,0,'', PF.TempID
FROM @Trigger T
JOIN (SELECT * FROM @ProcessFlow) P
ON T.ID = P.ID
JOIN (SELECT * FROM ProcessFlow) PF
ON P.ProcessFlowID = PF.ProcessFlowID
LEFT JOIN DocumentTemplate WT
ON PF.WhatsAppTemplateID = WT.ID
LEFT JOIN (
SELECT DISTINCT 1 [Type],ID, CreatorEmail as [Email], CreatorCell as [Cell], 1 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 2 [Type],ID, ClientEmail as [Email], ClientCell as [Cell], 0 as [SendToCreator], 1 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 3 [Type],ID, SupplierEmail as [Email], SupplierCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  1 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 4 [Type],ID, AssigneeEmail  as [Email], AssigneeCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 1 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 5 [Type],ID, ManagerEmail as [Email], ManagerCell as [Cell], 0 as [SendToCreator], 0 as[SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 1 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 6 [Type],ID, ClientManagerEmail as [Email], ClientManagerCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 1 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   FROM @ProcessFlow
UNION ALL
SELECT DISTINCT 7 [Type],ID, isnull(TRAS.BusinessEmail,TRAS.Email) as [Email], TRAS.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],1 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   
FROM @ProcessFlow PFF
JOIN TicketReportAssignee TRA ON PFF.TriggerID = TRA.TicketID
JOIN Staff TRAS ON TRA.AssigneeID = TRAS.StaffID
where PFF.TriggerArea = 'Ticket'
UNION ALL
SELECT 9 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],1 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder1,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 10 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],1 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder2,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 11 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],1 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder3,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 12 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],1 as [SendToUser4],0 as [SendToUser5],0 as [SendToLinkedStaff]   
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder4,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT 13 [Type],ID, isnull(S.BusinessEmail,S.Email) as [Email], S.Cell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],1 as [SendToUser5],0 as [SendToLinkedStaff]  
FROM @ProcessFlow PFF
JOIN (select ProjectID,StaffID from ProjectManagers where ISNULL(isStakeHolder5,0) = 1) PM ON PFF.TriggerID = PM.ProjectID
JOIN Staff S ON PM.StaffID = S.StaffID
where PFF.TriggerArea = 'Project'
UNION ALL
SELECT DISTINCT 14 [Type],ID, LinkedStaffEmail as [Email], LinkedStaffCell as [Cell], 0 as [SendToCreator], 0 as [SendToClient],  0 as [SendToSupplier], 0 as [SendToAssignee], 0 as [SendToManager], 0 as [SendToClientManager],0 as [SendToNotifyUsers],0 as [SendToUser1],0 as [SendToUser2],0 as [SendToUser3],0 as [SendToUser4],0 as [SendToUser5],1 as [SendToLinkedStaff]  FROM @ProcessFlow
) ST
ON  ST.ID  = T.ID
AND (
(isnull(PF.[SendToCreator],0) = 1 AND isnull(ST.SendToCreator,0) =1 )
OR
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
(isnull(PF.[SendToNotifyUsers],0) =1 AND isnull(ST.[SendToNotifyUsers],0) =1)
OR
(isnull(PF.[SendToUser1],0) =1 AND isnull(ST.[SendToUser1],0) =1)
OR
(isnull(PF.[SendToUser2],0) =1 AND isnull(ST.[SendToUser2],0) =1)
OR
(isnull(PF.[SendToUser3],0) =1 AND isnull(ST.[SendToUser3],0) =1)
OR
(isnull(PF.[SendToUser4],0) =1 AND isnull(ST.[SendToUser4],0) =1)
OR
(isnull(PF.[SendToUser5],0) =1 AND isnull(ST.[SendToUser5],0) =1)
OR
(isnull(PF.[SendToLinkedStaff],0) =1 AND isnull(ST.[SendToLinkedStaff],0) =1)
)
WHERE PF.Iswhatsapp = 1
AND  len(isnull(ST.Cell,'')) > 9

--API
INSERT INTO @MessageList (SendAPI, SendTo,TriggerValueID)
SELECT
1 AS SendAPI,
PF.ApiURL as [SendTo],
PF.TempID
FROM @Trigger T
JOIN @ProcessFlow P
ON T.ID = P.ID
JOIN ProcessFlow PF
ON P.ProcessFlowID = PF.ProcessFlowID
WHERE PF.SendAPI = 1


select Distinct * from @MessageList
GO