SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Mass_Staff_Bonus] 
(@AdjustmentPerc FLOAT, @CapturingUserID INT, @StaffIDs VARCHAR(500))
AS


--CREATED BY : Bhavesh Dabhi 
--CREATED DATE : 17/07/2018 5:44 PM

DECLARE @staffid int
DECLARE @date datetime
DECLARE @earningid int
DECLARE @amount decimal(18,2)
DECLARE @dateemployed datetime
DECLARE @occcat int
DECLARE @occlevel int

create table #FinancialTarget
(
	Weight decimal(18,2), 
	tfceperc decimal(18,2)
)

DECLARE globaladjustment CURSOR

STATIC FOR

select 
ap.StaffID,
ap.FromDate as [Date],
ape.EarningID,
ape.Amount,
s.DateEmployed,
s.OccCat,
s.OccLevel
from AccPayroll ap
join AccPayrollEarnings ape on ap.DocID = ape.DocID
join AccPayrollItem api on ape.StockID = api.PayrollItemID
join Staff s on ap.StaffID = s.StaffID
where CharIndex(',' + convert(varchar, ap.StaffID) +',' ,  ',' + @StaffIDs + ',') > 0
AND api.ItemDescription = 'BONUS' AND ape.EarningID NOT IN (select EarningID from PerformanceBonuses where StaffID = 5)
order by ap.FromDate desc

OPEN globaladjustment

IF @@CURSOR_ROWS > 0
BEGIN
	FETCH NEXT FROM globaladjustment INTO @staffid,@date,@earningid,@amount,@dateemployed,@occcat,@occlevel
	WHILE @@Fetch_status = 0
	BEGIN
		DECLARE @DayOfYear int = 0
		DECLARE @AccountPeriod datetime
		DECLARE @ProRataAmount decimal(18,2)
		DECLARE @CalculatedPerc decimal(18,2)
		DECLARE @FinalPerc decimal(18,2)
		DECLARE @FinalAmount decimal(18,2)

		set @AccountPeriod = (select top 1 StartDate from AccAccountingPeriod where IsClosed = 0 order by StartDate)
		IF(@dateemployed is not null AND @AccountPeriod is not null)
		BEGIN
			DECLARE @TotalDays int
			set @TotalDays = (select DATEDIFF(day,@AccountPeriod,@dateemployed) + 1)
			IF(@TotalDays > 0)
			BEGIN
				IF(@TotalDays > 365)
				BEGIN
					set @DayOfYear = 100
				END
				ELSE
				BEGIN
					set @DayOfYear = (((365 - @TotalDays) / 365) * 100)
				END
			END
			ELSE 
			BEGIN
				set @DayOfYear = 100
			END
		END 
		ELSE 
		BEGIN
			set @DayOfYear = 0
		END

		DECLARE @FINCOMP decimal(18,2)
		DECLARE @FINPERC decimal(18,2)

		--select @FINPERC = SUM(Weight), @FINCOMP =  from 
		INSERT INTO #FinancialTarget
		select ISNULL(pbw.Weight,0) as Weight,
		(CASE
		WHEN pft.Score < 80 THEN 0
		WHEN pft.Score >= 80 AND pft.Score <= 100 THEN 
		ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 80),0) + 
		ISNULL(((ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 100),0) - ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 80),0)) / 20) * (pft.Score - 80),0)
		
		WHEN pft.Score >= 100 AND pft.Score <= 110 THEN 
		ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 100),0) + 
		ISNULL(((ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 110),0) - ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 100),0)) / 10) * (pft.Score - 100),0)
		
		WHEN pft.Score >= 110 AND pft.Score <= 120 THEN 
		ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 110),0) + 
		ISNULL(((ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 120),0) - ISNULL((select FinPercOfTFCE from PerformanceBonusMatrix where Role = @occlevel AND Category = @occcat AND FinPercOfTarget = 110),0)) / 10) * (pft.Score - 110),0)
		END) as tfceperc
		from (select * from PerformanceFinancialTarget where OccLevelID = @occlevel AND OccCategoryID = @occcat) pft
		left join
		(select * from PerformanceBonusWeight where Role = @occlevel AND Category = @occcat AND Type = 1) pbw 
		on pft.FinancialTargetID = pbw.KPAKPIID

		set @FINCOMP = (select SUM((((@amount * Weight) / 100) * tfceperc) / 100) from #FinancialTarget)
		set @FINPERC = (select SUM(Weight) from #FinancialTarget)

		set @CalculatedPerc = ((@FINCOMP / @amount) * 100)
		set @ProRataAmount = ((@DayOfYear * @FINCOMP) / 100)

		IF(@AdjustmentPerc < 0)
		BEGIN 
			set @FinalAmount = @ProRataAmount - ((@ProRataAmount * @AdjustmentPerc) / 100)
		END
		ELSE
		BEGIN
			set @FinalAmount = @ProRataAmount + ((@ProRataAmount * @AdjustmentPerc) / 100)
		END

		set @FinalPerc = ((@FinalAmount / @amount) * 100)

		INSERT INTO PerformanceBonuses(TFCEAmount,TFCEDate,FinComp,IndComp,CalculatedAmount,LongTermIncentive,Comment,AdjustmentAmount,AdjustmentPerc,IncentiveBonusPerc,IncentiveBonusAmount,ForfeitableSharePerc,
		PFPerc,PFAmount,GrossTotalPerc,GrossTotalAmount,PFDeductionAmount,FinalNetBonusPerc,FinalNetBonusAmount,StaffID,DateCaptured,DateApproved,CapturedByUserID,ApprovedByUserID,IsApproved,EarningID,GlobalAdjustmentPerc)
		values(@amount,@date,@FINCOMP,0,@FINCOMP,'No',null,0,0,0,0,0,0,0,@FinalPerc,@FinalAmount,0,@FinalPerc,@FinalAmount,@staffid,GETDATE(),null,@CapturingUserID,null,null,@earningid,@AdjustmentPerc)

		truncate table #FinancialTarget

		FETCH NEXT FROM globaladjustment INTO @staffid,@date,@earningid,@amount,@dateemployed,@occcat,@occlevel 
	END
END
 
drop table #FinancialTarget
CLOSE globaladjustment
DEALLOCATE globaladjustment
SET NOCOUNT OFF 

SELECT @@ROWCOUNT;
GO