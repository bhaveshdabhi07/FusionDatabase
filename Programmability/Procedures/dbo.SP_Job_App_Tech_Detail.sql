SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Job_App_Tech_Detail] (@UserID INT,@ProjectID INT)
AS
/***************************************************************************
Created by : Dylan Auton
Created date : 2018/11/13
Last modified by : Charl Wessels - van As
Last modified : 2020/08/06
***************************************************************************/

--TEST VARS
--DECLARE @UserID INT
--SET @UserID = 1
--DECLARE @ProjectID INT
--SET @ProjectID = 5033

SELECT TOP 1
CONVERT(VARCHAR,ISNULL(E.Company,'')) AS [ClientName],
CONVERT(VARCHAR,ISNULL(EC.Firstname,'') + ' ' + ISNULL(EC.Surname,'')) As [ContactName],
CONVERT(VARCHAR,EA.Address1) AS Address1,
--CONVERT(VARCHAR,EA.Address2) AS Address2,
--CONVERT(VARCHAR,EA.Address3) AS address3,
CONVERT(VARCHAR,EA.City) AS City,
CONVERT(VARCHAR,EA.Region) AS Region,
CONVERT(VARCHAR,EA.CODE) AS CODE,
CONVERT(VARCHAR,ISNULL(P.ProjectID,'')) AS CSNO,
CONVERT(VARCHAR,ISNULL(EC.Phone1,EC.Cell)) as ClientPO,
CONVERT(VARCHAR,isnull(L.Value,'')) as [Type],
CONVERT(INT,L.lookupID) as [TypeID],
CONVERT(VARCHAR,ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,'')) as Coordinator ,

CONVERT(VARCHAR,ISNULL(S.Email,'')) as CoordinatorEmail ,

CONVERT(VARCHAR,ISNULL(ST.Firstname,'') + ' ' + ISNULL(ST.Surname,'')) as Technician,
CONVERT(VARCHAR,P.ProjectNotes) As [JobDescription],
CONVERT(VARCHAR,P.ProjectNum) AS [JobCode],
CONVERT(VARCHAR,L1.Value) AS [Status],
CONVERT(INT,L1.LookupID) AS [StatusID],
P.DateStart AS DateStart,
P.DateEnd AS DateEnd,
CONVERT(VARCHAR,ISNULL(P.CompletionNotes,'')) as ProjectNotes

FROM Projects P
LEFT JOIN Entity E
ON E.EntityID = P.EntityID
LEFT JOIN (SELECT MAX(EntityAddressID) as ID, ENTITYID FROM EntityAddress WHERE AddressType = 'Physical' GROUP BY EntityID)EAMax
ON EAMax.ENTITYID = P.EntityID
LEFT JOIN EntityAddress EA
ON EA.EntityaddressID = EAMax.ID
LEFT JOIN entityContact EC
ON EC.EntitycontactID = P.EntityContactID
LEFT JOIN Lookup L
ON L.LookupID = P.ProjectTypeID
LEFT JOIN Lookup L1
ON L1.LookupID = P.ProjectStateID
LEFT JOIN Staff S
ON S.StaffID = P.ProjectManagerID
LEFT JOIN Users U
ON U.UserID = @UserID
LEFT JOIN Staff ST
ON S.StaffID = U.StaffID
LEFT JOIN  JobTechnician JT
ON JT.ProjectID = P.ProjectID AND JT.StaffID = U.StaffID AND JT.IsTechnician='true'
WHERE P.ProjectID = @ProjectID
GO