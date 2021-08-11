SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[ProjectDetails]
@ProjectID int = NULL
As

Begin 

Declare @ActualHours decimal
Declare @BudgetedHrs decimal
Declare @Notes decimal
Declare @Documents decimal


--ACTUAL HOURS THAT HAVE BEEN CAPTURED FOR THAT PROJECT
SELECT @ActualHours =  ISNULL(SUM(ISNULL(HoursDone,0)),0) FROM Timesheet WHERE ProjectID = @ProjectID


--BUDGETED HOURS FOR THE PROJECT
SELECT @BudgetedHrs =
  isnull(SUM(ISNULL(Qty, 0)),0)
FROM (
  --Select Main items
  SELECT
    Qty
   ,Rank
   ,-1000 AS [Rank2]
  FROM Cost_Estimate_Detail CED
  LEFT JOIN (SELECT
      DocID
     ,PreviousDocID
     ,RevisedToDoc
     ,Revision
     ,DocStatus
     ,ProjectID
    FROM Cost_Estimate_Master) CEM
    ON CED.DocID = CEM.DocID
  LEFT JOIN (SELECT
      Entityid
     ,Company
    FROM Entity) E
    ON CED.SupplierID = E.Entityid
  LEFT JOIN (SELECT
      ProjectID
     ,ProjectName
    FROM Projects) P
    ON CED.ProjectID = P.projectID
  WHERE ISNULL(ComponentOfLineID, 0) = 0
  AND ISNULL(CEM.RevisedToDoc, 0) = 0
  AND CEM.DocStatus = 'Accepted'
  AND ISNULL(CED.ProjectID, CEM.ProjectID) = @ProjectID
  AND CEM.DocID NOT IN (SELECT
      DocID
    FROM ProjectBudgetQuotes
    WHERE ProjectID = @ProjectID)) A


--TOTAL NOTES THAT IS LINKED TO THE PROJECT
SELECT @Notes = isnull(COUNT(*),0) FROM Notes WHERE ProjectID = @ProjectID

--TOTAL DOCUMENTS THAT ARE LINKED TO A PROJECT
SELECT @Documents =  isnull(COUNT(*),0) FROM EntityDocument WHERE ProjectID = @ProjectID


Select @ActualHours as ActualHours,@BudgetedHrs as BudgetHours,@Notes as Notes, @Documents as Documents

End
GO