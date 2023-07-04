SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_CHECKLIST_REPORT]
@Start AS INT,
@Length AS INT,
@SortColumn as int ,
@SortDir as Nvarchar(max),
@ClientName as varchar(5000),
@Modules as Nvarchar(max),
@ChecklistIDs as Nvarchar(max),
@QuestionType as varchar(5000),
@Question as varchar(5000),
@Result as varchar(50),
@DocNo as varchar(50)
as

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-03-07
Last modified by  :     Mubin Saiyed
Last modified     :     Fleet Inspection changes added
Comments          :     

***************************************************************************/

if @Start IS NULL Set @Start = 0

if @Length = 0 Set @Length = 2147483647

if @SortDir IS NULL Set @SortDir = 'desc'

if @SortColumn IS NULL Set @SortColumn = 0

SELECT outtbl.* into #tmptbl
FROM (
	SELECT
	COUNT (*) OVER () AS ROW_COUNT,
	ROW_NUMBER() OVER (ORDER BY
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 0 THEN B.ChecklistID END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 0 THEN B.ChecklistID END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 1 THEN B.Module END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 1 THEN B.Module END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 2 THEN B.DocumentNo END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 2 THEN B.DocumentNo END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 3 THEN B.ClientName END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 3 THEN B.ClientName END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 4 THEN B.QuestionType END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 4 THEN B.QuestionType END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 5 THEN B.Question END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 5 THEN B.Question END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 6 THEN B.Result END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 6 THEN B.Result END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 7 THEN B.Comments END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 7 THEN B.Comments END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 8 THEN B.CreatedByName END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 8 THEN B.CreatedByName END desc,
	CASE WHEN @SortDir = 'asc' AND @SortColumn = 9 THEN B.DateCreated END,
	CASE WHEN @SortDir = 'desc' AND @SortColumn = 9 THEN B.DateCreated END desc
	--DateCreated
	) AS [Key],*
	FROM 
	( 
		select jchecklist.ChecklistID,
		ISNULL(e.Company,'') as ClientName,
		jchecklist.Module,
		jchecklist.DocumentNo,
		jchecklist.EntityID,
		jchecklist.QuestionType,
		jchecklist.Question,
		jchecklist.Result,
		jchecklist.Comments,
		jchecklist.CreatedByName,
		jchecklist.DateCreated
		from 
		(
			select 
			jc.JobChecklistID as ChecklistID,
			(CASE WHEN jc.TicketID IS NOT NULL AND ISNULL(t.IsMiTask,0) = 0 THEN 'Ticket'
			WHEN jc.TicketID IS NOT NULL AND ISNULL(t.IsMiTask,0) = 1 THEN 'Task'
			WHEN jc.JobID IS NOT NULL AND ISNULL(p.isJob,0) = 0 THEN 'Project'
			WHEN jc.JobID IS NOT NULL AND ISNULL(p.isJob,0) = 1 THEN 'Job'
			WHEN jc.LeadID IS NOT NULL AND ISNULL(ld.isDeal,0) = 0 THEN 'Lead'
			WHEN jc.LeadID IS NOT NULL AND ISNULL(ld.isDeal,0) = 1 THEN 'Deal'
			WHEN jc.AppointmentID IS NOT NULL THEN 'Appointment'
			WHEN jc.StaffID IS NOT NULL THEN 'Staff'
			WHEN jc.QuoteID IS NOT NULL THEN 'Quote'
			WHEN jc.ActivityID IS NOT NULL THEN 'Action'
			WHEN jc.StaffDetailID IS NOT NULL THEN 'Onboard'
			WHEN jc.InvoiceID IS NOT NULL THEN 'Invoice'
			WHEN jc.StaffDisciplinaryID IS NOT NULL THEN 'Disciplinary'
			WHEN jc.MachineID IS NOT NULL THEN 'Machine'
			WHEN jc.CourseID IS NOT NULL THEN 'LMS'
			WHEN jc.FleetInspectionHistoryID IS NOT NULL THEN 'FleetInspection'
			ELSE '' END) as Module,
			
			(CASE WHEN jc.TicketID IS NOT NULL THEN Convert(varchar(50),jc.TicketID)
			WHEN jc.JobID IS NOT NULL THEN Convert(varchar(50),jc.JobID)
			WHEN jc.LeadID IS NOT NULL THEN Convert(varchar(50),jc.LeadID)
			WHEN jc.AppointmentID IS NOT NULL THEN Convert(varchar(50),jc.AppointmentID)
			WHEN jc.StaffID IS NOT NULL THEN Convert(varchar(50),jc.StaffID)
			WHEN jc.QuoteID IS NOT NULL THEN Convert(varchar(50),jc.QuoteID)
			WHEN jc.ActivityID IS NOT NULL THEN Convert(varchar(50),jc.ActivityID)
			WHEN jc.FleetInspectionHistoryID IS NOT NULL THEN Convert(varchar(50),fd.ObjectID)
			ELSE '' END) as DocumentNo,
			
			(CASE WHEN jc.TicketID IS NOT NULL THEN t.EntityID
			WHEN jc.JobID IS NOT NULL THEN p.EntityID
			WHEN jc.LeadID IS NOT NULL THEN ld.EntityID
			WHEN jc.AppointmentID IS NOT NULL THEN ap.EntityID
			WHEN jc.StaffID IS NOT NULL THEN null
			WHEN jc.QuoteID IS NOT NULL THEN q.EntityID
			WHEN jc.ActivityID IS NOT NULL THEN act.EntityID
			ELSE null END) as EntityID,
			
			l.Value as QuestionType,
			jc.Questions as Question,
			(CASE WHEN ISNULL(jc.IsYes,0) = 1 THEN 'Yes'
			WHEN ISNULL(jc.isNo,0) = 1 THEN 'No'
			ELSE '' END) as Result,
			jc.Comments,
			jc.CreatedBy,
			u.FirstName + ' ' + u.Surname as CreatedByName,
			jc.DateCreated
			from JobChecklist jc
			LEFT JOIN (select ticketid,EntityID,IsMiTask from TICKETS) t on jc.TicketID = t.ticketID
			LEFT JOIN (select ProjectID,EntityID,isJob from Projects) p on jc.JobID = p.ProjectID
			LEFT JOIN (select LeadID,EntityID,isDeal from LeadDetails) ld on jc.LeadID = ld.LeadID
			LEFT JOIN (select AppointmentID,EntityID from Appointment) ap on jc.AppointmentID = ap.AppointmentID
			LEFT JOIN (select DocID,EntityID from COST_ESTIMATE_MASTER) q on jc.QuoteID = q.DocID
			LEFT JOIN (select ActivityID,EntityID from Activity) act on jc.ActivityID = act.ActivityID
			LEFT JOIN (select fc.FleetInspectionHistoryID,fd.ObjectID from FleetInspectionHistory fc join 
						FleetDetails fd on fc.FleetID=fd.fleetID) fd on jc.FleetInspectionHistoryID = fd.FleetInspectionHistoryID
			LEFT JOIN Lookup l on jc.checklistTypeID = l.LookupID
			LEFT JOIN Users u on jc.CreatedBy = u.UserID
		) jchecklist
		left join Entity e on jchecklist.EntityID = e.EntityID
		where
		(@ClientName IS NULL OR e.Company LIKE '%'+@ClientName+'%') AND
		(@QuestionType IS NULL OR jchecklist.QuestionType LIKE '%'+@QuestionType+'%') AND
		(@Modules = '0' OR CharIndex(','+convert(varchar,jchecklist.Module)+',',','+@Modules+',')>0) AND
		(@ChecklistIDs = '0' OR CharIndex(','+convert(varchar,jchecklist.ChecklistID)+',',','+@ChecklistIDs+',')>0) AND
		(@DocNo IS NULL OR jchecklist.DocumentNo LIKE '%'+@DocNo+'%') AND
		(@Question IS NULL OR jchecklist.Question LIKE '%'+@Question+'%') AND
		(@Result IS NULL OR jchecklist.Result LIKE '%'+@Result+'%')
	) B
) outtbl

SELECT C.*
FROM #tmptbl C
WHERE C.[Key] > @Start AND (C.[Key] <= (@length + @Start) OR @Length = -1)
GO