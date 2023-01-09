SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

Create Procedure [dbo].[SP_NonExistingCompany](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@RoleID AS INT,
@UserID AS INT,
@IsAdmin AS bit,
@ShowInActive as bit,
@CompanySearch as Nvarchar(max),
@SalesRegionIDs as Nvarchar(max),
@DefaultDivisions as Nvarchar(max))
as
Begin
Declare @EntityIDs nvarchar(max)=''
Declare @ReportCategorieIDs nvarchar(max)=''
IF  isnull(@DefaultDivisions,'') != ''
	Begin
		IF  CharIndex(',-1,' ,  ',' + @DefaultDivisions + ',') > 0
			Begin
				SELECT @EntityIDs=STUFF((select distinct ',' +cast(EntityID as nvarchar(max)) from EntityDivision 
				where DivisionID not in (select DivisionID from UserDivisions where UserID=@UserID)
				FOR XML PATH('')),1,1,'')
			End
		Else
			Begin
				SELECT @EntityIDs=STUFF((select distinct ',' +cast(EntityID as nvarchar(max)) from EntityDivision 
				where CharIndex(',' + convert(varchar,DivisionID ) +',' ,  ',' + @DefaultDivisions + ',') = 0
				FOR XML PATH('')),1,1,'')
			End
	End
Else
	Begin
		IF  CharIndex(',-1,' ,  ',' + @DefaultDivisions + ',') > 0
			Begin
				SELECT @EntityIDs=STUFF((select distinct ',' +cast(EntityID as nvarchar(max)) from EntityDivision 
				where DivisionID not in (select DivisionID from UserDivisions where UserID=@UserID)
				FOR XML PATH('')),1,1,'')

				SELECT @ReportCategorieIDs=STUFF((select distinct ',' +cast(ReportCategoryID as nvarchar(max)) from UserReportCategories 
				where UserID=@UserID
				FOR XML PATH('')),1,1,'')
			End
	End
select EntityID,Company CompanyName,Email,Switchboard,comptel CellNo,
website Website,Type,Buscat BusCat,AccountNo,SubType,ABC ABCField,
SalesCons,AccountStatus,AlternateCompany,Industry,SolutionRep,
TeleSalesRep,ValueAddRep,Divisions,Fax,DateAdded DateCreated,
DateModified,Comments,IsSupplier,DefaultContact into #Companies
from V_OnlineCompaniesListView
where Active=@ShowInActive and (isnull(@EntityIDs,'') ='' OR CharIndex(',' + convert(varchar,EntityID ) +',' ,  ',' + @EntityIDs + ',') > 0) and
(isnull(@ReportCategorieIDs,'') ='' OR CharIndex(',' + convert(varchar,ReportCategoryID ) +',' ,  ',' + @ReportCategorieIDs + ',') > 0) and
(@CompanySearch IS NULL OR Company like '%'+ @CompanySearch + '%') and
(isnull(@SalesRegionIDs,'') ='' OR CharIndex(',' + convert(varchar,SalesRegionID ) +',' ,  ',' + @SalesRegionIDs + ',') > 0)
Declare @Count int=0
select @Count=COUNT(EntityID) from #Companies

select @Count AS 'RowCount',* from #Companies
order by CompanyName
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

End
GO