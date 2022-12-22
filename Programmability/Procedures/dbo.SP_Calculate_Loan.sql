SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Calculate_Loan]
(
	@DocID as bigint
)

AS

--------------------------------------------
--Created By	:	Freddy Schlechter
--Created Date	:	2022-08-30

--------------------------------------------

DECLARE @CapitalBalance as float 
DECLARE @InterestRate as float
DECLARE @PrimePlus as float
DECLARE @FixedInterestRate as bit
DECLARE @RemainingTerm as int
DECLARE @StartDate as datetime

DECLARE @IsFixedOverrideRepayment as bit
DECLARE @FixedRepaymentAmount as float
DECLARE @IsDrawdownLoan as bit

Declare @SchedList Table
(
DocID bigint, 
SchedDate datetime, 
IntValue float, 
CapitalValue float, 
MonthlyValue float, 
Balance float,
Type int,
LinkID bigint
)

select TOP 1 @CapitalBalance = TotalLoan,
@InterestRate = OriginalIntrestRate,
@PrimePlus = PrimePlus,
@FixedInterestRate = FixedInterestRate,
@StartDate = OriginalStartDate,
@RemainingTerm = Months,
@IsFixedOverrideRepayment = IsFixedOverrideRepayment,
@FixedRepaymentAmount = FixedRepaymentAmount,
@IsDrawdownLoan = IsDrawdownLoan
from LIABILITY_MASTER where DocID = @DocID

DECLARE @ScheduleCount as int
IF(CAST(@StartDate as date) > CAST(GETDATE() as date))
BEGIN
	delete from LIABILITY_SCHEDULE where DocID = @DocID
END
ELSE 
BEGIN
	set @ScheduleCount = (select COUNT(*) from LIABILITY_SCHEDULE where DocID = @DocID AND CAST(SchedDate as date) < CAST(GETDATE() as date))
END

IF(@ScheduleCount > 0)
BEGIN
	select TOP 1 @CapitalBalance = Balance,@StartDate = SchedDate from LIABILITY_SCHEDULE where DocID = @DocID AND Type IS NULL AND CAST(SchedDate as date) < CAST(GETDATE() as date) order by SchedDate desc
	
	set @RemainingTerm = (select @RemainingTerm - (select COUNT(*) from LIABILITY_SCHEDULE where DocID = @DocID AND Type IS NULL AND CAST(SchedDate as date) < CAST(GETDATE() as date)))
	
END

DECLARE @P as float = @CapitalBalance
DECLARE @r as float = (Select ((@InterestRate/100)/12))
DECLARE @n as int = @RemainingTerm

DECLARE @MonthlyValue float

DECLARE @RollingCapital money
DECLARE @RollingDate datetime = @StartDate
DECLARE @MonthInterest float

Delete From LIABILITY_SCHEDULE Where DocID = @DocID AND CAST(SchedDate as date) > CAST(@StartDate as date)

Set @RollingCapital = @CapitalBalance

IF(ISNULL(@IsFixedOverrideRepayment,0) = 0 AND ISNULL(@FixedRepaymentAmount,0) = 0)
BEGIN
	
	IF(@RemainingTerm != 0)
	BEGIN
	SET @MonthlyValue = (Select
									ROUND(@P*(
										@r *
											(POWER((1+@r),(@n)))
											/
											(POWER((1+@r),(@n))-1)
										),2)
									)
	END
	WHILE @RemainingTerm > 0
	BEGIN
	IF(ISNULL(@IsDrawdownLoan,0) = 1)
	BEGIN
		DECLARE @TempDate datetime
		set @TempDate = Dateadd(m,1,@RollingDate)

		DECLARE @Date datetime
		DECLARE @Amount float
		DECLARE @ID bigint
		DECLARE @Type int
 
		DECLARE DDCursor CURSOR FAST_FORWARD FOR
			select * from
			 (select LineID as ID,DateCreated as Date,DrawdownValue as Amount,1 as Type from LIABILITY_DRAWDOWN where CAST(DateCreated as date) >= CAST(@RollingDate as date) AND CAST(DateCreated as date) < CAST(@TempDate as date) AND DocID = @DocID
			 UNION ALL
			 select LineID as ID,EffectiveDate as Date,Amount,2 as Type from LIABILITY_FEES where CAST(EffectiveDate as date) >= CAST(@RollingDate as date) AND CAST(EffectiveDate as date) < CAST(@TempDate as date) AND DocID = @DocID) DD
			 order by DD.Date
 
		OPEN DDCursor
		FETCH NEXT FROM DDCursor INTO @ID,@Date,@Amount,@Type
		 
		WHILE @@FETCH_STATUS = 0
		BEGIN
		
			Set @RollingCapital = @RollingCapital + @Amount
			Insert Into @SchedList (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance,Type,LinkID)
			Select
			@DocID,
			@Date,
			null,
			null,
			null,
			ROUND(@RollingCapital,2),
			@Type,
			@ID
			FETCH NEXT FROM DDCursor INTO @ID,@Date,@Amount,@Type
		END
		CLOSE DDCursor
		DEALLOCATE DDCursor
	END

	IF((select COUNT(*) from @SchedList) != 0)
	BEGIN
		Insert Into LIABILITY_Schedule (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance,Type,LinkID)
		Select DocID,SchedDate,IntValue,CapitalValue,MonthlyValue,Balance,Type,LinkID from @SchedList order by SchedDate

		set @P = @RollingCapital
		set @MonthlyValue = (Select
								ROUND(@P*(
									@r *
										(POWER((1+@r),(@n)))
										/
										(POWER((1+@r),(@n))-1)
									),2)
								)
	END

	SET @MonthInterest = @RollingCapital * @r
	Insert Into LIABILITY_Schedule (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance)
	Select
		@DocID,
		@RollingDate,
		ROUND(@MonthInterest,2),
		ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2),
		@MonthlyValue,
		ROUND(@RollingCapital,2) - (ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2))

	SET @RemainingTerm = @RemainingTerm - 1
	SET @RollingDate = DateAdd(m,1,@RollingDate)
	Set @RollingCapital = (select ROUND(@RollingCapital,2) - (ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2)))

	delete from @SchedList

END
	END
ELSE
BEGIN
	SET @MonthlyValue = @FixedRepaymentAmount

	WHILE @RollingCapital > 0
	BEGIN

	IF(ISNULL(@IsDrawdownLoan,0) = 1)
	BEGIN
		DECLARE @TempDate1 datetime
		DECLARE @Date1 datetime
		DECLARE @Amount1 float
		DECLARE @ID1 bigint
		DECLARE @Type1 int

		set @TempDate1 = Dateadd(m,1,@RollingDate)

		DECLARE DDCursor CURSOR FAST_FORWARD FOR
			select * from
			 (select LineID as ID,DateCreated as Date,DrawdownValue as Amount,1 as Type from LIABILITY_DRAWDOWN where CAST(DateCreated as date) >= CAST(@RollingDate as date) AND CAST(DateCreated as date) < CAST(@TempDate1 as date) AND DocID = @DocID
			 UNION ALL
			 select LineID as ID,EffectiveDate as Date,Amount,2 as Type from LIABILITY_FEES where CAST(EffectiveDate as date) >= CAST(@RollingDate as date) AND CAST(EffectiveDate as date) < CAST(@TempDate1 as date) AND DocID = @DocID) DD
			 order by DD.Date
 
		OPEN DDCursor
		FETCH NEXT FROM DDCursor INTO @ID1,@Date1,@Amount1,@Type1
		 
		WHILE @@FETCH_STATUS = 0
		BEGIN

			Set @RollingCapital = @RollingCapital + @Amount1
			Insert Into @SchedList (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance,Type,LinkID)
			Select
			@DocID,
			@Date1,
			null,
			null,
			null,
			ROUND(@RollingCapital,2),
			@Type1,
			@ID1
			FETCH NEXT FROM DDCursor INTO @ID1,@Date1,@Amount1,@Type1
		END
		CLOSE DDCursor
		DEALLOCATE DDCursor
	END

	IF((select COUNT(*) from @SchedList) != 0)
	BEGIN

		Insert Into LIABILITY_Schedule (DocID, SchedDate, IntValue, CapitalValue, MonthlyValue, Balance,Type,LinkID)
		Select DocID,SchedDate,IntValue,CapitalValue,MonthlyValue,Balance,Type,LinkID from @SchedList order by SchedDate

	END

	SET @MonthInterest = @RollingCapital * @r
	IF(@MonthlyValue > @RollingCapital)
	BEGIN
		SET @MonthlyValue = @RollingCapital + ROUND(@MonthInterest,2)
	END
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
	Set @RollingCapital = (select ROUND(@RollingCapital,2) - (ROUND(@MonthlyValue,2) - ROUND(@MonthInterest,2)))

	delete from @SchedList

END
END
--Select * From Liability_Schedule



GO