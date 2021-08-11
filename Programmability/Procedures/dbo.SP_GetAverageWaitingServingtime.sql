SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO








CREATE Procedure [dbo].[SP_GetAverageWaitingServingtime]
@WaitingStartDate date,
@WaitingEndDate date,
@ServingStartDate date,
@ServingEndDate date
AS
Begin

	declare @WaitingTickets as float
	declare @ServingTickets as float
	declare @WaitingTime as float
	declare @ServeTime as float
	declare @WT as int
	declare @ST as int
	declare @AverageWaitingtime varchar(20)
	declare @AverageServetime varchar(20)

	set @WaitingTickets = (select COUNT(*) from Perx_Tickets where (Convert(date,TransactionDate) >= Convert(date,@WaitingStartDate) OR @WaitingStartDate is null) and (Convert(date,TransactionDate) <= Convert(date,@WaitingEndDate) OR @WaitingEndDate is null))
	set @ServingTickets = (select COUNT(*) from Perx_Tickets where (Convert(date,TransactionDate) >= Convert(date,@ServingStartDate) OR @ServingStartDate is null) and (Convert(date,TransactionDate) <= Convert(date,@ServingEndDate) OR @ServingEndDate is null))
	set @WaitingTime = (select SUM(((LEFT(WaitingTime, CHARINDEX(':',WaitingTime)-1)) * 60 * 60) + ((LEFT(SUBSTRING(WaitingTime, CHARINDEX(':',WaitingTime)+1,LEN(WaitingTime)), CHARINDEX(':',SUBSTRING(WaitingTime, CHARINDEX(':',WaitingTime)+1,LEN(WaitingTime)))-1)) * 60) + (REVERSE(LEFT(REVERSE(WaitingTime), CHARINDEX(':',REVERSE(WaitingTime))-1)))) from Perx_Tickets where (Convert(date,TransactionDate) >= Convert(date,@WaitingStartDate) OR @WaitingStartDate is null) and (Convert(date,TransactionDate) <= Convert(date,@WaitingEndDate) OR @WaitingEndDate is null))
	set @ServeTime = (select SUM(((LEFT(ServeTime, CHARINDEX(':',ServeTime)-1)) * 60 * 60) + ((LEFT(SUBSTRING(ServeTime, CHARINDEX(':',ServeTime)+1,LEN(ServeTime)), CHARINDEX(':',SUBSTRING(ServeTime, CHARINDEX(':',ServeTime)+1,LEN(ServeTime)))-1)) * 60) + (REVERSE(LEFT(REVERSE(ServeTime), CHARINDEX(':',REVERSE(ServeTime))-1)))) from Perx_Tickets where (Convert(date,TransactionDate) >= Convert(date,@ServingStartDate) OR @ServingStartDate is null) and (Convert(date,TransactionDate) <= Convert(date,@ServingEndDate) OR @ServingEndDate is null))

	set @WT = (CASE WHEN @WaitingTickets = 0 THEN 0 ELSE (@WaitingTime / @WaitingTickets) END)
	set @ST = (CASE WHEN @ServingTickets = 0 THEN 0 ELSE (@ServeTime / @ServingTickets) END )


	set @AverageWaitingtime =  (SELECT RIGHT('0' + CAST(@WT / 3600 AS VARCHAR),2) + ':' + RIGHT('0' + CAST((@WT / 60) % 60 AS VARCHAR),2)+ ':' + RIGHT('0' + CAST(@WT % 60 AS VARCHAR),2))
	set @AverageServetime =  (SELECT RIGHT('0' + CAST(@ST / 3600 AS VARCHAR),2) + ':' + RIGHT('0' + CAST((@ST / 60) % 60 AS VARCHAR),2)+ ':' + RIGHT('0' + CAST(@ST % 60 AS VARCHAR),2))

	select @AverageWaitingtime
	select @AverageServetime

End
GO