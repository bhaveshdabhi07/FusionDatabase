SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetWeekwiseProjectBillable] (@StaffID INT,@FirstDate DateTime,@LastDate DateTime,@IsCheckModAssDate bit,@IsCheckModDate bit,@IsAdmin bit,@IsActiveCheck bit) AS
DECLARE @SQL varchar(8000)
SET @SQL = 'Select distinct proj.ProjectID,proj.isBillable,proj.BillingStatusID,proj.ProjectName,proj.ProjectNum from V_PROJ_MOD_MODAS proj
Where 1=1 {ACTIVESCONTIDION} {STAFFCONDITION} {CHECKASSGCONDITION} {CHECKMODCONDITION}'

SET NOCOUNT ON;
IF(@IsActiveCheck=1)
begin
SET @SQL = REPLACE(@SQL,'{ACTIVESCONTIDION}', 'and (proj.PIsInActive != 0 or proj.PIsInActive is null)')
END
ELSE
Begin
SET @SQL = REPLACE(@SQL,'{ACTIVESCONTIDION}', '')
End

IF(@IsAdmin!=1)
begin
SET @SQL = REPLACE(@SQL,'{STAFFCONDITION}', 'and proj.MAStaffID='+Convert(varchar(20),@StaffID))
IF(@IsCheckModAssDate=1)
begin
SET @SQL = REPLACE(@SQL,'{CHECKASSGCONDITION}', 'and ((proj.MAStartDate is null and proj.MAEndDate is null) or ( CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') >= proj.MAStartDate and CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') < proj.MAEndDate) or ( CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''') >= proj.MAStartDate and CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''') < proj.MAEndDate) or ((proj.MAStartDate >= CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') and proj.MAStartDate < CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''')) and (proj.MAEndDate >= CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') and proj.MAEndDate < CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+'''))))')
END
ELSE
Begin
SET @SQL = REPLACE(@SQL,'{CHECKASSGCONDITION}', '')
End
END
ELSE
Begin
SET @SQL = REPLACE(@SQL,'{STAFFCONDITION}', '')
SET @SQL = REPLACE(@SQL,'{CHECKASSGCONDITION}', '')
End


IF(@IsCheckModDate=1)
begin
SET @SQL = REPLACE(@SQL,'{CHECKMODCONDITION}', 'and ((proj.PUseDates = 0 or proj.PUseDates is null) or proj.PUseDates is null or ( CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') >= proj.PDateStart and CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') < proj.PDateEnd) or ( CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''') >= proj.PDateStart and CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''') < proj.PDateEnd) or ((proj.PDateStart >= CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') and proj.PDateStart < CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+''')) and (proj.PDateEnd >= CONVERT(DATE, '''+CONVERT(varchar, @FirstDate, 111)+''') and proj.PDateEnd < CONVERT(DATE, '''+CONVERT(varchar, @LastDate, 111)+'''))))')
END
ELSE
Begin
SET @SQL = REPLACE(@SQL,'{CHECKMODCONDITION}', '')
End
EXEC(@SQL)
GO