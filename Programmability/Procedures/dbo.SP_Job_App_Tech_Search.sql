SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Job_App_Tech_Search] 
(
@UserID INT,
@SearchValue VARCHAR(100) = ''
)
AS
/***************************************************************************
Created by : Dylan Auton
Created date : 2018/11/13
Last modified by : Charl Wessels - van As
Last modified : 2019/02/01

-- exec SP_Job_App_Tech_Search 1,''
***************************************************************************/

--TEST VARS
--DECLARE @UserID INT
--SET @UserID = 1
--DECLARE @SearchValue VARCHAR(100)
--SET @SearchValue = ''

SELECT
--JobTechnicianID ,
CONVERT(varchar,P.Projectname) AS CSNO,
CONVERT(varchar,E.Company) AS Company,
CONVERT(varchar,L.Value) as [Value],
CONVERT(int,P.ProjectID) as ProjectID,
P.DateStart as DateStartD,
P.DateEnd as DateEndD

FROM Projects P
LEFT JOIN Entity E ON E.EntityID = P.EntityID
LEFT JOIN Lookup L ON L.LookupID = P.ProjectStateID
LEFT JOIN Users U ON U.UserID = @UserID
LEFT JOIN JobTechnician JT ON JT.StaffID = U.Userid AND JT.ProjectID = P.ProjectID AND JT.IsTechnician='true'

WHERE ISNULL(P.isJob,0) = 1
AND ISNULL(P.IsComplete,0) = 0
AND JT.JobTechnicianID IS NOT NULL	
AND (E.Company LIKE '%'+ @SearchValue + '%' OR L.Value LIKE '%'+@SearchValue + '%' OR P.Projectname LIKE '%'+ @SearchValue + '%' OR @SearchValue = '') 
AND P.ProjectStateID NOT IN (541,545,547) -- (Removed, Complete or Closed)


-------------
GO