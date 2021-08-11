SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE VIEW [dbo].[V_RPT_Tracking]
as 

SELECT DISTINCT [OrderID], [ID], [Key], [Type], [Assigned To],[Current Status], [Initial status], [Date Assigned],[Created By]
FROM
(   --OrderForm / StatusLog SL
	SELECT 
	ISNULL(SL.OrderID,'') AS OrderID,
	CONVERT(VARCHAR, SL.LogID) + 'O' AS [ID],
	CONVERT(VARCHAR, FR.OrderID) + ' Order' AS [Key], --OrderID
	ISNULL(SL.OrderType,'') AS [Type],
	ISNULL(SL.AssignedTo,'')  AS [Assigned To],
	ISNULL(SL.CurrentValue,'') AS [Current Status],
	ISNULL(SL.OriginalValue, '') AS [Initial Status],
	ISNULL(SL.LogDate,'') AS [Date Assigned],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
	FROM StatusLog SL
LEFT JOIN(SELECT * FROM Users)U ON U.UserID = SL.UserID
--LEFT JOIN (SELECT * FROM Staff)S ON S.StaffID = SL.AssignedTo
LEFT JOIN(SELECT * FROM AssessmentEmailLog)AEL ON AEL.OrderID = SL.OrderID
LEFT JOIN(SELECT * FROM OrderForm)FR ON FR.OrderID = SL.OrderID

        UNION ALL
       
    --Assessment Master AM / Assessment Log AL
	SELECT 
	ISNULL(AL.OrderID,'')AS [OrderID],
	CONVERT(VARCHAR, AL.LogID) + ' A ' + AM.AssessmentTypename AS [ID],
	CONVERT(VARCHAR, AM.OrderID) +' Assessment' AS [Key], --AssessmentID
	ISNULL(AM.AssessmentTypename,'') AS [Type],
	CONVERT(VARCHAR,S.Firstname) + ' ' + CONVERT(VARCHAR, S.Surname) AS [Assigned To],
	ISNULL(AL.CurrentValue,'') AS [Current Status],
	ISNULL(AL.OriginalValue,'')AS [Initial Status],
	ISNULL(AL.LogDate,'') AS [Date Assigned],
	CONVERT(VARCHAR,U.FirstName) + ' ' + CONVERT(VARCHAR, U.Surname) AS [Created By]
	FROM AssessmentLog AL
LEFT JOIN(SELECT * FROM  Risk_Assessment_Master)AM ON AM.AssessmentID = AL.AssessmentID
LEFT JOIN(SELECT * FROM AssessmentEmailLog)AEL ON AEL.AssessmentID = AL.AssessmentID
LEFT JOIN(SELECT * FROM Users)U ON U.UserID = AL.UserID
LEFT JOIN(SELECT * FROM Staff)S ON S.StaffID = AM.SurveyorID

		UNION ALL
     --Email Log
	SELECT 
	ISNULL(AEL.OrderID,'') AS [OrderID],
	CONVERT( VARCHAR, AEL.LogID) + ' AEL' + ' ' + ISNULL(ARM.AssessmentTypeName,'') AS [ID],
	CONVERT(VARCHAR, AEL.OrderID) + ' Emailed' AS [Key],
	ISNULL(ARM.AssessmentTypename,'') AS [Type],
	CONVERT(VARCHAR,S.Firstname) + ' ' + CONVERT(VARCHAR, S.Surname) AS [Assigned To],
	AEL.CurrentStatus AS [CurrentStatus],
	AEL.InitialStatus AS [Initial Status],
	ISNULL(AEL.LogDate,'') AS [Date Assigned],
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
        

)A


GO