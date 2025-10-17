SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_STAFF_DISCIPLINARY_LIST]
(
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@RoleID AS INT,
	@UserID AS INT,
	@PageType as Nvarchar(max),
	@StaffNameNo as Nvarchar(max),
	@RequesterName as Nvarchar(max),
	@CaseName as Nvarchar(max),
	@DisciplinaryBoards as Nvarchar(max),
	@DisciplinaryTypes as Nvarchar(max),
	@Statuses as Nvarchar(max),
	@CreatedByList as Nvarchar(max),
	@CreatedFromDate as Nvarchar(max),
	@CreatedToDate as Nvarchar(max),
	@DisciplinaryIDs as Nvarchar(max),
	@OffenceFromDate as Nvarchar(max),
	@OffenceToDate as Nvarchar(max)
)
AS
Begin


if @Start IS NULL Set @Start = 0

if @Length = -1 Set @Length = 2147483647

if @SortOrder IS NULL Set @SortOrder = 'desc'

if @SortBy IS NULL Set @SortBy = 0

	Declare @Count int=0

	select @Count=COUNT(sd.StaffDisciplinaryID) from StaffDisciplinary sd
	left join Staff st on sd.StaffID=st.StaffID
	WHERE ((@StaffNameNo IS NULL OR (isnull(st.Firstname,'')+' '+isnull(st.Surname,'')) LIKE '%'+ @StaffNameNo +'%')
	or(@StaffNameNo IS NULL OR st.StaffNum LIKE '%'+ @StaffNameNo +'%')) AND
	(@CaseName IS NULL OR sd.CaseName LIKE '%'+ @CaseName +'%') AND
	(@RequesterName IS NULL OR sd.CompanyName LIKE '%'+ @RequesterName +'%' OR sd.RequesterName LIKE '%'+ @RequesterName +'%' OR sd.ContactNumber LIKE '%'+ @RequesterName +'%') AND
	(@DisciplinaryBoards = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryBoardID) +',' ,  ',' + @DisciplinaryBoards + ',') > 0) AND
(@DisciplinaryTypes = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryTypeID) +',' ,  ',' + @DisciplinaryTypes + ',') > 0) AND
(@Statuses = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryStatusID) +',' ,  ',' + @Statuses + ',') > 0) AND
(@CreatedByList = '' OR  CharIndex( ',' + convert(varchar,sd.CreatedBy) +',' ,  ',' + @CreatedByList + ',') > 0) AND
(@DisciplinaryIDs = '' OR  CharIndex( ',' + convert(varchar,sd.StaffDisciplinaryID) +',' ,  ',' + @DisciplinaryIDs + ',') > 0) AND
(@CreatedFromDate IS NULL OR SD.CreatedDate >= @CreatedFromDate) AND
(@CreatedToDate IS NULL OR SD.CreatedDate < @CreatedToDate)

	select @Count [RowCount],sd.*,isnull(st.Firstname,'')+' '+isnull(st.Surname,'') StaffName,
	st.StaffPicture,st.StaffNum EmployeeNo,dv.Value Division,bu.Value BusinessUnit,
	isnull(cb.Firstname,'')+' '+isnull(cb.Surname,'') CreatedByName,cb.StaffPicture CreatedByPic,
	isnull(mb.Firstname,'')+' '+isnull(mb.Surname,'') ModifiedByName,mb.StaffPicture ModifiedByPic,
	dt.Value DisciplinaryType,
	ds.Value DisciplinaryStatus,
	ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 0 AND UserID = @UserID AND ClassType = 'DisciplinaryStatus' AND StatusID = sd.DisciplinaryStatusID),
			ISNULL((select TOP 1 StatusColor from StatusViewColumn where ISNULL(isListStatus,0) = 0 AND RoleID = @RoleID AND ClassType = 'DisciplinaryStatus' AND StatusID = sd.DisciplinaryStatusID),'#000000')) as DisciplinaryStatusColor,
	sb.Value as DisciplinaryBoard,
	r.Value as DisciplinaryRisk,
	ISNULL(r.Colour,'#000000') as DisciplinaryRiskColor,
	isnull(inv.Firstname,'')+' '+isnull(inv.Surname,'') InvestigatedByName,
	inv.StaffPicture InvestigatedByPicture,
	(select TOP 1 Date from StaffDisciplinaryStatus_Log where StaffDisciplinaryID = sd.StaffDisciplinaryID order by Date desc) as DateChange
	from StaffDisciplinary sd
	left join Staff st on sd.StaffID=st.StaffID
	left join lookup dv on sd.DivID= dv.LookupID
	left join lookup bu on st.JobDepartment= bu.LookupID
	left join Staff cb on  sd.CreatedBy=cb.StaffID
	left join Staff mb on  sd.ModifiedBy=mb.StaffID
	left join lookup dt on sd.DisciplinaryTypeID=dt.LookupID
	left join lookup ds on sd.DisciplinaryStatusID=ds.LookupID
	left join lookup sb on sd.DisciplinaryBoardID=sb.LookupID
	left join lookup r on sd.DisciplinaryRiskID=r.LookupID
	left join Staff inv on  sd.InvestigatedBy=inv.StaffID
	WHERE ((@StaffNameNo IS NULL OR (isnull(st.Firstname,'')+' '+isnull(st.Surname,'')) LIKE '%'+ @StaffNameNo +'%')
	or(@StaffNameNo IS NULL OR st.StaffNum LIKE '%'+ @StaffNameNo +'%')) AND
	(@CaseName IS NULL OR sd.CaseName LIKE '%'+ @CaseName +'%') AND
	(@RequesterName IS NULL OR sd.CompanyName LIKE '%'+ @RequesterName +'%' OR sd.RequesterName LIKE '%'+ @RequesterName +'%' OR sd.ContactNumber LIKE '%'+ @RequesterName +'%') AND
	(@DisciplinaryBoards = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryBoardID) +',' ,  ',' + @DisciplinaryBoards + ',') > 0) AND
(@DisciplinaryTypes = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryTypeID) +',' ,  ',' + @DisciplinaryTypes + ',') > 0) AND
(@DisciplinaryIDs = '' OR  CharIndex( ',' + convert(varchar,sd.StaffDisciplinaryID) +',' ,  ',' + @DisciplinaryIDs + ',') > 0) AND
(@Statuses = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryStatusID) +',' ,  ',' + @Statuses + ',') > 0) AND
(@CreatedByList = '' OR  CharIndex( ',' + convert(varchar,sd.CreatedBy) +',' ,  ',' + @CreatedByList + ',') > 0) AND
(@CreatedFromDate IS NULL OR SD.CreatedDate >= @CreatedFromDate) AND
(@CreatedToDate IS NULL OR SD.CreatedDate < @CreatedToDate) AND
(@OffenceFromDate IS NULL OR SD.OffenceDate >= @OffenceFromDate) AND
(@OffenceToDate IS NULL OR SD.OffenceDate < @OffenceToDate)
And not exists (select 1 from StatusViewColumn where StatusID = sd.DisciplinaryStatusID and ClassType='DisciplinaryStatus' and IsHiddenInList= 1 and roleid=@RoleID)
	order by
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN isnull(st.Firstname,'')+' '+isnull(st.Surname,'') END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN isnull(st.Firstname,'')+' '+isnull(st.Surname,'') END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN st.StaffNum END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN st.StaffNum END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN dv.Value END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN dv.Value END DESC,
		   CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
				THEN bu.Value END ASC,
		  CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
				THEN bu.Value END DESC,
		CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
				THEN sd.CaseName END ASC,
		  CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
				THEN sd.CaseName END DESC,
				CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
				THEN sd.CaseDescription END ASC,
		  CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
				THEN sd.CaseDescription END DESC,
				CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
				THEN sd.RequesterName END ASC,
		  CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
				THEN sd.RequesterName END DESC,
				CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
				THEN dt.Value END ASC,
		  CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
				THEN dt.Value END DESC,
				CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
				THEN sd.DisciplinaryResult END ASC,
		  CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
				THEN sd.DisciplinaryResult END DESC,
				CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
				THEN ds.Value END ASC,
		  CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
				THEN ds.Value END DESC,
		  CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'
				THEN isnull(cb.Firstname,'')+' '+isnull(cb.Surname,'') END ASC,
		  CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'
				THEN isnull(cb.Firstname,'')+' '+isnull(cb.Surname,'') END DESC,
		  CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'
				THEN isnull(mb.Firstname,'')+' '+isnull(mb.Surname,'') END ASC,
		  CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'
				THEN isnull(mb.Firstname,'')+' '+isnull(mb.Surname,'') END DESC,
				 CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'
				THEN sb.Value END ASC,
		  CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'
				THEN sb.Value END DESC,
				 CASE WHEN @SortBy = 19 AND @SortOrder = 'ASC'
				THEN sd.CompanyName END ASC,
		  CASE WHEN @SortBy = 19 AND @SortOrder = 'DESC'
				THEN sd.CompanyName END DESC,
				 CASE WHEN @SortBy = 20 AND @SortOrder = 'ASC'
				THEN sd.ContactNumber END ASC,
		  CASE WHEN @SortBy = 20 AND @SortOrder = 'DESC'
				THEN sd.ContactNumber END DESC,
				 CASE WHEN @SortBy = 21 AND @SortOrder = 'ASC'
				THEN r.Value END ASC,
		  CASE WHEN @SortBy = 21 AND @SortOrder = 'DESC'
				THEN r.Value END DESC,
		 CASE WHEN @SortBy = 22 AND @SortOrder = 'ASC'
				THEN isnull(inv.Firstname,'')+' '+isnull(inv.Surname,'') END ASC,
		  CASE WHEN @SortBy = 22 AND @SortOrder = 'DESC'
				THEN isnull(inv.Firstname,'')+' '+isnull(inv.Surname,'') END DESC,
		CASE WHEN @SortBy = 23 AND @SortOrder = 'ASC'
				THEN sd.OffenceDate END ASC,
		  CASE WHEN @SortBy = 23 AND @SortOrder = 'DESC'
				THEN sd.OffenceDate END DESC,
			CASE WHEN @SortBy = 0 
				THEN sd.StaffDisciplinaryID END DESC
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
where UserID=@UserID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType=@PageType and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select LookupID as  StatusID,0 as Count, Value as Status,0 as Value from lookup where Class=@PageType
--union select 0 as StatusID,0 as Count, 'TOTAL LEAVE DAYS' as Status,@TotalLeaveDays as Value
) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (
Select Count(sd.StaffDisciplinaryID) as Count,
0 as Value
,ds.Value as Status 
from StaffDisciplinary sd
	left join Staff st on sd.StaffID=st.StaffID
	left join lookup ds on sd.DisciplinaryBoardID=ds.LookupID
WHERE ((@StaffNameNo IS NULL OR (isnull(st.Firstname,'')+' '+isnull(st.Surname,'')) LIKE '%'+ @StaffNameNo +'%')
	or(@StaffNameNo IS NULL OR st.StaffNum LIKE '%'+ @StaffNameNo +'%')) AND
	(@CaseName IS NULL OR sd.CaseName LIKE '%'+ @CaseName +'%') AND
	(@RequesterName IS NULL OR sd.CompanyName LIKE '%'+ @RequesterName +'%' OR sd.RequesterName LIKE '%'+ @RequesterName +'%' OR sd.ContactNumber LIKE '%'+ @RequesterName +'%') AND
	(@DisciplinaryBoards = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryBoardID) +',' ,  ',' + @DisciplinaryBoards + ',') > 0) AND
(@DisciplinaryTypes = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryTypeID) +',' ,  ',' + @DisciplinaryTypes + ',') > 0) AND
(@DisciplinaryIDs = '' OR  CharIndex( ',' + convert(varchar,sd.StaffDisciplinaryID) +',' ,  ',' + @DisciplinaryIDs + ',') > 0) AND
(@Statuses = '' OR  CharIndex( ',' + convert(varchar,sd.DisciplinaryStatusID) +',' ,  ',' + @Statuses + ',') > 0) AND
(@CreatedByList = '' OR  CharIndex( ',' + convert(varchar,sd.CreatedBy) +',' ,  ',' + @CreatedByList + ',') > 0) AND
(@CreatedFromDate IS NULL OR SD.CreatedDate >= @CreatedFromDate) AND
(@CreatedToDate IS NULL OR SD.CreatedDate < @CreatedToDate)
Group by ds.Value
) SLCOUNT
ON SL.Status=SLCOUNT.Status
order by SVC.Position

End
GO