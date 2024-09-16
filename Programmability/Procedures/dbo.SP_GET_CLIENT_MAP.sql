SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_CLIENT_MAP](
@EntityName as Nvarchar(max),
@Province as nvarchar(max),
@Country as nvarchar(max),
@City as nvarchar(max),
@IsAdmin as bit,
@StaffID as int,
@IsLead as bit = 0,
@IsDeal as bit = 0
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/18
Last modified by  :     Himanshu Sharma
Last modified     :		2024/09/16
Comments          :     Added EntityContactID
***************************************************************************/

--DECLARE @EntityName as Nvarchar(max) = NULL
--DECLARE @Province as nvarchar(max) = NULL
--DECLARE @Country as nvarchar(max) = NULL
--DECLARE @City as nvarchar(max) = NULL
--DECLARE @IsAdmin as bit = 1
--DECLARE @StaffID as int = 1
--DECLARE @IsLead as bit = 0
--DECLARE @IsDeal as bit = 0

Declare @EntityIDs Table
(
  EntityID int
)

IF OBJECT_ID('tempdb..#EntityAddress') IS NOT NULL DROP TABLE #EntityAddress

CREATE TABLE #EntityAddress
(
EntityID int,
Company nvarchar(max),
LatitudeLongitude varchar(5000),
Address nvarchar(max),
EntityContactID int,
)

INSERT INTO #EntityAddress
SELECT Distinct e.EntityID, (e.Company + (CASE WHEN s.StaffID is not null THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')' ELSE '' END)),
ea.Address5, '', ISNULL((SELECT TOP 1 ec.EntityContactID FROM EntityContact ec WHERE ec.EntityID = e.EntityID ORDER BY ec.EntityContactID), 0)
from Entity e
JOIN EntityAddress ea on e.EntityID = ea.EntityID
LEFT JOIN Staff s on e.SalesConsID = s.StaffID
LEFT JOIN EntityContact ec ON e.EntityID = ec.EntityID
where
ea.AddressType = 'GPS' AND ea.Address5 is not null 
and (@Country IS NULL OR Convert(varchar(500), ea.Country) LIKE '%'+@Country+'%')
and (@EntityName IS NULL OR e.Company LIKE '%'+@EntityName+'%')
AND (@IsAdmin = 1 OR e.SalesConsID = @StaffID)


DECLARE @AddressNo int
set @AddressNo = (select COUNT(*) from #EntityAddress)
IF(@AddressNo > 0)
BEGIN
	INSERT INTO @EntityIDs
	SELECT EntityID from #EntityAddress
END


INSERT INTO #EntityAddress
SELECT Distinct e.EntityID,
(e.Company + (CASE WHEN s.StaffID is not null THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')' ELSE '' END)),
'', 
ISNULL(ea.Address1,'') + (CASE WHEN ea.Address2 is not null THEN ', ' + ISNULL(ea.Address2,'') ELSE '' END) + ' ' +
(CASE WHEN ea.Address3 is not null THEN ', ' + ISNULL(ea.Address3,'') ELSE '' END) + ' ' +
(CASE WHEN ea.City is not null THEN ', ' + ISNULL(ea.City,'') ELSE '' END) + ' ' +
(CASE WHEN ea.State is not null THEN ', ' + ISNULL(ea.State,'') ELSE '' END) + ' ' + 
(CASE WHEN ea.Country is not null THEN ', ' + ISNULL(ea.Country,'') ELSE '' END) + ' ' + 
(CASE WHEN ea.Code is not null THEN ', ' + ISNULL(ea.Code,'') ELSE '' END),
ISNULL((SELECT TOP 1 ec.EntityContactID FROM EntityContact ec WHERE ec.EntityID = e.EntityID ORDER BY ec.EntityContactID), 0)
from Entity e
JOIN EntityAddress ea on e.EntityID = ea.EntityID
LEFT JOIN Staff s on e.SalesConsID = s.StaffID
LEFT JOIN EntityContact ec ON e.EntityID = ec.EntityID
Left Join (Select EntityID, CASE WHEN ISNULL(IsDeal,0) = 0 AND ISNULL(Converted,0) = 0 THEN 1 ELSE 0 END as [IsLead] From LeadDetails) LD on E.EntityID = LD.EntityID
Left Join (Select EntityID, CASE WHEN ISNULL(IsDeal,0) = 1 AND ISNULL(Converted,0) = 0 THEN 1 ELSE 0 END as [IsDeal] From LeadDetails) DD ON E.EntityID = DD.EntityID
where e.EntityID NOT IN (select EntityID from @EntityIDs) AND
ea.AddressType = 'Physical'
and (@EntityName IS NULL OR e.Company LIKE '%'+@EntityName+'%')
and (@Province IS NULL OR Convert(varchar(500), ea.Region) LIKE '%'+@Province+'%')
and (@City IS NULL OR Convert(varchar(500), ea.City) LIKE '%'+@City+'%')
and (@Country IS NULL OR Convert(varchar(500), ea.Country) LIKE '%'+@Country+'%')
AND (@IsAdmin = 1 OR e.SalesConsID = @StaffID)
AND (@IsLead = 0 OR LD.IsLead = 1)
AND (@IsDeal = 0 OR DD.IsDeal = 1)



SELECT * from #EntityAddress where RTRIM(LTRIM(ISNULL(Address,''))) <> ''
GO