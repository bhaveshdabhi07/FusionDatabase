SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_PROCESS_FLOW_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@TriggerArea as Nvarchar(max),
	@TriggerField as Nvarchar(max),
	@TriggerValue as Nvarchar(max),
	@TriggerSendTo as Nvarchar(max),
	@ProcessFlowIDs as Nvarchar(max) = null
 )
 AS
 BEGIN
--Created by : MUBIN SAIYED
--Created date : 2020/12/24
--Modified by : Hemendra Vanpariya
--Last modified : 2026/03/02
--Comments    : Added p.SendEmail,p.SendAction,p.SendAPI,p.SendSMS,p.SendReminder,p.SendEscalation,p.Iswhatsapp
if @Length = -1 Set @Length = 2147483647  

	select p.ProcessFlowID,p.TriggerArea,p.DivisionID,isnull(dv.Value,'All') Division,p.TriggerField,
	p.TriggerValue,p.SendToCreator,p.SendToSupplier,p.SendToAssignee,p.SendToClient,p.SendToManager,
	p.SendToClientManager,p.SendViaService,p.InActive,p.SendEmail,p.SendSMS,p.SendAction,p.Iswhatsapp,p.SendAPI,p.SendReminder,p.SendEscalation,
	iif(p.SendEmail=1,'Email,','')+iif(p.SendSMS=1,'SMS,','')+iif(p.SendAction=1,'Action,','')+
	iif(p.SendReminder=1,'Reminder,','')+iif(p.SendEscalation=1,'Escalation,','')+iif(p.Iswhatsapp=1,'Whatsapp,','')+iif(p.IsNotificationToUser=1,'Notification,','') ProcessFlowTypes,
	p.SendEmail,p.SendAction,p.SendAPI,p.SendSMS,p.SendReminder,p.SendEscalation,p.Iswhatsapp
	into #ProcessFlow
	from ProcessFlow p
	left join Lookup dv on p.DivisionID=dv.LookupID
	where (@TriggerArea IS NULL OR CharIndex(',' + TriggerArea +',' ,  ',' + @TriggerArea + ',') > 0)
	AND (@TriggerField IS NULL OR CharIndex(',' + TriggerField +',' ,  ',' + @TriggerField + ',') > 0)
	AND (@TriggerValue IS NULL OR CharIndex(',' + TriggerValue +',' ,  ',' + @TriggerValue + ',') > 0)
	AND (@ProcessFlowIDs IS NULL OR CharIndex(',' + convert(varchar,p.ProcessFlowID ) +',' ,  ',' + @ProcessFlowIDs + ',') > 0)
	AND (@TriggerSendTo IS NULL 
	OR (CharIndex(',' + '1' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToCreator,0) = 1)
	OR (CharIndex(',' + '2' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToSupplier,0) = 1)
	OR (CharIndex(',' + '3' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToAssignee,0) = 1)
	OR (CharIndex(',' + '4' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClient,0) = 1)
	OR (CharIndex(',' + '5' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToManager,0) = 1)
    OR (CharIndex(',' + '6' +',' ,  ',' + @TriggerSendTo + ',') > 0 AND ISNULL(SendToClientManager,0) = 1))
	

	Declare @PROCESSCOUNT INT
	--Count Query
	select @PROCESSCOUNT=COUNT(ProcessFlowID) from #ProcessFlow

	--SP
	select @PROCESSCOUNT [RowCount],p.ProcessFlowID,p.TriggerArea,p.DivisionID,p.Division,p.TriggerField,
	p.TriggerValue,p.SendToCreator,p.SendToSupplier,p.SendToAssignee,p.SendToClient,p.SendToManager,
	p.SendToClientManager,p.SendViaService,p.InActive,p.SendEmail,p.SendSMS,p.SendAction,p.Iswhatsapp,p.SendAPI,p.SendReminder,p.SendEscalation,
	iif( LEN(p.ProcessFlowTypes)>0,SUBSTRING(p.ProcessFlowTypes, 1, LEN(p.ProcessFlowTypes)-1),'') ProcessFlowTypes
	from #ProcessFlow p
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN p.TriggerArea END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN p.TriggerArea END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN p.Division END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN p.Division END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN p.TriggerField END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN p.TriggerField END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN p.TriggerValue END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN p.TriggerValue END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN p.SendToCreator END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN p.SendToCreator END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN p.SendToSupplier END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN p.SendToSupplier END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN p.SendToAssignee END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN p.SendToAssignee END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN p.SendToClient END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN p.SendToClient END DESC,
	CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
				THEN p.SendToManager END ASC,
		  CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
				THEN p.SendToManager END DESC,
	CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
				THEN p.SendToClientManager END ASC,
		  CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
				THEN p.SendToClientManager END DESC,
	CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
				THEN p.SendViaService END ASC,
		  CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
				THEN p.SendViaService END DESC,
	CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
				THEN p.ProcessFlowTypes END ASC,
		  CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
				THEN p.ProcessFlowTypes END DESC,
	CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'
				THEN p.InActive END ASC,
		  CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'
				THEN p.InActive END DESC,
	CASE WHEN @SortBy = 0
				THEN p.ProcessFlowID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
END
GO