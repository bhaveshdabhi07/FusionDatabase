SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CRM_APP_COMPANIES] (@IsAdmin bit,@UserID int,@TextSearch varchar(500))
AS

---------------------------------------------------------------------
--Created By : Freddy Schlecter
--Created Date : 2020/06/08
--Modified By : Werner Feyerabend
--Modified Date : 2026/01/08
--Changes: Fixed Division filtering

/*
DECLARE @IsAdmin bit = 0
DECLARE @UserID int = 23
DECLARE @TextSearch varchar(500) = NULL
*/

IF (@TextSearch IS NULL)
BEGIN
	SET @TextSearch = ''
END

IF(@IsAdmin = 1)
BEGIN
	SELECT
		E.EntityID AS [EntityID],
		EC.EntitycontactID AS [EntityContactID],
		E.Company AS [CompanyName],
		E.VendorNumber,
		E.AccountNum,
		E.SalesConsID,
		E.InActive,
		TIT.Value AS [Title],
		EC.Title AS [TitleID],
		GEN.Value AS [Gender],
		EC.Gender AS [GenderID],
		ACSTAT.Value AS AccStat,
		E.AccStatID AS AccStatID,
		LJ.Value AS [JobTitle],
		LJ.LookupID AS [JobTitleID],
		EC.FirstName AS [FirstName],
		EC.Surname AS [Lastname],
		EC.Email AS [Email],
		EC.Phone1 AS [Phone],
		EC.Cell AS [Mobile],
		EA.Address1 + ',' + EA.City + ',' + EA.Region + ',' + EA.Country AS [Address],
		Z.ZoneName,
		EC.Notes AS [Notes],
		EC.RecurringComment,
		CL.[Last Contact] AS [LastContact],
		E.DateAdded AS [DateAdded],
		EC.ContactPicture,
		E.ClientLogoPath,
		S.Firstname + ' ' + S.Surname AS [SalesCons],
		S.StaffPicture AS [SalesConsPic],
		LEFT(S.FirstName,1) + LEFT(S.Surname,1) AS [SalesConsInitials],
		EC.BirthDate,
		EC.AnniversaryDate,
		EC.Additional1 AS [Skype],
		EC.Additional2 AS [Linkedin],
		E.EntityTypeID AS ClientTypeID,
		E.IsSupplier,
		ET.Value AS ClientType,
		E.entitysubtypeid AS ClientSubTypeID,
		EST.Value AS ClientSubType,
		ABC.Value AS [ABCRating],
		EC.ABCcatid AS [ABCRatingID],
		BUSCAT.Value AS [BusCat],
		EC.buscatid AS [BusCatID],
		MultiSelect1IDs = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,JT.MultiselectID) 
				FROM CRMEntityMultiselect JT 
				WHERE JT.EntityContactID = EC.EntityContactID 
				AND JT.[Type] = 1 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		MultiSelect1Names = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,L.Value) 
				FROM CRMEntityMultiselect JT 
				LEFT JOIN Lookup L 
					ON JT.MultiselectID = L.LookupID 
				WHERE JT.EntityContactID = EC.EntityContactID 
				AND JT.[Type] = 1 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		MultiSelect2IDs = JSON_VALUE(
		REPLACE(
			(
				SELECT _ = CONVERT(varchar,JT.MultiselectID) 
				FROM CRMEntityMultiselect JT 
				WHERE JT.EntityContactID = EC.EntityContactID AND JT.[Type] = 2 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),

		MultiSelect2Names = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,L.Value) 
				FROM CRMEntityMultiselect JT 
				LEFT JOIN Lookup L 
					ON JT.MultiselectID = L.LookupID 
				WHERE JT.EntityContactID = EC.EntityContactID 
				AND JT.[Type] = 2 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		GroupIDs = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,L.LookupID) FROM EntityContactGroup JT 
				LEFT JOIN Lookup L 
					ON JT.GroupID = L.LookupID 
				WHERE JT.EntityContactID = EC.EntityContactID FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		GroupNames = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,L.Value) 
				FROM EntityContactGroup JT 
				LEFT JOIN Lookup L 
					ON JT.GroupID = L.LookupID 
					WHERE JT.EntityContactID = EC.EntityContactID FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		GPS.GPS AS GPSLocation,
		E.TypeID AS EntityTypeID
	FROM Entity E
	LEFT JOIN EntityContact EC
		ON E.EntityID = EC.EntityId
	LEFT JOIN Staff S
		ON E.SalesConsID = S.StaffID
	LEFT JOIN Lookup LJ
		ON EC.JobTitle = LJ.LookupID
	LEFT JOIN 
	(
		SELECT 
			MIN(EntityID) AS [EntityID],
			MIN(AddressType) AS [Address Type],
			MIN(Address1) AS [Address1], 
			MIN(Address2) AS [Address2], 
			MIN(City) AS [City], 
			MIN(Region) AS [Region],
			MIN(Country) AS [Country], 
			MIN(Address4) AS [Directions], 
			MIN(Address5) AS [GPS], 
			MIN(ZoneID) AS ZoneID 
		FROM EntityAddress 
		WHERE AddressType LIKE '%Physical%' GROUP BY EntityID
	) EA
		ON E.EntityID = EA.EntityID
	LEFT JOIN 
	(
		SELECT 
			MIN(EntityID) AS [EntityID],
			MIN(AddressType) AS [Address Type], 
			MIN(Address5) AS [GPS] 
		FROM EntityAddress 
		WHERE AddressType LIKE '%GPS%'
		GROUP BY EntityID
	) GPS
		ON E.EntityID = GPS.EntityID
	LEFT JOIN EntityAddressZone Z
		ON EA.ZoneID = Z.EntityAddressZoneID
	LEFT JOIN 
	(
		SELECT 
			MAX(EntityContactID) AS [EntityContactID], 
			MAX(CallDate) AS [Last Contact] 
		FROM CallLog 
		GROUP BY EntityContactID
	) CL
		ON EC.EntityContactID = CL.EntityContactID
	LEFT JOIN Lookup ET
		ON E.EntityTypeID = ET.LookupID
	LEFT JOIN LinkLookup EST
		ON E.entitysubtypeid = EST.LinkLookupID
	LEFT JOIN Lookup TIT
		ON EC.Title = TIT.LookupID
	LEFT JOIN Lookup GEN
		ON EC.Gender = GEN.LookupID
	LEFT JOIN Lookup ABC
		ON EC.ABCcatid = ABC.LookupID
	LEFT JOIN Lookup BUSCAT
		ON EC.buscatid = BUSCAT.LookupID
	LEFT JOIN Lookup ACSTAT
		ON E.AccStatID = ACSTAT.LookupID
	WHERE 
	(
		E.Company LIKE '%' + @TextSearch + '%' 
		OR EC.FirstName LIKE '%' + @TextSearch + '%' 
		OR EC.Surname LIKE '%' + @TextSearch + '%'
	)
	AND ISNULL(E.InActive, 0) = 0  
	AND ISNULL(EC.InActive, 0) = 0
ORDER BY E.Company
END

IF(@IsAdmin = 0)
BEGIN
	SELECT
		E.EntityID AS [EntityID],
		EC.EntitycontactID AS [EntityContactID],
		E.Company AS [CompanyName],
		E.VendorNumber,
		E.AccountNum,
		E.SalesConsID,
		E.InActive,
		TIT.[Value] AS [Title],
		EC.Title AS [TitleID],
		GEN.[Value] AS [Gender],
		EC.Gender AS [GenderID],
		ACSTAT.[Value] AS AccStat,
		E.AccStatID AS AccStatID,
		LJ.[Value] AS [JobTitle],
		LJ.LookupID AS [JobTitleID],
		EC.FirstName AS [FirstName],
		EC.Surname AS [Lastname],
		EC.Email AS [Email],
		EC.Phone1 AS [Phone],
		EC.Cell AS [Mobile],
		EA.Address1 + ',' + EA.City + ',' + EA.Region + ',' + EA.Country AS [Address],
		Z.ZoneName,
		EC.Notes AS [Notes],
		EC.RecurringComment,
		CL.[Last Contact] AS [LastContact],
		E.DateAdded AS [DateAdded],
		EC.ContactPicture,
		E.ClientLogoPath,
		S.Firstname + ' ' + S.Surname AS [SalesCons],
		S.StaffPicture AS [SalesConsPic],
		LEFT(S.FirstName,1) + LEFT(S.Surname,1) AS [SalesConsInitials],
		EC.BirthDate,
		EC.AnniversaryDate,
		EC.Additional1 AS [Skype],
		EC.Additional2 AS [Linkedin],
		E.EntityTypeID AS ClientTypeID,
		E.IsSupplier,
		ET.[Value] AS ClientType,
		E.entitysubtypeid AS ClientSubTypeID,
		EST.[Value] AS ClientSubType,
		ABC.[Value] AS [ABCRating],
		EC.ABCcatid AS [ABCRatingID],
		BUSCAT.[Value] AS [BusCat],
		EC.buscatid AS [BusCatID],
		MultiSelect1IDs = JSON_VALUE(
			REPLACE
			(
				(
					SELECT 
						_ = CONVERT(varchar,JT.MultiselectID) 
					FROM CRMEntityMultiselect JT 
					WHERE JT.EntityContactID = EC.EntityContactID 
					AND JT.[Type] = 1 FOR JSON PATH
				)
			,'"},{"_":"',', '),'$[0]._'),
		MultiSelect1Names = JSON_VALUE(
			REPLACE
			(
				(
					SELECT 
						_ = CONVERT(varchar,L.Value) 
					FROM CRMEntityMultiselect JT 
					LEFT JOIN Lookup L 
						ON JT.MultiselectID = L.LookupID 
					WHERE JT.EntityContactID = EC.EntityContactID 
					AND JT.[Type] = 1 FOR JSON PATH
				)
		,'"},{"_":"',', '),'$[0]._'),
		MultiSelect2IDs = JSON_VALUE(
		REPLACE
		(
			(
				SELECT _ = CONVERT(varchar,JT.MultiselectID) 
				FROM CRMEntityMultiselect JT 
				WHERE JT.EntityContactID = EC.EntityContactID 
				AND JT.[Type] = 2 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		MultiSelect2Names = JSON_VALUE(
		REPLACE
		(
			(
				SELECT 
					_ = CONVERT(varchar,L.Value) 
				FROM CRMEntityMultiselect JT 
				LEFT JOIN Lookup L 
					ON JT.MultiselectID = L.LookupID 
				WHERE JT.EntityContactID = EC.EntityContactID 
				AND JT.[Type] = 2 FOR JSON PATH
			)
		,'"},{"_":"',', '),'$[0]._'),
		GroupIDs = JSON_VALUE(
		REPLACE(
		(
			SELECT 
				_ = CONVERT(varchar,L.LookupID) 
			FROM EntityContactGroup JT 
			LEFT JOIN Lookup L 
				ON JT.GroupID = L.LookupID 
			WHERE JT.EntityContactID = EC.EntityContactID FOR JSON PATH
		)
		,'"},{"_":"',', '),'$[0]._'),
		GroupNames = JSON_VALUE(
		REPLACE(
		(
			SELECT _ = 
				CONVERT(varchar,L.Value) 
			FROM EntityContactGroup JT
			LEFT JOIN Lookup L 
				ON JT.GroupID = L.LookupID 
			WHERE JT.EntityContactID = EC.EntityContactID FOR JSON PATH
		)
		,'"},{"_":"',', '),'$[0]._'),
		GPS.GPS AS GPSLocation,
		E.TypeID AS EntityTypeID
	FROM Entity E
	LEFT JOIN EntityContact EC
		ON E.EntityID = EC.EntityId
	LEFT JOIN Staff S
		ON E.SalesConsID = S.StaffID
	LEFT JOIN Lookup LJ
		ON EC.JobTitle = LJ.LookupID
	LEFT JOIN 
	(
		SELECT 
			MIN(EntityID) AS [EntityID],
			MIN(AddressType) AS [Address Type],
			MIN(Address1) AS [Address1], 
			MIN(Address2) AS [Address2], 
			MIN(City) AS [City], 
			MIN(Region) AS [Region],
			MIN(Country) AS [Country], 
			MIN(Address4) AS [Directions], 
			MIN(Address5) AS [GPS], 
			MIN(ZoneID) AS ZoneID 
		FROM EntityAddress 
		WHERE AddressType LIKE '%Physical%' GROUP BY EntityID
	) EA
		ON E.EntityID = EA.EntityID
	LEFT JOIN 
	(
		SELECT 
			MIN(EntityID) AS [EntityID],
			MIN(AddressType) AS [Address Type], 
			MIN(Address5) AS [GPS] 
		FROM EntityAddress 
		WHERE AddressType LIKE '%GPS%' GROUP BY EntityID
	) GPS
		ON E.EntityID = GPS.EntityID
	LEFT JOIN EntityAddressZone Z
		ON EA.ZoneID = Z.EntityAddressZoneID
	LEFT JOIN 
	(
		SELECT 
			MAX(EntityContactID) AS [EntityContactID], 
			MAX(CallDate) AS [Last Contact] 
		FROM CallLog 
		GROUP BY EntityContactID
	) CL
		ON EC.EntityContactID = CL.EntityContactID
	LEFT JOIN Lookup AS ET
		ON E.EntityTypeID = ET.LookupID
	LEFT JOIN LinkLookup AS EST
		ON E.entitysubtypeid = EST.LinkLookupID
	LEFT JOIN Lookup TIT
		ON EC.Title = TIT.LookupID
	LEFT JOIN Lookup GEN
		ON EC.Gender = GEN.LookupID
	LEFT JOIN Lookup ABC
		ON EC.ABCcatid = ABC.LookupID
	LEFT JOIN Lookup BUSCAT
		ON EC.buscatid = BUSCAT.LookupID
	LEFT JOIN EntityDivision ED
		ON ED.EntityID = E.EntityID
	LEFT JOIN Lookup ACSTAT
		ON E.AccStatID = ACSTAT.LookupID
	WHERE 
	(
		E.Company LIKE '%' + @TextSearch + '%' 
		OR EC.FirstName LIKE '%' + @TextSearch + '%' 
		OR EC.Surname LIKE '%' + @TextSearch + '%'
	)
	AND (ISNULL(E.InActive, 0) = 0) 
	AND (ISNULL(EC.InActive, 0) = 0)
	AND ED.DivisionID IN
	(
		SELECT UDiv.DivisionID FROM UserDivisions UDiv WHERE UserID = @UserID
	)
	ORDER BY E.Company
END
