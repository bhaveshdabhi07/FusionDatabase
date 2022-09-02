SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Calculate_Loan]
(
	@CapitalBalance as float,
	@InterestRate as float,
	@RemainingTerm as int,
	@StartDate as datetime,
	@DocID as bigint
)

AS

--------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2022-08-30

--------------------------------------------

/*--Test Params
DECLARE @CapitalBalance as float = 650000
DECLARE @InterestRate as float = 10.5
DECLARE @RemainingTerm as int = 36
DECLARE @StartDate as datetime = '2022-07-01'
DECLARE @DocID as bigint = 1
*/

DECLARE @P as float = @CapitalBalance
DECLARE @r as float = (Select Top 1 ((@InterestRate/100)/12) From LIABILITY_MASTER)
DECLARE @n as int = @RemainingTerm

DECLARE @MonthlyValue float = (Select
								ROUND(@P*(
									@r *
										(POWER((1+@r),(@n)))
										/
										(POWER((1+@r),(@n))-1)
									),2)
								)

DECLARE @RollingCapital money
DECLARE @RollingDate datetime = @StartDate
DECLARE @MonthInterest float


Delete From LIABILITY_SCHEDULE Where DocID = @DocID AND SchedDate >= @StartDate

Set @RollingCapital = @CapitalBalance


WHILE @RemainingTerm > 0
BEGIN
SET @MonthInterest = @RollingCapital * @r
	Insert Into LIABILITY_Schedule (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance)
	Select
		@DocID,
		Dateadd(m,1,@RollingDate),
		ROUND(@MonthInterest,2),
		ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2),
		@MonthlyValue,
		ROUND(@RollingCapital,2) - (ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2))

	SET @RemainingTerm = @RemainingTerm - 1
	SET @RollingDate = DateAdd(m,1,@RollingDate)
	Set @RollingCapital = (Select ISNULL(MIN(Balance),@CapitalBalance) From LIABILITY_SCHEDULE Where DocID = @DocID AND SchedDate >= @StartDate)
END

--Select * From Liability_Schedule
GO