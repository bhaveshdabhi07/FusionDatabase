SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[FN_Color_Time_Summary_Per_Workcode]
(
	@ProjectID INT = null,
	@ModuleID INT=null
)
RETURNS float
AS
BEGIN
-- =============================================
-- Author:		MUBIN SAIYED
-- Create Date: 2019-06-12
-- =============================================
DECLARE @HoursDone float;
	    Set @HoursDone = (SELECT SUM(ISNULL(HoursDone, 0)) FROM Timesheet T JOIN DevAppointment da on T.DevApptID = da.DevApptID WHERE 
		T.ProjectID = @ProjectID and T.ModuleID=@ModuleID);	
		RETURN iSNULL(@HoursDone,0)
END
GO