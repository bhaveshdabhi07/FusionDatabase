SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_RPT_Sales_By_Entity] (@Date datetime,  @EntityID bigint,  @NoMonthsToShow int = 3)
AS

--Created by		:	Hal Fynn
--Created date		:	2018/06/04 10:24
--Last modified by	:	Hal Fynn
--Last modified		:	2018/06/04 10:24


SET @Date = convert(varchar,year(@Date)) + '/' + convert(varchar,month(@Date)) + '/01 00:00:00'
IF @NoMonthsToShow > 12 
BEGIN
	SET @NoMonthsToShow = 12
END

DECLARE @Temp as TABLE
(
[RPTYear]  int,
[RPTMonth] int,
[RPTAmount] money
)

--Get data and group it
INSERT INTO @Temp (RPTYear, RPTMonth, RPTAmount )
SELECT
Year(DM.DateCompleted),
Month(DM.DateCompleted),
Sum(CASE when doctype in  ('Credit Note', 'Payment Receipt') then -1 ELSE 1 END * ([Total Ex. VAT] / isnull(DM.ROE,1))) as [Total Ex. VAT]
FROM DEBTOR_MASTER DM
LEFT JOIN (SELECT DocID, Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100) * (1+ isnull(HandlingFeePerc,0) /100 )) as [Total Ex. VAT],
                Sum(PriceEx * Qty * ((100 - isnull(Discperc,0))/100)  * (1+ isnull(HandlingFeePerc,0) /100 ) * (isnull(Tax,0) /100 + 1) ) as [Total Incl. VAT], 
                Cast(sum(isnull(CostPriceEx,0) * qty) as money) as [Est. Cost], 
                Sum(PriceEx * Qty * (( isnull(Discperc,0) )/100)) as [Total Discount]
                FROM DEBTOR_DETAIL WHERE isnull(ComponentOfLineID,0) = 0 Group by Docid) DD
ON DM.DocID = DD.Docid
WHERE DM.DocType in ('Invoice', 'Credit Note')
AND DM.DocStatus = 'Completed'
AND DM.DateCompleted BETWEEN DateAdd(Month,- (@NoMonthsToShow +12 ), @Date) AND dateadd(month,1,@Date)
AND (DM.EntityID = @EntityID /*OR @EntityID = 0*/)
GROUP BY Year(DM.DateCompleted),Month(DM.DateCompleted)


--Create Report table
DECLARE @i as int
DECLARE @SSQL as varchar(8000)
SET @i = @NoMonthsToShow 

DECLARE  @SalesRPT TABLE
(
[IDRank] int identity (1,1),
SalesMonth varchar(50),
PreviousPeriodAmt money,
CurrentPeriodAmt money
)

WHILE @i >= 0 BEGIN
	INSERT INTO @SalesRPT (SalesMonth, PreviousPeriodAmt, CurrentPeriodAmt )
	SELECT 
	CASE [RPTMonth]
		WHEN 1 THEN 'Jan'
		WHEN 2 THEN 'Feb'
		WHEN 3 THEN 'Mar'
		WHEN 4 THEN 'Apr'
		WHEN 5 THEN 'May'
		WHEN 6 THEN 'Jun'
		WHEN 7 THEN 'Jul'
		WHEN 8 THEN 'Aug'
		WHEN 9 THEN 'Sep'
		WHEN 10 THEN 'Oct'
		WHEN 11 THEN 'Nov'
		WHEN 12 THEN 'Dec'
	END,
	sum(CASE WHEN RPTYear  = Year(DateAdd (month,- (@i +12), @Date)) THEN [RPTAmount] ELSE 0 END) as [LastYearAmt],
	sum(CASE WHEN RPTYear  = Year(DateAdd (month,- (@i), @Date)) THEN [RPTAmount] ELSE 0 END) as [ThisYearAmt]
	FROM @Temp 
	WHERE [RPTMonth] = month(DateAdd (month,- @i, @Date))
	GROUP BY [RPTMonth]

	SET @i = @i - 1
END

SELECT SalesMonth, PreviousPeriodAmt, CurrentPeriodAmt  FROM @SalesRPT ORDER BY IDRank
GO