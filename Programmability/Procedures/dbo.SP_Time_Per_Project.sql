SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_Time_Per_Project] (@ProjectID INT)
AS
/***************************************************************************
Created by        :     Dylan Auton
Created date      :     2018/11/16
Last modified by  :     Dylan Auton
Last modified     :     2018/11/16

***************************************************************************/

--TEST VARS
--DECLARE @ProjectID INT
--SET @ProjectID = 312

SELECT
SUM(ISNULL(HoursDone,0))
FROM Timesheet T
WHERE T.ProjectID = @ProjectID
GO