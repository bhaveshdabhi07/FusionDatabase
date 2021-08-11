SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO





CREATE VIEW [dbo].[V_RPT_Diary_Report]
as 

SELECT DISTINCT [ID], [Client], [Key], [Type], [Assigned To], [Notes],[Current Status], [Initial status], [Date Captured],[Created By]
FROM
(   --OrderForm / StatusLog SL
	SELECT 
	CONVERT(VARCHAR, SL.LogID) + 'O' AS [ID],
	E.Company AS [Client],
	CONVERT(VARCHAR, FR.OrderID) + ' Order' AS [Key], --OrderID
	ISNULL(SL.OrderType,'') AS [Type],
	ISNULL(SL.AssignedTo,'')  AS [Assigned To],
	' ' AS [Notes],
	ISNULL(SL.CurrentValue,'') AS [Current Status],
	ISNULL(SL.OriginalValue, '') AS [Initial Status],
	ISNULL(SL.LogDate,'') AS [Date Captured],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
	FROM StatusLog SL
LEFT JOIN(SELECT * FROM Users)U ON U.UserID = SL.UserID
--LEFT JOIN (SELECT * FROM Staff)S ON S.StaffID = SL.AssignedTo
LEFT JOIN(SELECT * FROM AssessmentEmailLog)AEL ON AEL.OrderID = SL.OrderID
LEFT JOIN(SELECT * FROM OrderForm)FR ON FR.OrderID = SL.OrderID
LEFT JOIN(SELECT * FROM OrderForm)ORF ON ORF.OrderID = SL.OrderID
LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = ORF.EntityID

        UNION ALL
       
    --Assessment Master AM / Assessment Log AL
	SELECT 
	CONVERT(VARCHAR, AL.LogID) + ' A ' + AM.AssessmentTypename AS [ID],
	NULL AS [Client],
	CONVERT(VARCHAR, AM.OrderID) +' Assessment' AS [Key], --AssessmentID
	ISNULL(AM.AssessmentTypename,'') AS [Type],
	CONVERT(VARCHAR,S.Firstname) + ' ' + CONVERT(VARCHAR, S.Surname) AS [Assigned To],
	' ' AS [Notes],
	ISNULL(AL.CurrentValue,'') AS [Current Status],
	ISNULL(AL.OriginalValue,'')AS [Initial Status],
	ISNULL(AL.LogDate,'') AS [Date Captured],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
	FROM AssessmentLog AL
LEFT JOIN(SELECT * FROM  Risk_Assessment_Master)AM ON AM.AssessmentID = AL.AssessmentID
LEFT JOIN(SELECT * FROM AssessmentEmailLog)AEL ON AEL.AssessmentID = AL.AssessmentID
LEFT JOIN(SELECT * FROM Users)U ON U.UserID = AL.UserID
LEFT JOIN(SELECT * FROM Staff)S ON S.StaffID = AM.SurveyorID
LEFT JOIN(SELECT * FROM OrderForm)ORF ON ORF.OrderID = AL.OrderID
LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = ORF.EntityID

		UNION ALL
 --Email Log
	SELECT 
	CONVERT( VARCHAR, AEL.LogID) + ' AEL' + ' ' + ISNULL(ARM.AssessmentTypeName,'') AS [ID],
	E.Company AS [Client],
	CONVERT(VARCHAR, AEL.OrderID) + ' Emailed' AS [Key],
	ISNULL(ARM.AssessmentTypename,'') AS [Type],
	CONVERT(VARCHAR,S.Firstname) + ' ' + CONVERT(VARCHAR, S.Surname) AS [Assigned To],
	' ' AS [Notes],
	AEL.CurrentStatus AS [CurrentStatus],
	AEL.InitialStatus AS [Initial Status],
	ISNULL(AEL.LogDate,'') AS [Date Captured],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
FROM AssessmentEmailLog AEL
LEFT JOIN(SELECT * FROM AssessmentLog)AL ON AL.OrderID = AEL.OrderID
LEFT JOIN(SELECT * FROM Users)U ON U.UserID = AEL.UserID
LEFT JOIN(SELECT * FROM Risk_Assessment_Master)AM ON AM.OrderID = AEL.OrderID AND AM.AssessmentTypeID = (SELECT TOP 1 LogID FROM StatusLog WHERE ORderID = AM.AssessmentTypeID ORDER BY LogDate Desc)
LEFT JOIN(SELECT AssessmentTypeID, AssessmentTypeName FROM Risk_Assessment_Master)ARM ON ARM.AssessmentTypeID = AEL.AssessmentTypeID 
LEFT JOIN(SELECT * FROM OrderForm)FR ON FR.OrderID = AEL.OrderID
LEFT JOIN(SELECT * FROM StatusLog)SL ON SL.OrderID = AEL.OrderID AND SL.LogID = (SELECT TOP 1 LogID FROM StatusLog WHERE OrderID = AEL.OrderID ORDER BY LogDate DESC)
LEFT JOIN(SELECT * FROM Risk_Assessment)RA ON RA.AssessmentID = AEL.RiskAssessmentID
LEFT JOIN(SELECT * FROM Staff)S ON S.StaffID = AM.SurveyorID
LEFT JOIN(SELECT * FROM OrderForm)ORF ON ORF.OrderID = AEL.OrderID
LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = ORF.EntityID

UNION ALL
----Activity log
SELECT
	CONVERT(VARCHAR, AL.ID) + ' AL ' + [Type] AS [ID],
	E.Company AS [Client],
	CONVERT(Varchar, ISNULL(AL.OrderID, AL.AssessmentID)) + [Type] As [Key],
	ISNULL(AL.[Type],'') AS [Type],
	CONVERT(VARCHAR,EC.Firstname) + ' ' + CONVERT(VARCHAR, EC.Surname) AS [Assigned To],
	AL.Notes AS [Notes],
	' ' AS [CurrentStatus],
	' ' AS [initial Status],
	ISNULL(AL.DateCaptured,'') AS [Date Captured],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
	FROM ACTIVITYLOG AL
	LEFT JOIN(SELECT * FROM Users)U ON U.UserID = AL.AddedBy
	LEFT JOIN(SELECT * FROM EntityContact)EC ON EC.EntityContactID = AL.AssignedTo
	LEFT JOIN(SELECT * FROM OrderForm)ORF ON ORF.OrderID = AL.OrderID
	LEFT JOIN(SELECT * FROM Entity)E ON E.EntityID = ORF.EntityID
)A

--ORDER BY [Date Captured] ASC




GO