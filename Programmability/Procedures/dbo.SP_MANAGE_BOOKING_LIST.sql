SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_MANAGE_BOOKING_LIST](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@UserID as int,
	@RoleID as int,
	@Company as Nvarchar(max),
	@ContactDetails as Nvarchar(max),
	@Status as Nvarchar(max),
	@Assignee as Nvarchar(max),
	@FromDate as datetime,
	@ToDate as datetime,
	@StaffCalendarIDs as Nvarchar(max)
 )
 AS
 BEGIN
--Created by : Bhavesh Dabhi
--Created date : 2023/09/20
--Modified by :
--Last modified : 
--Comments    : 

if @Length = -1 Set @Length = 2147483647  

	 IF OBJECT_ID(N'tempdb..#StaffCalIDs', 'U') IS NOT NULL BEGIN DROP TABLE #StaffCalIDs END
	CREATE TABLE #StaffCalIDs
	(
		ID int Identity(1,1),
		StaffCalendarID int
	)

	IF (@Assignee IS NOT NULL)
	Begin
		insert into #StaffCalIDs(StaffCalendarID)
		select StaffCalendarID from StaffCalendarAssignee 
		where CharIndex(',' + convert(varchar,StaffID) +',' ,  ',' + @Assignee + ',') > 0
	End

	Declare @Count int
	 IF OBJECT_ID(N'tempdb..#BookingList', 'U') IS NOT NULL BEGIN DROP TABLE #BookingList END
	CREATE TABLE #BookingList
	(
		ID int Identity(1,1),
		StaffCalendarID int,
		Company nvarchar(max),
		ContactName nvarchar(max),
		AssigneeWithImage nvarchar(max),
		StaffCalendarStatusID int,
		StatusName nvarchar(max),
		StatusColor nvarchar(max),
		StaffCalendarType nvarchar(max),
		StaffCalendarTypeColor nvarchar(max),
		FromDate datetime,
		ToDate datetime
	)

	Insert into #BookingList(StaffCalendarID,Company,ContactName,AssigneeWithImage,StaffCalendarStatusID,StatusName,StatusColor,StaffCalendarType,StaffCalendarTypeColor,
	FromDate,ToDate)
	select 
	sc.StaffCalendarID,
	e.Company,
	ec.FirstName + ' ' + ec.Surname as ContactName,
	AssigneeWithImage = JSON_VALUE(  
        REPLACE(  
         (Select _ = CAST(U.FirstName +' '+ U.Surname +'~'+ ISNULL(s.StaffPicture,'') AS VARCHAR(max)) From StaffCalendarAssignee SCA Left Join Users U ON SCA.StaffID = U.UserID Left Join Staff S ON U.StaffID = S.StaffID Where SCA.StaffCalendarID = sc.StaffCalendarID FOR JSON PATH)  
         ,'"},{"_":"',', '),'$[0]._'),  
	sc.StaffCalendarStatusID,
	l.Value as StatusName,
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where UserID = @UserID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1 and ClassType = 'StaffCalendarStatus'),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where RoleID = @RoleID AND StatusID = sc.StaffCalendarStatusID AND isListStatus = 1and ClassType = 'StaffCalendarStatus'),'#000000')) as StatusColor,
	t.Value as StaffCalendarType,
	t.Colour as StaffCalendarTypeColor,
	sc.StartDate,
	sc.EndDate
	from StaffCalendar sc
	left join Entity e on sc.EntityID= e.EntityID
	left join EntityContact ec on sc.EntityContactID = ec.EntityContactID
	left join Lookup l on sc.StaffCalendarStatusID = l.LookupID
	left join Lookup t on sc.StaffCalendarTypeID = t.LookupID
	where (@Company is null or ISNULL(e.Company,'') like '%'+ @Company + '%')
	and (@ContactDetails is null or ISNULL(ec.FirstName + ' ' + ec.Surname,'') like '%'+ @ContactDetails + '%')
	and (@Status is null or CharIndex(',' + convert(varchar,sc.StaffCalendarStatusID) +',' ,  ',' + @Status + ',') > 0)
	and (@Assignee is null or sc.StaffCalendarID IN (select StaffCalendarID from #StaffCalIDs))
	and (@FromDate is null or CAST(sc.StartDate as date) >= CAST(@FromDate as date))
	and (@ToDate is null or CAST(sc.EndDate as date) <= CAST(@ToDate as date))
	and (@StaffCalendarIDs is null or CharIndex(',' + convert(varchar,sc.StaffCalendarID) +',' ,  ',' + @StaffCalendarIDs + ',') > 0)

	select @Count=COUNT(ts.StaffCalendarID) from #BookingList ts

	--SP
	select @Count [RowCount],ts.StaffCalendarID,ts.Company,ts.ContactName,ts.AssigneeWithImage,ts.StatusName,
	ts.StatusColor,ts.StaffCalendarType,ts.StaffCalendarTypeColor,ts.FromDate,ts.ToDate
	from #BookingList ts
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN ts.StaffCalendarID END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN ts.StaffCalendarID END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN ts.Company END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN ts.Company END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN ts.ContactName END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN ts.ContactName END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN ts.AssigneeWithImage END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN ts.AssigneeWithImage END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN ts.StatusName END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN ts.StatusName END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN ts.FromDate END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN ts.FromDate END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN ts.ToDate END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN ts.ToDate END DESC,
	CASE WHEN @SortBy = 0
				THEN ts.StaffCalendarID END DESC
	OFFSET     @Start ROWS       -- skip 10 rows
	FETCH NEXT @Length ROWS ONLY


	--STATUS LIST
	Declare @StatusViewColumn Table
	(
	StatusID int,
	Color nvarchar(max),
	Position int
	)

	insert into @StatusViewColumn
	select StatusID,StatusColor,Position from StatusViewColumn
	where UserID=@UserID and ClassType='StaffCalendarStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,StatusColor,Position from StatusViewColumn
	where RoleID=@RoleID and ClassType='StaffCalendarStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
	END

	select SL.StatusID,
	CONVERT(decimal(18,2),0) as Value,
	SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
	REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from 
	(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class='StaffCalendarStatus'
	) SL
	JOIN @StatusViewColumn SVC
	ON SL.StatusID = SVC.StatusID
	lEFT JOIN 
	(Select Count(bl.StaffCalendarStatusID) as Count
	,bl.StatusName as Status 
	from #BookingList bl
	Group by StatusName)
	 SLCOUNT
	ON SL.Status=SLCOUNT.Status
	order by SVC.Position
END
GO