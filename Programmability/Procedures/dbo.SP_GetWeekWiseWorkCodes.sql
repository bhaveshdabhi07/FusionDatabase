SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWeekWiseWorkCodes] (@StaffID INT,@FirstDate DateTime,@LastDate DateTime,@IsCheckModAssDate bit,@IsCheckModDate bit,@IsAdmin bit) AS

--Created by		:	Mubin Said
--Created date		:	2018/03/15 14:38
--Last modified by	:	Hal Fynn
--Last modified		:	2018/04/13 08:16

/*
DECLARE @StaffID as int
DECLARE @FirstDate as datetime
DECLARE @LastDate as datetime
DECLARE @IsCheckModAssDate as bit
DECLARE @IsCheckModDate as bit
DECLARE @IsAdmin as bit

SET @StaffID = 199958
SET @FirstDate = '2018/04/01'
SET @LastDate = '2018/04/07'
SET @IsCheckModAssDate = 1
SET @IsCheckModDate = 1
SET @IsAdmin =0
*/

SELECT Distinct  M.ModuleID, M.ProjectID, M.ModuleName, M.StartDate, M.EndDate
FROM Modules M
LEFT JOIN ModuleAssignees MA
	ON  M.ModuleID = MA.ModuleID
WHERE  
(	
	--Shows all staff if this is an admin user
	MA.StaffID = @StaffID 
	OR 
	@IsAdmin = 1
)
AND
(
	--Uses the module assignee's start and end dates to filter
	(MA.StartDate  is null and MA.EndDate is null) 
	OR
	(@FirstDate BETWEEN MA.StartDate  AND MA.EndDate OR  @LastDate BETWEEN MA.StartDate AND MA.EndDate  OR (@FirstDate <= MA.StartDate AND @LastDate >= MA.EndDate ))
	OR 
	@IsCheckModAssDate = 0
)
AND
(
	--Uses the module's start and end dates to filter
	(isnull(M.UseDates,0) = 0 )
	OR
	(@FirstDate BETWEEN M.StartDate  AND M.EndDate OR  @LastDate BETWEEN M.StartDate AND M.EndDate  OR (@FirstDate <= M.StartDate AND @LastDate >= M.EndDate ))
	OR 
	@IsCheckModDate = 0
)
GO