SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_CONTACT_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@ShowInActive as bit,
@IsSupplier as bit,
@DefaultDivisions as Nvarchar(max),
@DetailSearch as Nvarchar(max),
@ABCs as Nvarchar(max),
@SalesCons as Nvarchar(max),
@jobTitle as Nvarchar(max),
@BusCats as Nvarchar(max),
@AvailabilityDays as Nvarchar(max),
@Types as Nvarchar(max),
@SubTypes as Nvarchar(max),
@Region as Nvarchar(max),
@Country as Nvarchar(max),
@isSingle as bit,
@ContactName as Nvarchar(max),
@CompanySearch as Nvarchar(max),
@EntityContIDs as Nvarchar(max)
)
AS

/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2019-05-21
Last modified by  :     Bhavesh Dabhi
Last modified     :     2019-05-24
Comments          :     Resolved the issue of sorting the list

***************************************************************************/


Declare @RowCount int
Declare @EntityContactIDs Table
(
  EntityID int,
  EntityContactID int
)
Declare @ResultEntityContactIDs Table
(
  EntityContactID int
)

Declare @AvailableDaysContactIDs Table
(
  EntityContactID int
)

Declare @UserDivisionIDs Table
(
  DivisionID int
)

if(@DefaultDivisions is not null and @DefaultDivisions != '')
Begin
	if(CharIndex(',' + convert(varchar,-1 ) +',' ,  ',' + @DefaultDivisions + ',') > 0)
	Begin
		Insert into @UserDivisionIDs
		select DivisionID from UserDivisions where UserID=@UserID


		Insert into @ResultEntityContactIDs
		select ec.EntitycontactID from EntityDivision ed
		join EntityContact ec on ed.EntityID = ec.EntityID
		join @UserDivisionIDs ud on ed.DivisionID = ud.DivisionID 
	End
	else
	begin
		Insert into @ResultEntityContactIDs
		select ec.EntitycontactID from EntityDivision ed
		join EntityContact ec on ed.EntityID = ec.EntityID
		where (@DefaultDivisions is null or @DefaultDivisions = '' 
		OR CharIndex(',' + convert(varchar,DivisionID ) +',' ,  ',' + @DefaultDivisions + ',') > 0) 
	end
End
else
Begin
	if(@IsAdmin != 1)
	Begin
		Insert into @UserDivisionIDs
		select DivisionID from UserDivisions where UserID=@UserID


		Insert into @ResultEntityContactIDs
		select ec.EntitycontactID from EntityDivision ed
		join EntityContact ec on ed.EntityID = ec.EntityID
		join @UserDivisionIDs ud on ed.DivisionID = ud.DivisionID 
	End
End

print @AvailabilityDays

if(@AvailabilityDays is not null and @AvailabilityDays != '')
BEGIN
	Insert into @AvailableDaysContactIDs
    select EntitycontactID from EntityContactDays eed where (@AvailabilityDays is null or @AvailabilityDays = '' 
	OR eed.Sunday = (CASE WHEN CharIndex(',' + 'Sunday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Monday = (CASE WHEN CharIndex(',' + 'Monday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Tuesday = (CASE WHEN CharIndex(',' + 'Tuesday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Wednesday = (CASE WHEN CharIndex(',' + 'Wednesday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Thursday = (CASE WHEN CharIndex(',' + 'Thursday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Friday = (CASE WHEN CharIndex(',' + 'Friday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	OR eed.Saturday = (CASE WHEN CharIndex(',' + 'Saturday' +',' ,  ',' + @AvailabilityDays + ',') > 0 THEN 1 ELSE 0 END)
	) 
END


select @RowCount=count(*) 
from V_OnlineContactListView
where Active=@ShowInActive
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityContactID in (select EntityContactID from @ResultEntityContactIDs))) 
and (@EntityContIDs is null OR CharIndex(',' + convert(varchar,EntityContactID ) +',' ,  ',' + @EntityContIDs + ',') > 0)
and (@jobTitle is null or @jobTitle = '' OR CharIndex(',' + convert(varchar,JobTitleID ) +',' ,  ',' + @jobTitle + ',') > 0)
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and (@DetailSearch IS NULL OR Email like '%'+ @DetailSearch + '%' OR Phone1 like '%'+ @DetailSearch + '%' OR Cell like '%'+ @DetailSearch + '%' OR Company like '%'+ @DetailSearch + '%')
and (@CompanySearch IS NULL OR ContactName like '%'+ @CompanySearch + '%' OR Email like '%'+ @CompanySearch + '%' OR Phone1 like '%'+ @CompanySearch + '%' OR Cell like '%'+ @CompanySearch + '%'  OR SalesCons like '%'+ @CompanySearch + '%'  OR Company like '%'+ @CompanySearch + '%')
and (@AvailabilityDays is null or @AvailabilityDays = '' OR EntityContactID IN (select EntityContactID from @AvailableDaysContactIDs))
and ((@isSingle=1 and
((@ContactName != 'all'
and((@ContactName='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Firstname,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@ContactName!='_' and Firstname like @ContactName + '%'))) 
or (@ContactName = 'all')))or
(@isSingle=0 and (@ContactName IS NULL OR Firstname like '%'+ @ContactName + '%' OR Surname like '%'+ @ContactName + '%')))

Insert into @EntityContactIDs 
select EntityID, EntityContactID
from V_OnlineContactListView
where Active=@ShowInActive
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityContactID in (select EntityContactID from @ResultEntityContactIDs))) 
and (@EntityContIDs is null OR CharIndex(',' + convert(varchar,EntityContactID ) +',' ,  ',' + @EntityContIDs + ',') > 0)
and (@jobTitle is null or @jobTitle = '' OR CharIndex(',' + convert(varchar,JobTitleID ) +',' ,  ',' + @jobTitle + ',') > 0)
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and (@DetailSearch IS NULL OR Email like '%'+ @DetailSearch + '%' OR Phone1 like '%'+ @DetailSearch + '%' OR Cell like '%'+ @DetailSearch + '%' OR Company like '%'+ @DetailSearch + '%')
and (@CompanySearch IS NULL OR ContactName like '%'+ @CompanySearch + '%' OR Email like '%'+ @CompanySearch + '%' OR Phone1 like '%'+ @CompanySearch + '%' OR Cell like '%'+ @CompanySearch + '%'  OR SalesCons like '%'+ @CompanySearch + '%'  OR Company like '%'+ @CompanySearch + '%')
and (@AvailabilityDays is null or @AvailabilityDays = '' OR EntityContactID IN (select EntityContactID from @AvailableDaysContactIDs))
and ((@isSingle=1 and
((@ContactName != 'all'
and((@ContactName='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Firstname,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@ContactName!='_' and Firstname like @ContactName + '%'))) 
or (@ContactName = 'all')))or
(@isSingle=0 and (@ContactName IS NULL OR Firstname like '%'+ @ContactName + '%' OR Surname like '%'+ @ContactName + '%')))

;WITH PetaQuery AS
(select  @RowCount as 'RowCount',ROW_NUMBER() OVER (
order by
CASE WHEN @SortBy = 0 AND @SortOrder = ''
            THEN Firstname END ASC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN Firstname END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN Firstname END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN Company END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN Company END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN Phone1 END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN Phone1 END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN Cell END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN Cell END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN Email END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN Email END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN Jobtitle END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN Jobtitle END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN SalesCons END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN SalesCons END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN Buscat END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN Buscat END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN Type END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN Type END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN SubType END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN SubType END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN ABC END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN ABC END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN Surname END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN Surname END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN Title END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN Title END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
            THEN Gender END ASC,
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
            THEN Gender END DESC
) as 'RowNumber', ContactName,Firstname as FirstName,Surname as surname,EntityContactID,EntityID,Company,Phone1 as Switchboard,Email,Cell,JobTitle as Jobtitle,SalesCons,ABC as ABCField,
	   Type,SubType as Subtype,Buscat as BusCat,Address1,Address2,Address3,City,Region,Country,Code,Title,ContactPicture as ContactImage,Gender
from V_OnlineContactListView
where Active=@ShowInActive
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityContactID in (select EntityContactID from @ResultEntityContactIDs))) 
and (@EntityContIDs is null OR CharIndex(',' + convert(varchar,EntityContactID ) +',' ,  ',' + @EntityContIDs + ',') > 0)
and (@jobTitle is null or @jobTitle = '' OR CharIndex(',' + convert(varchar,JobTitleID ) +',' ,  ',' + @jobTitle + ',') > 0)
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and (@DetailSearch IS NULL OR Email like '%'+ @DetailSearch + '%' OR Phone1 like '%'+ @DetailSearch + '%' OR Cell like '%'+ @DetailSearch + '%' OR Company like '%'+ @DetailSearch + '%')
and (@CompanySearch IS NULL OR ContactName like '%'+ @CompanySearch + '%' OR Email like '%'+ @CompanySearch + '%' OR Phone1 like '%'+ @CompanySearch + '%' OR Cell like '%'+ @CompanySearch + '%'  OR SalesCons like '%'+ @CompanySearch + '%'  OR Company like '%'+ @CompanySearch + '%')
and (@AvailabilityDays is null or @AvailabilityDays = '' OR EntityContactID IN (select EntityContactID from @AvailableDaysContactIDs))
and ((@isSingle=1 and
((@ContactName != 'all'
and((@ContactName='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Firstname,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@ContactName!='_' and Firstname like @ContactName + '%'))) 
or (@ContactName = 'all')))or
(@isSingle=0 and (@ContactName IS NULL OR Firstname like '%'+ @ContactName + '%' OR Surname like '%'+ @ContactName + '%')))

)
SELECT * FROM PetaQuery
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))

Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='CrmContactStats' and isListStatus=1 and isHidden != 1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='CrmContactStats' and isListStatus=1 and isHidden != 1
END

Declare @ProspectCount int
select @ProspectCount=count(LeadID) from LeadDetails where EntityContactID in (select EntityContactID from @EntityContactIDs)

Declare @QuoteCount int
select @QuoteCount=count(DocID) from COST_ESTIMATE_MASTER where DocStatus='Completed' and AttentionOf in (select EntityContactID from @EntityContactIDs) 

Declare @StatusViewColumn1 Table
(
StatusID int,
Status nvarchar(max),
Count int
)
Insert into @StatusViewColumn1 values(1,'TOTAL CONTACTS',@RowCount)
Insert into @StatusViewColumn1 values(3,'TOTAL PROSPECTS',@ProspectCount)
Insert into @StatusViewColumn1 values(4,'TOTAL QUOTES',@QuoteCount)

select sc1.StatusID,sc.Color,sc1.Status,sc1.Count,CAST(0 as decimal(18,2)) as Value,sc.Position from @StatusViewColumn sc
join @StatusViewColumn1 sc1 on sc.StatusID=sc1.StatusID
order by sc.Position
GO