SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_COMPLETE_PROJECT]
@UserID as INT,
@ProjectID as INT,
@DateCompleted as DATETIME
AS

UPDATE Projects 
SET DateEnd = @DateCompleted,
DateCompleted = @DateCompleted,
IsComplete = 1,
DateModified = getdate(),
ModifiedBy = @UserID 
WHERE ProjectID = @ProjectID 
AND isnull(IsComplete,0) = 0 

DELETE FROM ModuleAssignees WHERE ModAssID in 
(
       SELECT ModAssID FROM ModuleAssignees MA
       LEFT JOIN (SELECT ModuleID, ProjectID FROM Modules) M
       ON MA.ModuleID = M.ModuleID 
       LEFT JOIN (SELECT ProjectID, IsComplete FROM PRojects ) P
       ON M.ModuleID = P.ProjectID 
       WHERE P.IsComplete = 1 
)
GO