SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_TabletAPP_GetJobDetailsList]
AS
SELECT distinct
c.ProjectID AS job_id,
c.ProjectID AS number,
COALESCE(e.Company,'')  AS company,
COALESCE(c.ProjectName ,'')   AS name,
COALESCE(c.ClientPO,'') AS client_order,
COALESCE(projectstatus.Value,'')   AS job_status,
COALESCE(projecttype.Value ,'')  AS job_type,
COALESCE( c.EntityID ,'') AS company_id,
COALESCE(e.Company,'')   AS customer_name,
COALESCE( u.Username,'')  AS technician_name,
COALESCE( u.UserID,'')  AS technician_id,
COALESCE(c.EntityContactID,'')   AS contact_id,
COALESCE(ec.FirstName + ' ' + ec.Surname,'')   AS contact_person,
c.DateAdded  AS job_date,
COALESCE(c.OrderNumber,'')   AS order_number,
c.CustomerDueDate  AS due_date,
COALESCE(c.Sites,'')   AS site_name,
COALESCE(c.ProjectNotes,'')   AS details,
COALESCE( c.CompletionNotes,'')  AS completion_notes,
(CASE
WHEN c.IsInActive = 1 THEN 0
ELSE 1
END) AS active,
c.DateAdded AS created_date,
c.DateModified AS modified_date,
c.DateStart AS [start_date],
c.DateEnd AS end_date,
c.GpsLocation AS location,
c.ticketID as ticket_id,
COALESCE(e.Company,'')  AS company_name,
ea.Address1+' , '+ea.City+' , ' +ea.Region+' , '+ea.Country as physical_address,
ea.Address5 as gps_address,
projecttype.Colour as color
FROM Projects c
LEFT JOIN Entity e
ON c.EntityID = e.EntityID
LEFT JOIN EntityContact ec
ON c.EntityContactID = ec.EntityContactID
LEFT JOIN Users u
ON c.technicianID = u.UserID
LEFT JOIN Lookup projectstatus
ON c.ProjectStateID = projectstatus.LookupID
LEFT JOIN Lookup projecttype
ON c.ProjectTypeID = projecttype.LookupID
LEFT JOIN EntityAddress ea
ON e.EntityID=ea.EntityID
where c.isJob=1 and (( (ea.AddressType='Physical'or ea.AddressType='Physical Address'))  )

GO