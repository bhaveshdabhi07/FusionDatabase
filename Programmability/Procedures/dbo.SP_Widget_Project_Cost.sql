SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Widget_Project_Cost]
(
	@StartDate datetime,
	@EndDate datetime,
	@ProjectIDs nvarchar(max)
)

AS

--------------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2022-08-24

-------------------------------------------------

/*--Test Params
DECLARE @StartDate datetime = '2021-03-01'
DECLARE @EndDate datetime = '2022-08-25'
DECLARE @ProjectIDs nvarchar(max) = NULL
*/

Select
	SUM(T.HoursDone * RA.RateAmount),
	P.ProjectName
From Timesheet T
Left Join (Select * From RateCardAmount Where IsCostToCompany = 1) RA
ON T.ProjectID = RA.ProjectID
AND T.ModuleID = RA.ModuleID
AND T.DeveloperID = RA.ConsultantID
AND T.TimesheetDate BETWEEN RA.ValidFrom AND RA.ValidTo
Left Join Users U
ON T.DeveloperID = U.USerID	
Left Join Staff S
ON U.StaffID = S.StaffID
Left Join Projects P
ON T.ProjectID = P.ProjectID
Where T.TimesheetDate BETWEEN @StartDate AND @EndDate
AND (@ProjectIDs is null OR CharIndex(',' + convert(varchar,T.ProjectID) +',' ,  ',' + @ProjectIDs + ',') > 0)
group By P.ProjectName
GO