SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[GET_AUTOCOMPLETE_CONTACTS_FOR_SBF]
@IsAdmin BIT,
@UserID INT,
@SearchTerm VARCHAR(500)
AS
Begin

IF(@IsAdmin = 1)
BEGIN
	SELECT TOP 100
	ec.EntityContactID as ID,
	ec.FirstName +' '+ ISNULL(ec.Surname,'') as [Name],
	ec.FirstName,
	ec.Surname,
	ec.Cell as MobileNo,
	ec.Phone1,
	ec.Email,
	ec.JobTitle as JobTitleID,
	ec.Initials,
	ec.IDNumber,
	ec.BirthDate,
	ec.InActive,
	ec.Address1,
	ec.Address2,
	ec.Address3,
	ec.Code,
	ec.City,
	ec.Region,
	ec.Country
	FROM EntityContact ec
	left join Member m on ec.EntityContactID = m.EntityContactID
	WHERE ISNULL(ec.FirstName,'') != '' 
	AND (m.MemberID IS NULL)
	AND (ec.FirstName +' '+ISNULL(ec.Surname,'') LIKE '%'+@SearchTerm+'%' 
	OR ec.Cell LIKE '%'+@SearchTerm+'%' 
	OR ec.Phone1 LIKE '%'+@SearchTerm+'%'
	OR ec.Email LIKE '%'+@SearchTerm+'%'
	OR ec.Additional1 LIKE '%'+@SearchTerm+'%'
	OR ec.Additional2 LIKE '%'+@SearchTerm+'%'
	OR @SearchTerm is null)
	ORDER BY ec.FirstName +' '+ISNULL(ec.Surname,'')
END
ELSE
BEGIN
	SELECT distinct TOP 100
	ec.EntityContactID as ID,
	ec.FirstName +' '+ ISNULL(ec.Surname,'') as [Name],
	ec.FirstName,
	ec.Surname,
	ec.Cell as MobileNo,
	ec.Phone1,
	ec.Email,
	ec.JobTitle as JobTitleID,
	ec.Initials,
	ec.IDNumber,
	ec.BirthDate,
	ec.InActive,
	ec.Address1,
	ec.Address2,
	ec.Address3,
	ec.Code,
	ec.City,
	ec.Region,
	ec.Country
	FROM EntityContact ec
	JOIN EntityDivision ed on ec.EntityID = ed.EntityID
	JOIN UserDivisions ud on ed.DivisionID = ud.DivisionID
	left join Member m on ec.EntityContactID = m.EntityContactID
	WHERE ISNULL(ec.FirstName,'') != '' 
	AND (m.MemberID IS NULL)
	AND ud.UserID = @UserID
	AND (ec.FirstName +' '+ISNULL(ec.Surname,'') LIKE '%'+@SearchTerm+'%' 
	OR ec.Cell LIKE '%'+@SearchTerm+'%' 
	OR ec.Phone1 LIKE '%'+@SearchTerm+'%'
	OR ec.Email LIKE '%'+@SearchTerm+'%'
	OR ec.Additional1 LIKE '%'+@SearchTerm+'%'
	OR ec.Additional2 LIKE '%'+@SearchTerm+'%'
	OR @SearchTerm is null)
	ORDER BY ec.FirstName +' '+ISNULL(ec.Surname,'')
END
END
GO