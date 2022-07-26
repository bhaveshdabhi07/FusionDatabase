SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Proc [dbo].[SP_GetClientCreditDetails] (@EntityID as INT,@UserID as INT)
as


--Created by		: ???
--Created date		: 2017/08/29 16:03
--Last modified by	: Hal Fynn
--Last modified		: 2018/02/12 10:37


DECLARE @TodayDate varchar(50)
set @TodayDate = convert(varchar, getdate(), 23)


IF OBJECT_ID('tempdb..#CreditLimitData') IS NOT NULL DROP TABLE #CreditLimitData  
  
CREATE TABLE #CreditLimitData  
(  
EntityID int,  
AccountNumber varchar(4000),  
AccountName varchar(4000),  
Currency varchar(4000),  
CreditLimit money,  
PaymentTerms varchar(max),  
Invoiced money,  
[Paid] money,  
[Credited] money,  
[Balance] money,  
[AvailableCredit] money
) 

INSERT INTO #CreditLimitData  
EXEC [SP_API_AccountBalance] @TodayDate, @EntityID , 0, ''

DECLARE @IgnoreMinSellingPrice bit
DECLARE @CreditLimitOverrideBy decimal(18,2)
DECLARE @CreditLimit decimal(18,2)
DECLARE @Balance decimal(18,2)
DECLARE @PaymentTerms nvarchar(max)
SELECT Top 1 @IgnoreMinSellingPrice = isnull(IgnoreMinSellingPrice,0),@CreditLimitOverrideBy = ISNULL(s.CreditLimitOverrideBy,0) FROM Users u join
Staff s on u.StaffID = s.StaffID where userid = @UserID

DECLARE @CreditLimitOverridePerc decimal(18,2)
set @CreditLimitOverridePerc = (SELECT Top 1 isnull(CreditLimitOverridePerc,0) FROM Entity where EntityID = @EntityID)

select top 1 @CreditLimit = CreditLimit,@Balance = Balance,@PaymentTerms = PaymentTerms from #CreditLimitData

IF(@IgnoreMinSellingPrice != 1)
BEGIN
	IF(@CreditLimitOverridePerc > 0)
	BEGIN
		set @CreditLimit = (select (@CreditLimit + ((@CreditLimit * @CreditLimitOverridePerc) / 100)))
	END
	ELSE IF(@CreditLimitOverrideBy > 0)
	BEGIN
		set @CreditLimit = (select (@CreditLimit + ((@CreditLimit * @CreditLimitOverrideBy) / 100)))
	END
END

select @CreditLimit as CreditLimit,@Balance as Balance,@PaymentTerms as PaymentTerms
GO