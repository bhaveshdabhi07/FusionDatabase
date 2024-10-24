SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_TabletApp_JobsList] (@StaffID INT, @IsAdmin INT)
AS
/***************************************************************************
Created by	:	Dylan Auton
Created date	:	2018/09/27
Last modified by:	Dylan Auton
Last modified	:	2018/09/27

***************************************************************************/
--DECLARE @StaffID INT
--DECLARE @IsAdmin INT

--SET @StaffID = 1
--SET @IsAdmin = 1

SELECT distinct
P.ProjectID AS job_id,
P.ProjectID AS number,
COALESCE(e.Company,'')  AS company,
COALESCE(P.ProjectName ,'')   AS name,
COALESCE(P.ClientPO,'') AS client_order,
COALESCE(projectstatus.Value,'')   AS job_status,
COALESCE(projecttype.Value ,'')  AS job_type,
COALESCE( P.EntityID ,'') AS company_id,
COALESCE(e.Company,'')   AS customer_name,
COALESCE( u.Username,'')  AS technician_name,
COALESCE( u.UserID,'')  AS technician_id,
COALESCE(P.EntityContactID,'')   AS contact_id,
COALESCE(ec.FirstName + ' ' + ec.Surname,'')   AS contact_person,
P.DateAdded  AS job_date,
COALESCE(P.OrderNumber,'')   AS order_number,
P.CustomerDueDate  AS due_date,
COALESCE(P.Sites,'')   AS site_name,
COALESCE(P.ProjectNotes,'')   AS details,
COALESCE( P.CompletionNotes,'')  AS completion_notes,
P.DateAdded AS created_date,
P.DateModified AS modified_date,
P.DateStart AS [start_date],
P.DateEnd AS end_date,
P.GpsLocation AS location,
P.ticketID as ticket_id,
COALESCE(e.Company,'')  AS company_name,
ea.Address1+' , '+ea.City+' , ' +ea.Region+' , '+ea.Country as physical_address,
ea.Address5 as gps_address,
projecttype.Colour as color
FROM Projects P
LEFT JOIN Entity e
ON P.EntityID = e.EntityID
LEFT JOIN EntityContact ec
ON P.EntityContactID = ec.EntityContactID
LEFT JOIN Users u
ON P.technicianID = u.UserID
LEFT JOIN Lookup projectstatus
ON P.ProjectStateID = projectstatus.LookupID
LEFT JOIN Lookup projecttype
ON P.ProjectTypeID = projecttype.LookupID
LEFT JOIN EntityAddress ea
ON e.EntityID = ea.EntityID

LEFT JOIN JobTechnician JT
ON JT.ProjectID = P.ProjectID AND JT.IsEngineer IS NULL
AND JT.StaffID = @StaffID
LEFT JOIN Users SU 
ON SU.StaffID = @StaffID
LEFT JOIN LookupUsers LU
ON LU.LookupID = Projectstatus.LookupID 
AND Lu.UserID = SU.UserID

where 
P.isJob = 1 
AND ISNULL(P.IsInActive,0) = 0
AND (JT.JobTechnicianID IS NOT NULL OR @ISAdmin = 1)
AND LU.LookupUserID IS NOT NULL
AND (ea.AddressType='Physical' or ea.AddressType='Physical Address')

GO