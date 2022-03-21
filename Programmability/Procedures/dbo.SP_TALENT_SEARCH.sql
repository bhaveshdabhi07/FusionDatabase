SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
Create Procedure [dbo].[SP_TALENT_SEARCH](
	@Start AS INT,
	@Length AS INT,
	@SortBy as int ,
	@SortOrder as Nvarchar(max),
	@StaffName as Nvarchar(max),
	@IDNumber as Nvarchar(max),
	@GenderList as Nvarchar(max),
	@ContactDetails as Nvarchar(max),
	@Suburb as Nvarchar(max),
	@City as Nvarchar(max),
	@Country as Nvarchar(max),
	@RoleID AS INT,
	@UserID AS INT,
	@Type AS Nvarchar(max)
 )
 AS
 BEGIN
--Created by : Mubin Saiyed
--Created date : 2022/03/21
--Modified by :
--Last modified : 
--Comments    : 
	Declare @StaffCount int
	Declare @OnboardCount int

	Declare @TalentSearch Table
	(
		StaffID int,
		StaffPicture nvarchar(max),
		StaffName nvarchar(max),
		Firstname nvarchar(max),
		Surname nvarchar(max),
		Email nvarchar(max),
		Cell nvarchar(max),
		Region nvarchar(max),
		City nvarchar(max),
		Country nvarchar(max),
		Type nvarchar(max)
	)

	Insert into @TalentSearch
	select sf.StaffID,sf.StaffPicture,ISNULL(sf.Firstname,'')+' '+ISNULL(sf.Surname,'') StaffName,sf.Firstname,sf.Surname,
	sf.Email,sf.Cell,sa.Region,sa.City,sa.Country,'Staff' from Staff sf
	left join StaffAddress sa on sf.StaffID= sa.StaffID
	where sf.isActive=1 and (sa.AddressType='Physical Address' or sa.StaffAddressID is null)
	and ((@StaffName is null or ISNULL(sf.Firstname,'') like '%'+ @StaffName + '%')
	or (@StaffName is null or ISNULL(sf.Surname,'') like '%'+ @StaffName + '%')
	or (@StaffName is null or ISNULL(sf.Maidenname,'') like '%'+ @StaffName + '%')
	or (@StaffName is null or ISNULL(sf.NickName,'') like '%'+ @StaffName + '%'))
	and (@IDNumber is null or ISNULL(sf.IDNum,'') like '%'+ @IDNumber + '%')
	and (@GenderList is null or CharIndex(',' + convert(varchar,sf.Gender) +',' ,  ',' + @GenderList + ',') > 0)
	and ((@ContactDetails is null or ISNULL(sf.Cell,'') like '%'+ @ContactDetails + '%')
	or (@ContactDetails is null or ISNULL(sf.Tel,'') like '%'+ @ContactDetails + '%')
	or (@ContactDetails is null or ISNULL(sf.Email,'') like '%'+ @ContactDetails + '%'))
	and (@City is null or ISNULL(sa.City,'') like '%'+ @City + '%')
	and (@Suburb is null or ISNULL(sa.Region,'') like '%'+ @Suburb + '%')
	and (@Country is null or ISNULL(sa.Country,'') like '%'+ @Country + '%')
	and (@Type is null or @Type='Staff')

	Insert into @TalentSearch
	select sf.StaffDetailsID,sf.StaffPicture,ISNULL(sf.Firstname,'')+' '+ISNULL(sf.Surname,'') StaffName,sf.Firstname,sf.Surname,sf.EmailAddress,
	sf.TelNumber1,sa.Region,sa.City,sa.Country,'Onboarding' from StaffDetails sf left join StaffOnboardAddress sa on sf.StaffDetailsID= sa.StaffDetailID
	where (sa.AddressType='Physical Address' or sa.StaffOnboardAddressID is null)
	and ((@StaffName is null or ISNULL(sf.Firstname,'') like '%'+ @StaffName + '%')
	or (@StaffName is null or ISNULL(sf.Surname,'') like '%'+ @StaffName + '%')
	or (@StaffName is null or ISNULL(sf.Maidenname,'') like '%'+ @StaffName + '%'))
	--or (@StaffName is null or ISNULL(sf.NickName,'') like '%'+ @StaffName + '%'))
	and (@IDNumber is null or ISNULL(sf.IDNumber,'') like '%'+ @IDNumber + '%')
	and (@GenderList is null or CharIndex(',' + convert(varchar,sf.GenderID) +',' ,  ',' + @GenderList + ',') > 0)
	and ((@ContactDetails is null or ISNULL(sf.TelNumber1,'') like '%'+ @ContactDetails + '%')
	or (@ContactDetails is null or ISNULL(sf.EmailAddress,'') like '%'+ @ContactDetails + '%'))
	and (@City is null or ISNULL(sa.City,'') like '%'+ @City + '%')
	and (@Suburb is null or ISNULL(sa.Region,'') like '%'+ @Suburb + '%')
	and (@Country is null or ISNULL(sa.Country,'') like '%'+ @Country + '%')
	and (@Type is null or @Type='Onboarding')

	Declare @TALENTCOUNT INT
	--Count Query
	select @TALENTCOUNT=COUNT(ts.StaffID) from @TalentSearch ts

	--SP
	select @TALENTCOUNT [RowCount],ts.StaffID,ts.StaffPicture,ts.StaffName,ts.Firstname,ts.Surname,
	ts.Email,ts.Cell,ts.Region,ts.City,ts.Country,ts.Type
	from @TalentSearch ts
	order by
	CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
				THEN ts.Firstname END ASC,
		  CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
				THEN ts.Firstname END DESC,
	CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
				THEN ts.Surname END ASC,
		  CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
				THEN ts.Surname END DESC,
	CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
				THEN ts.Email END ASC,
		  CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
				THEN ts.Email END DESC,
	CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
				THEN ts.Cell END ASC,
		  CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
				THEN ts.Cell END DESC,
	CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
				THEN ts.Region END ASC,
		  CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
				THEN ts.Region END DESC,
	CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
				THEN ts.City END ASC,
		  CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
				THEN ts.City END DESC,
	CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
				THEN ts.Country END ASC,
		  CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
				THEN ts.Country END DESC,
	CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
				THEN ts.Type END ASC,
		  CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
				THEN ts.Type END DESC,
	CASE WHEN @SortBy = 0
				THEN ts.Firstname END ASC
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
where UserID=@UserID and ClassType='TalentSearchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='TalentSearchStatus' and isListStatus=1 AND ISNULL(isHidden,0) = 0
END

select SL.StatusID,
(Case WHEN SL.StatusID=0 THEN CONVERT(decimal(18,2),SL.Value) ELSE CONVERT(decimal(18,2),ISNULL(SLCOUNT.Value,0)) END) as Value,
SL.Status as Status,ISNULL(SLCOUNT.Count, 0) as Count,
REPLACE(ISNULL(SVC.Color,''),'','#333') AS Color,ISNULL(SVC.Position, 0) as Position from
(select 0 as StatusID,0 as Count, 'Staff' as Status,0 as Value
union select -1 as StatusID,0 as Count, 'Onboarding' as Status,0 as Value) SL
JOIN @StatusViewColumn SVC
ON SL.StatusID = SVC.StatusID
lEFT JOIN (
Select Count(ts.StaffID) as Count,
0 as Value
,ts.Type as Status 
from @TalentSearch ts
Group by Type
) SLCOUNT
ON SL.Status=SLCOUNT.Status
order by SVC.Position
END
GO