SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_CLAIM_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@RoleID AS INT,
	@UserID AS INT,
	@IsAdmin AS bit,
	@IsRestrictClaim AS bit,
	@StaffID AS INT,
	@CreatedFromDate as Datetime,
	@CreatedToDate as Datetime,
	@ActualFromDate as Datetime,
	@ActualToDate as Datetime,
	@AuthFromDate as Datetime,
	@AuthToDate as Datetime,
	@ProjectID as int,
	@CreatedByList as varchar(max),
	@ClientID as int,
	@Workcode as int,
	@Division as varchar(max),
	@JobDepartment as varchar(max),
	@BillingStatus as varchar(max),
	@DocStatus as varchar(max),
	@Reference as varchar(max) = null,
	@CodeDesc as varchar(max),
	@ProcessedByList as varchar(max),
	@ProjectName as varchar(1000),
	@WorkcodeName as varchar(1000),
	@Task as varchar(max),
	@SubTask as varchar(max),
	@ClaimIDs as nvarchar(max) = null,
	@Search as nvarchar(max) = null,
	@PageType as nvarchar(max) = null
	)
	AS 
	--Created by : MUBIN SAIYED
--Created date : 2019/05/18
--Modified by : Bhavesh Dabhi
--Last modified : 05-08-20212
--Comments    : Added Project ID in list
	BEGIN
	if @Length = -1 Set @Length = 2147483647 

	Declare @Count int=0

	select @Count=COUNT(clm.DocID)
	from V_CLAIM_LIST clm
	where (@CreatedFromDate IS NULL OR CAST(clm.DateCreated as Date) >= CAST(@CreatedFromDate as Date))
	and (@CreatedToDate IS NULL OR cast(clm.DateCreated as date) <= CAST(@CreatedToDate as date))
	and (@ActualFromDate IS NULL OR CAST(clm.ActualClaimDate as date) >= CAST(@ActualFromDate as date))
	and (@ActualToDate IS NULL OR cast(clm.ActualClaimDate as date) <= CAST(@ActualToDate as date))
	and (@AuthFromDate IS NULL OR CAST(clm.DateCompleted as date) >= CAST(@AuthFromDate as date))
	and (@AuthToDate IS NULL OR cast(clm.DateCompleted as date) <= CAST(@AuthToDate as date))
	and (@ProjectID IS NULL OR clm.ProjectID = @ProjectID)
	and (@ClientID IS NULL OR clm.ClientID = @ClientID)
	and (@Workcode IS NULL OR clm.Workcode = @Workcode)
	and (@ProjectName IS NULL OR clm.ProjectName LIKE '%' + @ProjectName + '%')
	and (@WorkcodeName IS NULL OR clm.WorkcodeDetail LIKE '%' + @WorkcodeName + '%')
	and ((@CodeDesc IS NULL OR clm.StockDescription like '%'+ @CodeDesc + '%') or (@CodeDesc IS NULL OR clm.StockCode= @CodeDesc))
	and (@ClaimIDs is null or @ClaimIDs = '' OR CharIndex(',' + convert(varchar,clm.DocID ) +',' ,  ',' + @ClaimIDs + ',') > 0) 
	and (@Task is null or @Task = '' OR CharIndex(',' + convert(varchar,clm.TaskID ) +',' ,  ',' + @Task + ',') > 0) 
	and (@SubTask is null or @SubTask = '' OR CharIndex(',' + convert(varchar,clm.SubTaskID ) +',' ,  ',' + @SubTask + ',') > 0) 
	and (@CreatedByList is null or @CreatedByList = '' OR CharIndex(',' + convert(varchar,clm.CreatedBy ) +',' ,  ',' + @CreatedByList + ',') > 0) 
	and (@Division is null or @Division = '' OR CharIndex(',' + convert(varchar,clm.DivisionID ) +',' ,  ',' + @Division + ',') > 0) 
	and (@JobDepartment is null or @JobDepartment = '' OR CharIndex(',' + convert(varchar,clm.JobDepartmentID ) +',' ,  ',' + @JobDepartment + ',') > 0) 
	and (@BillingStatus is null or @BillingStatus = '' OR CharIndex(',' + convert(varchar,clm.BillingStatus ) +',' ,  ',' + @BillingStatus + ',') > 0)
	and ((@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr1 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or(@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr2 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or (@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr3 ) +',' ,  ',' + @ProcessedByList + ',') > 0))
	and (@DocStatus is null or @DocStatus = '' OR CharIndex(',' + convert(varchar,clm.DocStatus ) +',' ,  ',' + @DocStatus + ',') > 0)
	and (@Reference is null or @Reference = '' OR CharIndex(',' + convert(varchar,clm.ReferenceID ) +',' ,  ',' + @Reference + ',') > 0)
	and ((@IsRestrictClaim = 1 and ((clm.ProjectID in (select ProjectID from ProjectManagers where StaffID = @StaffID)) or clm.CreatedBy = @UserID)) OR
	(@IsRestrictClaim= 0 and (@IsAdmin =1 or (@IsAdmin= 0 and (clm.CreatedBy in 
	(select usr.UserID  from Users usr 
	where usr.UserID IN (select UserID from OnlineClaimApproval where ForUserID = @UserID)
	 or UserID = @UserID))))))
	 and (
		@Search is null
		OR ( 
			clm.Firstname+' '+clm.Surname LIKE '%' + @Search + '%' 
			OR clm.EmployeeNo LIKE '%' + @Search + '%' 
			OR clm.DocNo LIKE '%' + @Search + '%'
			OR clm.DivisionName LIKE '%' + @Search + '%'	
			OR clm.Appr1Name LIKE '%' + @Search + '%'
			OR clm.Appr2Name LIKE '%' + @Search + '%'
			OR clm.Appr3Name LIKE '%' + @Search + '%'
			OR clm.StockCode LIKE '%' + @Search + '%'
			OR clm.ApprComments LIKE '%' + @Search + '%'
		)
	 )
	
	select @Count as 'RowCount',
	*,
	ISNULL((select TOP 1 svc.StatusColor from StatusViewColumn svc join Lookup cs on svc.StatusID = cs.LookupID where svc.UserID = @UserId AND cs.Value = clm.DocStatus AND svc.isListStatus = 1 AND svc.ClassType = 'ClaimStatus'),
			ISNULL((select TOP 1 svc.StatusColor from StatusViewColumn svc join Lookup cs on svc.StatusID = cs.LookupID where svc.RoleID = @RoleID AND cs.Value = clm.DocStatus AND svc.isListStatus = 1 AND svc.ClassType = 'ClaimStatus'),'#000000')) as StatusColor
	from V_CLAIM_LIST clm
	where (@CreatedFromDate IS NULL OR CAST(clm.DateCreated as Date) >= CAST(@CreatedFromDate as Date))
	and (@CreatedToDate IS NULL OR cast(clm.DateCreated as date) <= CAST(@CreatedToDate as date))
	and (@ActualFromDate IS NULL OR CAST(clm.ActualClaimDate as date) >= CAST(@ActualFromDate as date))
	and (@ActualToDate IS NULL OR cast(clm.ActualClaimDate as date) <= CAST(@ActualToDate as date))
	and (@AuthFromDate IS NULL OR CAST(clm.DateCompleted as date) >= CAST(@AuthFromDate as date))
	and (@AuthToDate IS NULL OR cast(clm.DateCompleted as date) <= CAST(@AuthToDate as date))
	and (@ProjectID IS NULL OR clm.ProjectID = @ProjectID)
	and (@ClientID IS NULL OR clm.ClientID = @ClientID)
	and (@Workcode IS NULL OR clm.Workcode = @Workcode)
	and (@ProjectName IS NULL OR clm.ProjectName LIKE '%' + @ProjectName + '%')
	and (@WorkcodeName IS NULL OR clm.WorkcodeDetail LIKE '%' + @WorkcodeName + '%')
	and ((@CodeDesc IS NULL OR clm.StockDescription like '%'+ @CodeDesc + '%') or (@CodeDesc IS NULL OR clm.StockCode= @CodeDesc))
	and (@ClaimIDs is null or @ClaimIDs = '' OR CharIndex(',' + convert(varchar,clm.DocID ) +',' ,  ',' + @ClaimIDs + ',') > 0) 
	and (@Task is null or @Task = '' OR CharIndex(',' + convert(varchar,clm.TaskID ) +',' ,  ',' + @Task + ',') > 0) 
	and (@SubTask is null or @SubTask = '' OR CharIndex(',' + convert(varchar,clm.SubTaskID ) +',' ,  ',' + @SubTask + ',') > 0) 
	and (@CreatedByList is null or @CreatedByList = '' OR CharIndex(',' + convert(varchar,clm.CreatedBy ) +',' ,  ',' + @CreatedByList + ',') > 0) 
	and (@Division is null or @Division = '' OR CharIndex(',' + convert(varchar,clm.DivisionID ) +',' ,  ',' + @Division + ',') > 0) 
	and (@JobDepartment is null or @JobDepartment = '' OR CharIndex(',' + convert(varchar,clm.JobDepartmentID ) +',' ,  ',' + @JobDepartment + ',') > 0) 
	and (@BillingStatus is null or @BillingStatus = '' OR CharIndex(',' + convert(varchar,clm.BillingStatus ) +',' ,  ',' + @BillingStatus + ',') > 0)
	and ((@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr1 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or(@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr2 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or (@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr3 ) +',' ,  ',' + @ProcessedByList + ',') > 0))
	and (@DocStatus is null or @DocStatus = '' OR CharIndex(',' + convert(varchar,clm.DocStatus ) +',' ,  ',' + @DocStatus + ',') > 0)
	and (@Reference is null or @Reference = '' OR CharIndex(',' + convert(varchar,clm.ReferenceID ) +',' ,  ',' + @Reference + ',') > 0)
	and ((@IsRestrictClaim = 1 and ((clm.ProjectID in (select ProjectID from ProjectManagers where StaffID = @StaffID)) or clm.CreatedBy = @UserID)) OR
	(@IsRestrictClaim= 0 and (@IsAdmin =1 or (@IsAdmin= 0 and (clm.CreatedBy in 
	(select usr.UserID  from Users usr 
	where usr.UserID IN (select UserID from OnlineClaimApproval where ForUserID = @UserID)
	 or UserID = @UserID))))))
	 and (
		@Search is null 
		OR ( 
			clm.Firstname+' '+clm.Surname LIKE '%' + @Search + '%' 
			OR clm.EmployeeNo LIKE '%' + @Search + '%' 
			OR clm.DocNo LIKE '%' + @Search + '%'
			OR clm.DivisionName LIKE '%' + @Search + '%'	
			OR clm.Appr1Name LIKE '%' + @Search + '%'
			OR clm.Appr2Name LIKE '%' + @Search + '%'
			OR clm.Appr3Name LIKE '%' + @Search + '%'	
			OR clm.StockCode LIKE '%' + @Search + '%'
			OR clm.ApprComments LIKE '%' + @Search + '%'
		)	
	 )
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN DocNo END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN DocNo END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN ClientName END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN ClientName END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN DivisionName END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN DivisionName END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN JobDepartmentName END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN JobDepartmentName END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN CreatedName END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN CreatedName END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN DateCreated END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN DateCreated END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN ActualClaimDate END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN ActualClaimDate END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN BillingStatus END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN BillingStatus END DESC,
	CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
				THEN DocStatus END ASC,
		  CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
				THEN DocStatus END DESC,
	CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
				THEN Approvers END ASC,
		  CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
				THEN Approvers END DESC,
	CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
				THEN DateCompleted END ASC,
		  CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
				THEN DateCompleted END DESC,
	CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
				THEN StockDescription END ASC,
		  CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
				THEN StockDescription END DESC,
		CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
				THEN EmployeeNo END ASC,
		CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
				THEN EmployeeNo END DESC,
		CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'
				THEN ProjectName END ASC,
		  CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'
				THEN ProjectName END DESC,
	CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'
				THEN ROE END ASC,
		  CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'
				THEN ROE END DESC,
	CASE WHEN @SortBy = 19 AND @SortOrder = 'ASC'
				THEN WorkcodeDetail END ASC,
		  CASE WHEN @SortBy = 19 AND @SortOrder = 'DESC'
				THEN WorkcodeDetail END DESC,
	CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'
				THEN Task END ASC,
		  CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'
				THEN Task END DESC,
	CASE WHEN @SortBy = 21 AND @SortOrder = 'ASC'
				THEN SubTask END ASC,
		  CASE WHEN @SortBy = 21 AND @SortOrder = 'DESC'
				THEN SubTask END DESC,
	CASE WHEN @SortBy = 0  
				THEN DocNo END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY
	

	Declare @StatusViewColumn Table
	(
	StatusID int,
	Color nvarchar(max),
	Position int
	)

	insert into @StatusViewColumn
	select StatusID,StatusColor,Position from StatusViewColumn
	where UserID=@UserID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0) !=1
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,StatusColor,Position from StatusViewColumn
	where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0)!=1
	END

	Declare @TotalCountForStatus int=0
	select @TotalCountForStatus=COUNT(clm.DocID)
	from V_CLAIM_LIST clm
	where (@CreatedFromDate IS NULL OR CAST(clm.DateCreated as Date) >= CAST(@CreatedFromDate as Date))
	and (@CreatedToDate IS NULL OR cast(clm.DateCreated as date) <= CAST(@CreatedToDate as date))
	and (@ActualFromDate IS NULL OR CAST(clm.ActualClaimDate as date) >= CAST(@ActualFromDate as date))
	and (@ActualToDate IS NULL OR cast(clm.ActualClaimDate as date) <= CAST(@ActualToDate as date))
	and (@AuthFromDate IS NULL OR CAST(clm.DateCompleted as date) >= CAST(@AuthFromDate as date))
	and (@AuthToDate IS NULL OR cast(clm.DateCompleted as date) <= CAST(@AuthToDate as date))
	and (@ProjectID IS NULL OR clm.ProjectID = @ProjectID)
	and (@ClientID IS NULL OR clm.ClientID = @ClientID)
	and (@Workcode IS NULL OR clm.Workcode = @Workcode)
	and (@ProjectName IS NULL OR clm.ProjectName LIKE '%' + @ProjectName + '%')
	and (@WorkcodeName IS NULL OR clm.WorkcodeDetail LIKE '%' + @WorkcodeName + '%')
	and ((@CodeDesc IS NULL OR clm.StockDescription like '%'+ @CodeDesc + '%') or (@CodeDesc IS NULL OR clm.StockCode= @CodeDesc))
	and (@ClaimIDs is null or @ClaimIDs = '' OR CharIndex(',' + convert(varchar,clm.DocID ) +',' ,  ',' + @ClaimIDs + ',') > 0) 
	and (@Task is null or @Task = '' OR CharIndex(',' + convert(varchar,clm.TaskID ) +',' ,  ',' + @Task + ',') > 0) 
	and (@SubTask is null or @SubTask = '' OR CharIndex(',' + convert(varchar,clm.SubTaskID ) +',' ,  ',' + @SubTask + ',') > 0) 
	and (@CreatedByList is null or @CreatedByList = '' OR CharIndex(',' + convert(varchar,clm.CreatedBy ) +',' ,  ',' + @CreatedByList + ',') > 0) 
	and (@Division is null or @Division = '' OR CharIndex(',' + convert(varchar,clm.DivisionID ) +',' ,  ',' + @Division + ',') > 0) 
	and (@JobDepartment is null or @JobDepartment = '' OR CharIndex(',' + convert(varchar,clm.JobDepartmentID ) +',' ,  ',' + @JobDepartment + ',') > 0) 
	and (@BillingStatus is null or @BillingStatus = '' OR CharIndex(',' + convert(varchar,clm.BillingStatus ) +',' ,  ',' + @BillingStatus + ',') > 0)
	and ((@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr1 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or(@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr2 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or (@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr3 ) +',' ,  ',' + @ProcessedByList + ',') > 0))
	and (@Reference is null or @Reference = '' OR CharIndex(',' + convert(varchar,clm.ReferenceID ) +',' ,  ',' + @Reference + ',') > 0)
	and ((@IsRestrictClaim = 1 and ((clm.ProjectID in (select ProjectID from ProjectManagers where StaffID = @StaffID)) or clm.CreatedBy = @UserID)) OR
	(@IsRestrictClaim= 0 and (@IsAdmin =1 or (@IsAdmin= 0 and (clm.CreatedBy in 
	(select usr.UserID  from Users usr 
	where usr.UserID IN (select UserID from OnlineClaimApproval where ForUserID = @UserID)
	 or UserID = @UserID))))))
	 and (
		@Search is null
		OR ( 
			clm.Firstname+' '+clm.Surname LIKE '%' + @Search + '%' 
			OR clm.EmployeeNo LIKE '%' + @Search + '%' 
			OR clm.DocNo LIKE '%' + @Search + '%'
			OR clm.DivisionName LIKE '%' + @Search + '%'	
			OR clm.Appr1Name LIKE '%' + @Search + '%'
			OR clm.Appr2Name LIKE '%' + @Search + '%'
			OR clm.Appr3Name LIKE '%' + @Search + '%'
			OR clm.StockCode LIKE '%' + @Search + '%'
			OR clm.ApprComments LIKE '%' + @Search + '%'
		)
	 )

	select SL.StatusID,
	(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),@TotalCountForStatus) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,
	SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
	REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
	(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='ClaimStatus'
	union select 0 as StatusID,0 as Count, 'TOTAL CLAIMS' as Status,@TotalCountForStatus as Value) SL
	JOIN @StatusViewColumn SVC
	ON SL.StatusID = SVC.StatusID
	lEFT JOIN (
	Select Count(clm.DocID) as Count,
	Sum(Case when clm.CostPriceEx is null and clm.Qty is null
	then 0
	when clm.CostPriceEx is not null and clm.Qty is not null and ISNULL(clm.Tax,0) > 0
	then (clm.CostPriceEx * ((100 + clm.Tax) / 100)) * clm.Qty 
	when clm.CostPriceEx is not null and clm.Qty is not null and ISNULL(clm.Tax,0) <= 0
	then  clm.CostPriceEx * clm.Qty
	else 0 end) as Value
	,clm.DocStatus as Status 
	from V_CLAIM_LIST clm 
	where (@CreatedFromDate IS NULL OR CAST(clm.DateCreated as Date) >= CAST(@CreatedFromDate as Date))
	and (@CreatedToDate IS NULL OR cast(clm.DateCreated as date) <= CAST(@CreatedToDate as date))
	and (@ActualFromDate IS NULL OR CAST(clm.ActualClaimDate as date) >= CAST(@ActualFromDate as date))
	and (@ActualToDate IS NULL OR cast(clm.ActualClaimDate as date) <= CAST(@ActualToDate as date))
	and (@AuthFromDate IS NULL OR CAST(clm.DateCompleted as date) >= CAST(@AuthFromDate as date))
	and (@AuthToDate IS NULL OR cast(clm.DateCompleted as date) <= CAST(@AuthToDate as date))
	and (@ProjectID IS NULL OR clm.ProjectID = @ProjectID)
	and (@ClientID IS NULL OR clm.ClientID = @ClientID)
	and (@Workcode IS NULL OR clm.Workcode = @Workcode)
	and (@ProjectName IS NULL OR clm.ProjectName LIKE '%' + @ProjectName + '%')
	and (@WorkcodeName IS NULL OR clm.WorkcodeDetail LIKE '%' + @WorkcodeName + '%')
	and ((@CodeDesc IS NULL OR clm.StockDescription like '%'+ @CodeDesc + '%') or (@CodeDesc IS NULL OR clm.StockCode= @CodeDesc))
	and (@ClaimIDs is null or @ClaimIDs = '' OR CharIndex(',' + convert(varchar,clm.DocID ) +',' ,  ',' + @ClaimIDs + ',') > 0) 
	and (@Task is null or @Task = '' OR CharIndex(',' + convert(varchar,clm.TaskID ) +',' ,  ',' + @Task + ',') > 0) 
	and (@SubTask is null or @SubTask = '' OR CharIndex(',' + convert(varchar,clm.SubTaskID ) +',' ,  ',' + @SubTask + ',') > 0) 
	and (@CreatedByList is null or @CreatedByList = '' OR CharIndex(',' + convert(varchar,clm.CreatedBy ) +',' ,  ',' + @CreatedByList + ',') > 0) 
	and (@Division is null or @Division = '' OR CharIndex(',' + convert(varchar,clm.DivisionID ) +',' ,  ',' + @Division + ',') > 0) 
	and (@JobDepartment is null or @JobDepartment = '' OR CharIndex(',' + convert(varchar,clm.JobDepartmentID ) +',' ,  ',' + @JobDepartment + ',') > 0) 
	and (@BillingStatus is null or @BillingStatus = '' OR CharIndex(',' + convert(varchar,clm.BillingStatus ) +',' ,  ',' + @BillingStatus + ',') > 0)
	and ((@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr1 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or(@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr2 ) +',' ,  ',' + @ProcessedByList + ',') > 0)
	or (@ProcessedByList is null or @ProcessedByList = '' OR CharIndex(',' + convert(varchar,clm.Appr3 ) +',' ,  ',' + @ProcessedByList + ',') > 0))
	and (@Reference is null or @Reference = '' OR CharIndex(',' + convert(varchar,clm.ReferenceID ) +',' ,  ',' + @Reference + ',') > 0)
	and ((@IsRestrictClaim = 1 and ((clm.ProjectID in (select ProjectID from ProjectManagers where StaffID = @StaffID)) or clm.CreatedBy = @UserID)) OR
	(@IsRestrictClaim= 0 and (@IsAdmin =1 or (@IsAdmin= 0 and (clm.CreatedBy in 
	(select usr.UserID  from Users usr 
	where usr.UserID IN (select UserID from OnlineClaimApproval where ForUserID = @UserID)
	 or UserID = @UserID))))))
	 and (
		@Search is null 
		OR ( 
			clm.Firstname+' '+clm.Surname LIKE '%' + @Search + '%' 
			OR clm.EmployeeNo LIKE '%' + @Search + '%' 
			OR clm.DocNo LIKE '%' + @Search + '%'
			OR clm.DivisionName LIKE '%' + @Search + '%'	
			OR clm.Appr1Name LIKE '%' + @Search + '%'
			OR clm.Appr2Name LIKE '%' + @Search + '%'
			OR clm.Appr3Name LIKE '%' + @Search + '%'
			OR clm.StockCode LIKE '%' + @Search + '%'
			OR clm.ApprComments LIKE '%' + @Search + '%'
		)	
	 )
	Group by DocStatus
	) SLCOUNT
	ON SL.Status=SLCOUNT.Status
	order by SVC.Position
	END
GO