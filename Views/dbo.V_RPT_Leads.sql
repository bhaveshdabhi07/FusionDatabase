SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE VIEW [dbo].[V_RPT_Leads]
AS
SELECT Distinct
LeadID,
Company, 
[First Name], 
[Surname], 
[Modified By],
[Sales Consultant],
[Sub Sales Consultant],
Phone1, 
Phone2,
Email, 
[Probability], 
[Amount],
[Reoccuring Amount],
[Status], 
[From], 
CONVERT(VARCHAR, [Created],111) as [Created],
[Modified], 
YEAR([Created]) AS [Created Year],
YEAR([Modified]) AS [Modified Year],
DATENAME(MONTH,[Created]) AS [Created Month],
DATENAME(MONTH,[Modified]) AS [Modified Month],
[Last Contact Date],  
[Next Contact Date], 
[LastNoteAdded] as [Last Note/Activity Added],
[Position], 
[Department],
[Industry],
[Region],
[Deal Type],
(select top 1 Country from leadaddress where leadaddress.leadid = a.leadid  ) as [Country],
(select top 1 City from leadaddress where leadaddress.leadid =  a.leadid  ) as [City],
(select top 1 Region from leadaddress where leadaddress.leadid = a.leadid  ) as [Province],
[Count],
[Has Sales Order]
FROM 
(   
    SELECT 
L.LeadID,
Laddr.City,
Laddr.Country,
LAddr.Region As 'Province', 
L.Company, 
L.Firstname as [First Name], 
L.UserID, 
L.LastName as [Surname], 
U.[Modified By], 
L.Phone1, 
L.Phone2,
L.Email, 
L.Possibilty as [Probability],
convert(varchar,cast((isnull(L.Amount,0)) as money),1) as [Amount], 
convert(varchar,cast((isnull(L.ReoccurringAmount,0)) as money),1) as [Reoccuring Amount],
DateModified,
LS.Value as [Status],
LastDate As [Last Contact Date], 
NextDate As [Next Contact Date],
LP.ProductID, 
L.LeadFromID,  
LF.Value as [From],
L.LeadStatus, 
DateCreated as [Created], 
DateModified as [Modified],
L.PositionID,
LK.Value as [Position],
LD.[Department],
L.IndustryID,
LJ.Value as [Industry],
L.RegionID,
LR.Value as [Region],
L.DealTypeID,
LDT.Value as [Deal Type],
K.[Sales Consultant], 
SK.[Sub Sales Consultant],
L.AgentID, 
L.SubSalesConsultantID,
LastDate,
NextDate,
(SELECT TOP 1 NOTE FROM 

(
SELECT LEADID,ISNULL(CallSubject + ' ' ,'')+ ISNULL(CallDescription,'') AS NOTE,CallDate AS [DATEADDED]  FROM CallLog 

UNION ALL

SELECT LEADID,ISNULL(CallSubject + ' ' ,'')+ ISNULL(CallDescription,'') AS NOTE,CallDate AS [DATEADDED]  FROM CanvasCallLog 

UNION ALL

SELECT LEADID,Note,Date AS [DATEADDED] FROM LeadNotes 

) X  WHERE X.LeadID = L.LeadID ORDER BY X.[DATEADDED] DESC ) as [LastNoteAdded],
1 as [Count],
CASE WHEN ISNULL(DM.SOCount,0) > 0 THEN 'Yes' ELSE 'No' END as [Has Sales Order]
--(SELECT TOP 1 Note FROM LeadNotes LN WHERE LN.LeadID = L.LeadID ORDER BY LeadNoteID DESC) as [LastNoteAdded] 
    FROM Lead L
    LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Modified By] FROM Users) U
    ON L.UserID = U.UserID
    LEFT JOIN (SELECT userid, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Sales Consultant] FROM users) K
    ON L.AgentID = K.userid
    LEFT JOIN (SELECT UserID, isnull(Firstname,'') + ' ' + isnull(Surname,'') As [Sub Sales Consultant] FROM Users) SK
    ON L.SubSalesConsultantID = SK.UserID
    LEFT JOIN (SELECT LookupID, Value FROM Lookup) LS
    ON L.LeadStatus = LS.LookupID
    LEFT JOIN (SELECT * FROM LeadProduct) LP
    ON L.LeadID = LP.LeadID
    LEFT JOIN (SELECT LookupID, Value FROM Lookup) LF
    ON L.LeadFromID = LF.LookupID
     LEFT JOIN (SELECT LookupID, Value FROM Lookup) LK
    ON L.PositionID = LK.LookupID
    LEFT JOIN (SELECT LookupID, Value FROM Lookup) LJ
    ON L.IndustryID = LJ.LookupID
        LEFT JOIN (SELECT LookupID, Value FROM Lookup) LR
    ON L.RegionID = LR.LookupID
          LEFT JOIN (SELECT LookupID, Value FROM Lookup) LDT
    ON L.DealTypeID = LDT.LookupID

          LEFT JOIN leadaddress LAddr
    ON L.LeadID = lAddr.LeadID
    LEFT JOIN (select lookupid, value as [Department] from lookup where class like 'department') LD ON LD.LookupID = L.DepartmentID
    LEFT JOIN (SELECT EntityID, EntityContactID FROM EntityContact) EC ON EC.EntityContactID = L.EntityContactID
    LEFT JOIN (SELECT EntityID, AttentionOf, UseEC, COUNT(DocID) as [SOCount] FROM Debtor_Master WHERE DocType in ('Sales Order','Quote') GROUP BY EntityID, AttentionOF, UseEC ) DM
ON (DM.EntityID = EC.EntityID OR DM.EntityID = EC.EntityContactID)
    
) A

GO