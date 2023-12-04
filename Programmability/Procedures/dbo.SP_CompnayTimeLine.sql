SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CompnayTimeLine]
	@Filter int = null,
	@FromDate datetime,
	@ToDate datetime,
	@EntityID int,
	@EntityContactID int = null
AS

------------------------------------------------------------------------------------------------
--Created by		: 
--Created date		: 
--Last modified by	: Bhavesh Dabhi
--Last modified		: 2020/06/03
--Comments			: Added email log data
-----------------------------------------------------------------------------------------------------

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	DECLARE @EntityLogCount int = 0
	IF(@EntityContactID IS NOT NULL)
	BEGIN
	set @EntityLogCount = (select COUNT(*) from EntityContact_EntityChangeLog where EntityContactID = @EntityContactID)
	END


	SELECT CONVERT(varchar, E.EntityID) + '##Company' AS [key]
	, null as DivID
	, null AS Division
	, E.DateAdded as DateCreated
	, null AS Expr6
	, 'Company' AS Type
	, ET.Value AS SubType
	, E.Comments AS Description
	, 'Added' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, null as Status
	, S.Firstname + ' ' + S.Surname AS  Created_By
	, E.EntityID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, E.EntityID AS ID
	, E.DateAdded AS StartDate
    , null as EndDate
	, null as AssignedTo
	, null as LeadName
	, null as DealName
	, null as CreatedBy 
	, null as JobDepartment
	, null as StaffImage
	, S_1.Firstname
	, S_1.Surname
	, E.DateModified as DateModified
	,'' as ContactName
	from Entity E
	LEFT OUTER JOIN Users AS S_1 ON S_1.UserID = E.EntityUpdaterID
	LEFT OUTER JOIN Users AS S ON S.UserID =  E.EntityCreatorID
	LEFT OUTER JOIN Lookup AS ET ON E.TypeID =  ET.LookupID
	where 
	(@Filter IS NULL OR @Filter = 0 OR E.DateAdded >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(E.DateAdded as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(E.DateAdded AS DATE) <= CAST(@ToDate as Date))
	AND (@EntityLogCount = 0 AND E.EntityID = @EntityID)
	
	UNION ALL

	SELECT CONVERT(varchar, ECL.EntityLogID) + '##Company' AS [key]
	, null as DivID
	, null AS Division
	, ECL.Date as DateCreated
	, null AS Expr6
	, 'Company' AS Type
	, null AS SubType
	, isnull(oe.Company,'-') + ' => ' + isnull(ne.Company,'-') AS Description
	, 'Changed' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, null as Status
	, S_1.Firstname + ' ' + S_1.Surname AS  Created_By
	, ECL.EntityLogID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, ECL.EntityLogID AS ID
	, ECL.Date AS StartDate
    , null as EndDate
	, null as AssignedTo
	, null as LeadName
	, null as DealName
	, null as CreatedBy 
	, S_1.JobDepartment
	, S_1.StaffPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	, null as DateModified
	,'' as ContactName
	from EntityContact_EntityChangeLog ECL
	left join Entity oe   
	on ECL.OldEntityID = oe.EntityID  
	left join Entity ne   
    on ECL.NewEntityID = ne.EntityID  
	LEFT OUTER JOIN (SELECT s.Firstname,s.Surname,s.StaffID,Users_1.UserID, JobDepartment, StaffPicture FROM  dbo.Staff s join Users AS Users_1 on s.StaffID = Users_1.StaffID) AS S_1 ON S_1.UserID = ECL.UserID
	where 
	(@Filter IS NULL OR @Filter = 0 OR ECL.Date >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(ECL.Date as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(ECL.Date AS DATE) <= CAST(@ToDate as Date))
	AND (@EntityLogCount != 0 AND ECL.EntityContactID = @EntityContactID)
	
	UNION ALL

	SELECT CONVERT(varchar, E.EntityID) + '##Company' AS [key]
	, null as DivID
	, null AS Division
	, E.DateModified as DateCreated
	, null AS Expr6
	, 'Company' AS Type
	, ET.Value AS SubType
	, E.Comments AS Description
	, 'Updated' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, null as Status
	, S.Firstname + ' ' + S.Surname AS  Created_By
	, E.EntityID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, E.EntityID AS ID
	, E.DateModified AS StartDate
    , null as EndDate
	, null as AssignedTo
	, null as LeadName
	, null as DealName
	, null as CreatedBy 
	, null as JobDepartment
	, null as StaffImage
	, S_1.Firstname
	, S_1.Surname
	, E.DateModified as DateModified
	,'' as ContactName
	from Entity E
	LEFT OUTER JOIN Users AS S_1 ON S_1.UserID = E.EntityUpdaterID
	LEFT OUTER JOIN Users AS S ON S.UserID =  E.EntityCreatorID
	LEFT OUTER JOIN Lookup AS ET ON E.TypeID =  ET.LookupID
	where E.DateModified IS NOT NULL 
	AND (@Filter IS NULL OR @Filter = 0 OR E.DateModified >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(E.DateModified as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(E.DateModified AS DATE) <= CAST(@ToDate as Date))
	AND E.EntityID = @EntityID AND @EntityContactID IS NULL
	
	UNION ALL

	SELECT CONVERT(varchar, E.EntityContactID) + '##Contact' AS [key]
	, null as DivID
	, null AS Division
	, E.DateAdded as DateCreated
	, null AS Expr6
	, 'Contact' AS Type
	, '' AS SubType
	, E.RecurringComment AS Description
	, 'Added' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, null as Status
	, S.Firstname + ' ' + S.Surname AS  Created_By
	, E.EntityContactID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, E.EntityContactID AS ID
	, E.DateAdded AS StartDate
    , null as EndDate
	, null as AssignedTo
	, null as LeadName
	, null as DealName
	, null as CreatedBy 
	, null as JobDepartment
	, E.ContactPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	, E.DateModified as DateModified
	,'' as ContactName
	from EntityContact E
	LEFT OUTER JOIN Users AS S_1 ON S_1.UserID = E.EntityContactUpdaterID
	LEFT OUTER JOIN Users AS S ON S.UserID =  E.EntityContactCreatorID
	where 
	(@Filter IS NULL OR @Filter = 0 OR E.DateAdded >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(E.DateAdded as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(E.DateAdded AS DATE) <= CAST(@ToDate as Date))
	AND E.EntityID = @EntityID
	AND @EntityContactID IS NOT NULL 
	AND E.EntityContactID = @EntityContactID
	
	UNION ALL

	SELECT CONVERT(varchar, E.EntityContactID) + '##Contact' AS [key]
	, null as DivID
	, null AS Division
	, E.DateModified as DateCreated
	, null AS Expr6
	, 'Contact' AS Type
	, null AS SubType
	, E.RecurringComment AS Description
	, 'Updated' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, null as Status
	, S.Firstname + ' ' + S.Surname AS  Created_By
	, E.EntityContactID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, E.EntityContactID AS ID
	, E.DateModified AS StartDate
    , null as EndDate
	, null as AssignedTo
	, null as LeadName
	, null as DealName
	, null as CreatedBy 
	, null as JobDepartment
	, E.ContactPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	, E.DateModified as DateModified
	,'' as ContactName
	from EntityContact E
	LEFT OUTER JOIN Users AS S_1 ON S_1.UserID = E.EntityContactUpdaterID
	LEFT OUTER JOIN Users AS S ON S.UserID =  E.EntityContactCreatorID
	where E.DateModified IS NOT NULL 
	AND (@Filter IS NULL OR @Filter = 0 OR E.DateModified >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(E.DateModified as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(E.DateModified AS DATE) <= CAST(@ToDate as Date))
	AND E.EntityID = @EntityID
	AND @EntityContactID IS NOT NULL
	AND E.EntityContactID = @EntityContactID
	
	UNION ALL

    SELECT CONVERT(varchar, l.LeadID) + '##Lead' AS [key]
	, null as DivID
	, null AS Division
	, l.DateCreated as DateCreated
	, lu.Value AS Expr6
	, 'Lead' AS Type
	, l.LeadName AS SubType
	, l.Notes AS Description
	, '' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, lu.value as Status
	, S_1.Firstname + ' ' + S_1.Surname AS  Created_By
	, l.EntityID
	, l.EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, l.LeadID AS ID
	, l.DateCreated AS StartDate
    , null as EndDate
	, null as AssignedTo
	, l.LeadName
	, l.LeadName as DealName
	, null as CreatedBy 
	, S_1.JobDepartment
	, S_1.StaffPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	,null as DateModified
	,'' as ContactName
	from LeadDetails l
	left join Entity E on l.EntityID = E.EntityID
	left join Lookup lu on l.StatusID = lu.LookupID
	LEFT OUTER JOIN (SELECT Firstname, Surname,StaffID, JobDepartment, StaffPicture FROM  dbo.Staff AS Users_1) AS S_1 ON S_1.StaffID = l.SalesConsID
	where 
	(@Filter IS NULL OR @Filter = 0 OR l.DateCreated >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(l.DateCreated as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(l.DateCreated AS DATE) <= CAST(@ToDate as Date))
	and isnull(l.isDeal,0) = 0
	AND E.EntityID = @EntityID
	AND (@EntityContactID IS NULL OR l.EntityContactID = @EntityContactID)
	
	UNION ALL

	SELECT CONVERT(varchar, l.LeadID) + '##Deal' AS [key]
	, null as DivID
	, null AS Division
	, l.DateCreated as DateCreated
	, lu.Value AS Expr6
	, 'Deal' AS Type
	, l.LeadName AS SubType
	, l.Notes AS Description
	, '' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, lu.value as Status
	, S_1.Firstname + ' ' + S_1.Surname AS  Created_By
	, l.EntityID
	, l.EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, l.LeadID AS ID
	, l.DateCreated AS StartDate
    , null as EndDate
	, null as AssignedTo
	, l.LeadName
	, l.LeadName as DealName
	, null as CreatedBy 
	, S_1.JobDepartment
	, S_1.StaffPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	,null as DateModified
	,'' as ContactName
	from LeadDetails l
	left join Entity E on l.EntityID = E.EntityID
	left join Lookup lu on l.StatusID = lu.LookupID
	LEFT OUTER JOIN (SELECT Firstname, Surname,StaffID, JobDepartment, StaffPicture FROM  dbo.Staff AS Users_1) AS S_1 ON S_1.StaffID = l.SalesConsID
	where isnull(l.isDeal,0) = 1
	AND (@Filter IS NULL OR @Filter = 0 OR l.DateCreated >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(l.DateCreated as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(l.DateCreated AS DATE) <= CAST(@ToDate as Date))
	AND E.EntityID = @EntityID
	AND (@EntityContactID IS NULL OR l.EntityContactID = @EntityContactID)
	
	UNION ALL

	SELECT CONVERT(varchar, l.DocID) + '##Quote' AS [key]
	, l.DivisionID as DivID
	, LD.Value AS Division
	, l.DateCreated as DateCreated
	, l.DocStatus AS Expr6
	, 'Quote' AS Type
	, '' AS SubType
	, l.Descr AS Description
	, '' AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, l.DocStatus as Status
	, S_1.Firstname + ' ' + S_1.Surname AS  Created_By
	, l.EntityID
	,l.AttentionOf AS EntityContactID
	,EC.FirstName + ' ' + EC.Surname AS EntityContactIDStr
	, 0 AS Perc
	, l.DocID AS ID
	, l.DateCreated AS StartDate
    , null as EndDate
	, null as AssignedTo
	, ISNULL(lead.LeadName,'') as LeadName
	, ISNULL(deal.LeadName,'') as DealName
	, null as CreatedBy 
	, S_1.JobDepartment
	, S_1.StaffPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	,l.LastUpdated as DateModified
	,EC.FirstName + ' ' + EC.Surname as ContactName
	from Cost_Estimate_Master l
	left join Entity E on l.EntityID = E.EntityID
	LEFT OUTER JOIN EntityContact AS EC ON l.AttentionOf = EC.EntityContactID
	LEFT OUTER JOIN dbo.Lookup AS LD ON LD.LookupID = l.DivisionID
	LEFT OUTER JOIN (SELECT s.Firstname,s.Surname,s.StaffID,Users_1.UserID, JobDepartment, StaffPicture FROM  dbo.Staff s join Users AS Users_1 on s.StaffID = Users_1.StaffID) AS S_1 ON S_1.UserID = l.CreatedBy
	LEFt JOIn dbo.LeadDetails AS lead on l.LeadId = lead.LeadID AND ISNULL(lead.isDeal,0) = 0
	LEFt JOIn dbo.LeadDetails AS deal on l.LeadId = deal.LeadID OR (l.LeadID = deal.LeadID AND deal.isDeal = 1)
	where 
	(@Filter IS NULL OR @Filter = 0 OR l.DateCreated >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(l.DateCreated as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(l.DateCreated AS DATE) <= CAST(@ToDate as Date))
	AND E.EntityID = @EntityID
	AND (@EntityContactID IS NULL OR l.AttentionOf = @EntityContactID)

	UNION ALL

	SELECT CONVERT(varchar, l.EmailSentLogID) + '##EmailLog' AS [key]
	, null as DivID
	, '' AS Division
	, l.DateSent as DateCreated
	, l.EmailBody AS Expr6
	, 'EmailLog' AS Type
	, '' AS SubType
	, l.EmailTo AS Description
	, l.EmailSubject AS Subject
	, '' AS Assignee
	, '' AS Next_Date
	, l.EmailTo as Status
	, S_1.Firstname + ' ' + S_1.Surname AS  Created_By
	, l.EntityID
	, null as EntityContactID
	, '' AS EntityContactIDStr
	, 0 AS Perc
	, l.DocID AS ID
	, l.DateSent AS StartDate
    , null as EndDate
	, null as AssignedTo
	, '' as LeadName
	, '' as DealName
	, null as CreatedBy 
	, S_1.JobDepartment
	, S_1.StaffPicture as StaffImage
	, S_1.Firstname
	, S_1.Surname
	,l.DateSent as DateModified
	,'' as ContactName
	from EmailSentLog l
	left join Entity E on l.EntityID = E.EntityID
	LEFT OUTER JOIN (SELECT s.Firstname,s.Surname,s.StaffID,Users_1.UserID, JobDepartment, StaffPicture FROM  dbo.Staff s join Users AS Users_1 on s.StaffID = Users_1.StaffID) AS S_1 ON S_1.UserID = l.SentByUserID
	where 
	(@Filter IS NULL OR @Filter = 0 OR l.DateSent >= DATEADD(day, -@Filter, GetDate()))
	AND (@FromDate IS NULL OR CAST(l.DateSent as DATE) >= CAST(@FromDate as Date))
	AND (@ToDate IS NULL OR CAST(l.DateSent AS DATE) <= CAST(@ToDate as Date))
	AND ((@EntityContactID IS NULL AND l.ModuleName = 'CRMCompanies' AND l.DocID = @EntityID)
	OR (@EntityContactID IS NOT NULL AND l.ModuleName = 'CRMContacts' AND l.DocID = @EntityContactID))
END

GO