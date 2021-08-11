SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_NON_EXISTING_COMPANY_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@IsAdmin as bit,
@ShowInActive as bit,
@DefaultDivisions as Nvarchar(max),
@DivisionAlwayOn as bit,
@CompanySearch as Nvarchar(max)
)
AS
Declare @RowCount int
Declare @ResultEntityIDs Table
(
  EntityID int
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


		Insert into @ResultEntityIDs
		select EntityID from EntityDivision ed
		join @UserDivisionIDs ud on ed.DivisionID = ud.DivisionID 
	End
	else
	begin
		Insert into @ResultEntityIDs
		select EntityID from EntityDivision where (@DefaultDivisions is null or @DefaultDivisions = '' 
		OR CharIndex(',' + convert(varchar,DivisionID ) +',' ,  ',' + @DefaultDivisions + ',') > 0) 
	end
End
else
Begin
	if(@IsAdmin != 1)
	Begin
		Insert into @UserDivisionIDs
		select DivisionID from UserDivisions where UserID=@UserID


		Insert into @ResultEntityIDs
		select EntityID from EntityDivision ed
		join @UserDivisionIDs ud on ed.DivisionID = ud.DivisionID 
	End
End

select @RowCount=count(*) 
from V_OnlineCompaniesListView
where Active=@ShowInActive
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityID in (select EntityID from @ResultEntityIDs))) 

;WITH PetaQuery AS
(select @RowCount as 'RowCount',ROW_NUMBER() OVER (ORDER BY EntityID DESC) as 'RowNumber',EntityID,Company as CompanyName,Email,Switchboard as SwitchBoard,website as Website, Type,Buscat as BusCat,AccountNo,SubType,ABC as ABCField,SalesCons,
AccountStatus,AlternateCompany,Industry,SolutionRep,TeleSalesRep,ValueAddRep,Divisions,Fax,DateAdded,DateModified,Comments
from V_OnlineCompaniesListView 
where Active=@ShowInActive
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityID in (select EntityID from @ResultEntityIDs)))
and (@CompanySearch is null or ((@DivisionAlwayOn = 1 and  Company like '%'+ @CompanySearch + '%') or
(@DivisionAlwayOn = 0 and Company=@CompanySearch))))
SELECT * FROM PetaQuery
WHERE RowNumber > @Start AND (RowNumber <= (@length + @Start))
order by CompanyName asc
GO