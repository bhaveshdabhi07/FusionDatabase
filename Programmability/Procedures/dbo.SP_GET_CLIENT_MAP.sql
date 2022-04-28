SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_CLIENT_MAP](
@EntityName as Nvarchar(max),
@Province as nvarchar(max),
@Country as nvarchar(max),
@City as nvarchar(max),
@IsAdmin as bit,
@StaffID as int
)

AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019/06/18
Last modified by  :     
Last modified     :    
Comments          :     
***************************************************************************/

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
Address nvarchar(max)
)

INSERT INTO #EntityAddress
SELECT  e.EntityID, (e.Company + (CASE WHEN s.StaffID is not null THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')' ELSE '' END)),
ea.Address5, ''
from Entity e
JOIN EntityAddress ea on e.EntityID = ea.EntityID
LEFT JOIN Staff s on e.SalesConsID = s.StaffID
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
SELECT  e.EntityID,
(e.Company + (CASE WHEN s.StaffID is not null THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')' ELSE '' END)),
'', 
ISNULL(ea.Address1,'') + (CASE WHEN ea.Address2 is not null THEN ', ' + ISNULL(ea.Address2,'') ELSE '' END) + ' ' +
(CASE WHEN ea.Address3 is not null THEN ', ' + ISNULL(ea.Address3,'') ELSE '' END) + ' ' +
(CASE WHEN ea.City is not null THEN ', ' + ISNULL(ea.City,'') ELSE '' END) + ' ' +
(CASE WHEN ea.State is not null THEN ', ' + ISNULL(ea.State,'') ELSE '' END) + ' ' + 
(CASE WHEN ea.Country is not null THEN ', ' + ISNULL(ea.Country,'') ELSE '' END) + ' ' + 
(CASE WHEN ea.Code is not null THEN ', ' + ISNULL(ea.Code,'') ELSE '' END)
from Entity e
JOIN EntityAddress ea on e.EntityID = ea.EntityID
LEFT JOIN Staff s on e.SalesConsID = s.StaffID
where e.EntityID NOT IN (select EntityID from @EntityIDs) AND
ea.AddressType = 'Physical'
and (@EntityName IS NULL OR e.Company LIKE '%'+@EntityName+'%')
and (@Province IS NULL OR Convert(varchar(500), ea.Region) LIKE '%'+@Province+'%')
and (@City IS NULL OR Convert(varchar(500), ea.City) LIKE '%'+@City+'%')
and (@Country IS NULL OR Convert(varchar(500), ea.Country) LIKE '%'+@Country+'%')
AND (@IsAdmin = 1 OR e.SalesConsID = @StaffID)


SELECT * from #EntityAddress where RTRIM(LTRIM(ISNULL(Address,''))) <> ''
GO