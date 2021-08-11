SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_Linked_Activities] (
	@DocID bigint,
	@DocType varchar(5000),
	@Filter int,
	@Type varchar(5000),
	@FromDate datetime,
	@ToDate datetime
)
AS 
/***************************************************************************
Created by        :    
Created date      :     
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/07/21
Note			  :	    Resolved loading issue of linked activities
***************************************************************************/
Begin

Declare @LinkedActivities Table
(
	DocID bigint,
	DocType varchar(5000)
)

insert into @LinkedActivities
select aa.DocID,aa.DocType from
(select ToDocID as DocID,ToDocType as DocType from LinkedActivities
where 
FromDocID = @DocID
AND FromDocType = @DocType

UNION ALL

select FromDocID as DocID,FromDocType as DocType from LinkedActivities
where 
ToDocID = @DocID
AND ToDocType = @DocType) aa


Declare @ActivitiesList Table
(
	[key] varchar(5000),
	DivID int,
	Division varchar(5000),
	DateCreated datetime,
	Type varchar(5000),
	SubType varchar(5000),
	Description nvarchar(max),
	Subject nvarchar(max),
	Assignee nvarchar(max),
	Next_Date varchar(500),
	Status varchar(500),
	Created_By varchar(500),
	EntityID int,
	EntityContactID int,
	EntityContactIDStr nvarchar(max),
	ID bigint,
	StartDate datetime,
	EndDate datetime,
	AssignedTo int,
	CreatedBy int,
	JobDepartment int,
	StaffImage nvarchar(max),
	Firstname varchar(5000),
	Surname varchar(5000),
	ContIDStr varchar(5000)
)


SET NOCOUNT ON
DECLARE @TempDocID nvarchar(max);
DECLARE @TempDocType nvarchar(max);
DECLARE bulk_entry CURSOR STATIC FOR 
SELECT DocID,DocType from @LinkedActivities 
OPEN bulk_entry
IF @@CURSOR_ROWS > 0
	BEGIN 
	FETCH NEXT FROM bulk_entry INTO @TempDocID,@TempDocType
	WHILE @@Fetch_status = 0
	BEGIN
		IF(@TempDocType = 'Action' AND (@Type IS NULL OR @Type = 'Action'))
		BEGIN
			Insert into @ActivitiesList([key],DivID,Division,DateCreated,Type,SubType,Description,Subject,Assignee,Next_Date,
			Status,CreatedBy,EntityID,EntityContactID,EntityContactIDStr,ID,StartDate,EndDate,AssignedTo,Created_By,JobDepartment,StaffImage,
			Firstname,Surname,ContIDStr)

			SELECT CONVERT(varchar, A.ActivityID) + '##Action' AS [key],A.DivID,LD.Value, A.DateAdded AS DateCreated,'Action' AS Type, L.Value AS SubType,
			A.Comments AS Description,'' AS Subject,U_1.Assignee,A.DateAction AS Date,LO.Value AS Status, A.AddedByID AS CreatedBy, A.EntityID, A.EntityContactID,
			'' AS EntityContactIDStr, A.ActivityID AS ID,  A.DateAction AS StartDate, A.DateNextAction AS EndDate,A.UserID AS AssignedTo, 
            U.FirstName + ' ' + U.Surname AS [Created_By],U_1.JobDepartment,U_1.StaffPicture as StaffImage,U_1.Firstname,U_1.Surname,'' as ContIDStr
            FROM dbo.Activity AS A LEFT OUTER JOIN
            dbo.Lookup AS L ON A.ActivityTypeID = L.LookupID LEFT OUTER JOIN
            dbo.Lookup AS LO ON A.ActivityOutcomeID = LO.LookupID LEFT OUTER JOIN
			dbo.ActivityAssignee AS aa ON A.ActivityID = aa.ActivityID LEFT OUTER JOIN
            (SELECT UserID, FirstName, Surname FROM dbo.Users) AS U ON U.UserID = A.AddedByID
			LEFT OUTER JOIN dbo.Lookup AS LD ON A.DivID = LD.LookupID 
			LEFT OUTER JOIN (SELECT UserID, ISNULL(Users_1.FirstName, '') + ' ' + ISNULL(Users_1.Surname, '') AS Assignee,Users_1.Firstname, Users_1.Surname,Users_1.StaffID, Staffs_1.JobDepartment, Staffs_1.StaffPicture
            FROM dbo.Users  AS Users_1 JOIN dbo.Staff  AS Staffs_1 on  Users_1.StaffID = Staffs_1.StaffID) AS U_1 ON aa.AssigneeID = U_1.UserID
			WHERE A.ActivityID = @TempDocID AND
			(@Filter IS NULL OR @Filter = 0 OR A.DateAction >= DATEADD(day, -@Filter, GetDate()))
			AND (@FromDate IS NULL OR CAST(A.DateAction as DATE) >= CAST(@FromDate as DATE))
			AND (@ToDate IS NULL OR CAST(A.DateAction as DATE) <= CAST(@ToDate as DATE))
		END
		ELSE IF(@TempDocType = 'Ticket' AND (@Type IS NULL OR @Type = 'Ticket'))
		BEGIN
			Insert into @ActivitiesList([key],DivID,Division,DateCreated,Type,SubType,Description,Subject,Assignee,Next_Date,
			Status,CreatedBy,EntityID,EntityContactID,EntityContactIDStr,ID,StartDate,EndDate,AssignedTo,Created_By,JobDepartment,StaffImage,
			Firstname,Surname,ContIDStr)

			SELECT CONVERT(varchar, A.ticketID) + '##Ticket' AS [key],A.DivID,LD.Value, A.DateCaptured AS DateCreated,'Ticket' AS Type, L.Value AS SubType,
			A.tMessage AS Description,'' AS Subject,
			STUFF((SELECT ', ' + (t2.Firstname+' '+t2.Surname)
				FROM TicketReportAssignee t1
				join Staff t2
				on t1.AssigneeID =t2.StaffID
				where t1.TicketID = a.ticketID
				order by t2.Firstname,t2.Surname
				FOR XML PATH ('')), 1, 1, '') as Assignee,
			A.ReminderDateTime AS Date,L.Value AS Status, A.LogByID AS CreatedBy, A.EntityID, TC.EntityContactID,
			'' AS EntityContactIDStr, A.ticketID AS ID,  A.DateCaptured AS StartDate, A.DateCaptured AS EndDate,TA.AssigneeID AS AssignedTo, 
            U.FirstName + ' ' + U.Surname AS [Created_By],U_1.JobDepartment,U_1.StaffPicture as StaffImage,U_1.Firstname,U_1.Surname,'' as ContIDStr
            FROM dbo.Tickets AS A LEFT OUTER JOIN
            dbo.Lookup AS L ON A.tStatus = L.LookupID LEFT OUTER JOIN
            dbo.TicketContacts AS TC ON A.ticketID = TC.TicketID LEFT OUTER JOIN
			(select TOP 1 * from dbo.TicketReportAssignee) AS TA ON A.ticketID = TA.TicketID LEFT OUTER JOIN
            (SELECT UserID, FirstName, Surname FROM dbo.Users) AS U ON U.UserID = A.LogByID
			LEFT OUTER JOIN dbo.Lookup AS LD ON A.DivID = LD.LookupID 
			LEFT OUTER JOIN (SELECT UserID, ISNULL(Users_1.FirstName, '') + ' ' + ISNULL(Users_1.Surname, '') AS Assignee,Users_1.Firstname, Users_1.Surname,Users_1.StaffID, Staffs_1.JobDepartment, Staffs_1.StaffPicture
            FROM dbo.Users  AS Users_1 JOIN dbo.Staff  AS Staffs_1 on  Users_1.StaffID = Staffs_1.StaffID) AS U_1 ON TA.AssigneeID = U_1.UserID
			WHERE A.ticketID = @TempDocID AND
			(@Filter IS NULL OR @Filter = 0 OR A.DateCaptured >= DATEADD(day, -@Filter, GetDate()))
			AND (@FromDate IS NULL OR CAST(A.DateCaptured as DATE) >= CAST(@FromDate as DATE))
			AND (@ToDate IS NULL OR CAST(A.DateCaptured as DATE) <= CAST(@ToDate as DATE))
		END

		FETCH NEXT FROM bulk_entry INTO @TempDocID,@TempDocType
	END
END
CLOSE bulk_entry
DEALLOCATE bulk_entry
SET NOCOUNT OFF 

select * from @ActivitiesList order by DateCreated

End
GO