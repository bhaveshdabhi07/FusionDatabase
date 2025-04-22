SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_CLIENT_MAP](  
    @EntityName AS NVARCHAR(MAX),  
    @Province AS NVARCHAR(MAX),  
    @Country AS NVARCHAR(MAX),  
    @City AS NVARCHAR(MAX),  
    @IsAdmin AS BIT,  
    @StaffID AS INT,  
    @IsLead AS BIT = 0,  
    @IsDeal AS BIT = 0,
	@Divisions AS NVARCHAR(MAX) = null
)  
  
AS  
  
/***************************************************************************  
Created by        :     Bhavesh Dabhi  
Created date      :     2019/06/18  
Last modified by  :     Himanshu Sharma  
Last modified     :     2024/09/16  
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

if(@Divisions is not null and @Divisions != '')
Begin
		Insert into @EntityIDs
		select EntityID from EntityDivision where
		(CharIndex(',' + convert(varchar,DivisionID) +',' ,  ',' + @Divisions + ',') > 0)
End
  
IF OBJECT_ID('tempdb..#EntityAddress') IS NOT NULL DROP TABLE #EntityAddress  
  
CREATE TABLE #EntityAddress  
(  
    EntityID INT,  
    Company NVARCHAR(MAX),  
    LatitudeLongitude VARCHAR(5000),  
    Address NVARCHAR(MAX),  
    EntityContactID INT  
)  
  
INSERT INTO #EntityAddress  
SELECT DISTINCT   
    e.EntityID,   
    (e.Company +   
        (CASE WHEN s.StaffID IS NOT NULL   
            THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')'   
            ELSE ''   
        END)  
    ),  
    ea.Address5,   
    '',   
    ec.MaxEntityContactID  
FROM Entity e  
LEFT JOIN EntityAddress ea   
    ON e.EntityID = ea.EntityID  
LEFT JOIN Staff s   
    ON e.SalesConsID = s.StaffID  
LEFT JOIN (SELECT EntityID, MAX(EntityContactID) AS MaxEntityContactID   
            FROM EntityContact   
            GROUP BY EntityID) ec  
    ON e.EntityID = ec.EntityID  
WHERE   
    ea.AddressType = 'GPS'   
    AND ea.Address5 IS NOT NULL   
    AND (@Country IS NULL OR CONVERT(VARCHAR(500), ea.Country) LIKE '%' + @Country + '%')  
    AND (@EntityName IS NULL OR e.Company LIKE '%' + @EntityName + '%')  
    AND (@IsAdmin = 1 OR e.SalesConsID = @StaffID)  
	AND (@Divisions IS NULL OR e.EntityID IN (select EntityID from @EntityIDs))
  
  
INSERT INTO #EntityAddress  
SELECT DISTINCT   
    e.EntityID,  
    (e.Company +   
        (CASE WHEN s.StaffID IS NOT NULL   
            THEN ' ( ' + ISNULL(s.Firstname,'') + ' ' + ISNULL(s.Surname,'') + ')'   
            ELSE ''   
        END)  
    ),  
    '',   
    ISNULL(ea.Address1, '') +   
    (CASE WHEN ea.Address2 IS NOT NULL THEN ', ' + ISNULL(ea.Address2, '') ELSE '' END) + ' ' +   
    (CASE WHEN ea.Address3 IS NOT NULL THEN ', ' + ISNULL(ea.Address3, '') ELSE '' END) + ' ' +   
    (CASE WHEN ea.City IS NOT NULL THEN ', ' + ISNULL(ea.City, '') ELSE '' END) + ' ' +   
    (CASE WHEN ea.State IS NOT NULL THEN ', ' + ISNULL(ea.State, '') ELSE '' END) + ' ' +   
    (CASE WHEN ea.Country IS NOT NULL THEN ', ' + ISNULL(ea.Country, '') ELSE '' END) + ' ' +   
    (CASE WHEN ea.Code IS NOT NULL THEN ', ' + ISNULL(ea.Code, '') ELSE '' END),  
    ec.MaxEntityContactID  
FROM Entity e  
left JOIN EntityAddress ea    
    ON e.EntityID = ea.EntityID  
LEFT JOIN Staff s   
    ON e.SalesConsID = s.StaffID  
LEFT JOIN (SELECT EntityID, MAX(EntityContactID) AS MaxEntityContactID   
            FROM EntityContact   
            GROUP BY EntityID) ec  
     ON e.EntityID = ec.EntityID  
LEFT JOIN (SELECT EntityID,   
                    CASE WHEN ISNULL(IsDeal, 0) = 0 AND ISNULL(Converted, 0) = 0   
                    THEN 1 ELSE 0 END AS [IsLead]   
            FROM LeadDetails) LD   
    ON e.EntityID = LD.EntityID  
LEFT JOIN (SELECT EntityID,   
                    CASE WHEN ISNULL(IsDeal, 0) = 1 AND ISNULL(Converted, 0) = 0   
                    THEN 1 ELSE 0 END AS [IsDeal]   
            FROM LeadDetails) DD   
    ON e.EntityID = DD.EntityID  
WHERE   
    e.EntityID NOT IN (SELECT DISTINCT EntityID FROM #EntityAddress)   
    AND ea.AddressType like '%Physical%'  
    AND (@EntityName IS NULL OR e.Company LIKE '%' + @EntityName + '%')  
    AND (@Province IS NULL OR CONVERT(VARCHAR(500), ea.Region) LIKE '%' + @Province + '%')  
    AND (@City IS NULL OR CONVERT(VARCHAR(500), ea.City) LIKE '%' + @City + '%')  
    AND (@Country IS NULL OR CONVERT(VARCHAR(500), ea.Country) LIKE '%' + @Country + '%')  
    AND (@IsAdmin = 1 OR e.SalesConsID = @StaffID)  
    AND (@IsLead = 0 OR LD.IsLead = 1)  
    AND (@IsDeal = 0 OR DD.IsDeal = 1)  
	AND (@Divisions IS NULL OR e.EntityID IN (select EntityID from @EntityIDs))
  
  
  
SELECT * from #EntityAddress where RTRIM(LTRIM(ISNULL(Address,''))) <> ''
GO