SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_COMPANY_LIST](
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
@ABCs as Nvarchar(max),
@AccountNo  as Nvarchar(max),
@SalesCons as Nvarchar(max),
@Industrys as Nvarchar(max),
@BusCats as Nvarchar(max),
@ValueAddReps as Nvarchar(max),
@TeleSalesReps as Nvarchar(max),
@SolutionReps as Nvarchar(max),
@Types as Nvarchar(max),
@SubTypes as Nvarchar(max),
@Region as Nvarchar(max),
@Country as Nvarchar(max),
@isSingle as bit,
@CompanySearch as Nvarchar(max),
@FinancialSearch as Nvarchar(max),
@AddressSearch as Nvarchar(max),
@IsMatchAll as bit,
@Sector1 as Nvarchar(max),
@Sector2 as Nvarchar(max),
@Sector3 as Nvarchar(max),
@Sector4 as Nvarchar(max),
@GroupID as int,
@ControlType as Nvarchar(max),
@TextValue as Nvarchar(max),
@isMatMatchAll as bit,
@MatrixGroups as Nvarchar(max),
@ContractInfoCommonSearch as Nvarchar(max)
)
AS
/***************************************************************************
Created by        :     MUBIN SAIYED
Created date      :     2018/05/21
Last modified by  :     BHAVESH DABHI
Last modified     :     2019/05/24
Comments          :     Resolved the issue of sorting the list.

***************************************************************************/
Declare @RowCount int
Declare @EntityIDs Table
(
  EntityID int
)
Declare @ResultEntityIDs Table
(
  EntityID int
)
Declare @UserDivisionIDs Table
(
  DivisionID int
)

Declare @ContractInfo Table
(
  DivisionID int,
  Customer_Number nvarchar(max)
)

if(@ContractInfoCommonSearch is not null)
begin
	Insert into @ContractInfo 
	select DivisionID,[Customer Number] from V_Dynamics_PopProducts
where (@ContractInfoCommonSearch IS NULL OR [Serial No_] like '%'+ @ContractInfoCommonSearch + '%')
or (@ContractInfoCommonSearch IS NULL OR Description like '%'+ @ContractInfoCommonSearch + '%')
end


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
	print 'dsfsdfdf'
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
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityID in (select EntityID from @ResultEntityIDs))) 
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@AccountNo IS NULL OR AccountNo like '%'+ @AccountNo + '%')
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@Industrys is null or @Industrys = '' OR CharIndex(',' + convert(varchar,IndustryID ) +',' ,  ',' + @Industrys + ',') > 0)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@ValueAddReps is null or @ValueAddReps = '' OR CharIndex(',' + convert(varchar,SalesValueID ) +',' ,  ',' + @ValueAddReps + ',') > 0)
and (@TeleSalesReps is null or @TeleSalesReps = '' OR CharIndex(',' + convert(varchar,SalesTeleID ) +',' ,  ',' + @TeleSalesReps + ',') > 0)
and (@SolutionReps is null or @SolutionReps = '' OR CharIndex(',' + convert(varchar,SalesSolutionID ) +',' ,  ',' + @SolutionReps + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and ((@isSingle=1 and
((@CompanySearch != 'all'
and((@CompanySearch='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Company,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@CompanySearch!='_' and Company like @CompanySearch + '%'))) 
or (@CompanySearch = 'all')))or
(@isSingle=0 and (@CompanySearch IS NULL OR Company like '%'+ @CompanySearch + '%' OR AccountNo like '%'+ @CompanySearch + '%' or  SalesCons like '%'+ @CompanySearch + '%'
or  LegalName like '%'+ @CompanySearch + '%'or  Email like '%'+ @CompanySearch + '%')))
and (@FinancialSearch IS NULL OR DefaultPriceCategory like '%'+ @FinancialSearch + '%' OR VATnum like '%'+ @FinancialSearch + '%' or  TaxType like '%'+ @FinancialSearch + '%'
or  VATexemptNum like '%'+ @FinancialSearch + '%' or  compregnum like '%'+ @FinancialSearch + '%' or  CreditLimit like '%'+ @FinancialSearch + '%' or  AccountTo like '%'+ @FinancialSearch + '%'
or  PaymentTerms like '%'+ @FinancialSearch + '%' or  AccountStatus like '%'+ @FinancialSearch + '%')
and (EntityID in (select EntityID from EntityAddress WHERE @AddressSearch   IS NULL OR Address1 like '%'+ @AddressSearch + '%' OR Address2 like '%'+ @AddressSearch + '%' 
or  Address3 like '%'+ @AddressSearch + '%' or  Address4 like '%'+ @AddressSearch + '%' or  Address5 like '%'+ @AddressSearch + '%' 
or  City like '%'+ @AddressSearch + '%' or  Region like '%'+ @AddressSearch + '%'or  Code like '%'+ @AddressSearch + '%' or  Country like '%'+ @AddressSearch + '%'
or  State like '%'+ @AddressSearch + '%'))
and ((ISNULL(@Sector1,'')='' and ISNULL(@Sector2,'')='' and ISNULL(@Sector3,'')='' and ISNULL(@Sector4,'')='') or
((@IsMatchAll=0 and EntityID in (select EntityID from EntitySector where
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0)and Sector=1) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0)and Sector=2) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0) and Sector=3) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0) and Sector=4)
)) or
(@IsMatchAll=1 and EntityID in (select EntityID from EntitySector where
((@Sector1 is null or @Sector1 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0 and sector=1)) and
(@Sector2 is null or @Sector2 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0 and sector=2)) and
(@Sector3 is null or @Sector3 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0 and sector=3)) and
(@Sector4 is null or @Sector4 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0 and sector=4))
)))))
and ((@GroupID is null)
or (@GroupID is not null and 
((@ControlType != 'Text') or
(@ControlType ='Text' and EntityID in (select cfv.EntityID from CustomFieldValues cfv 
join CustomFields cf on cfv.CustomFieldID = cf.CustomFieldID where cf.ControlType = @ControlType and 
(@TextValue IS NULL OR cfv.Value like '%'+ @TextValue + '%')
)))))
and ((@ContractInfoCommonSearch is null)
or (@ContractInfoCommonSearch is not null and 
EntityID in (select EntityID from EntityDivision where DivisionID in (select DivisionID from @ContractInfo))
and ((DynamicsAccNo in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo2 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo3 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo4 in (select Customer_Number from @ContractInfo)))))
and (@MatrixGroups is null or @MatrixGroups = '' OR CharIndex(',' + convert(varchar,EntityID ) +',' ,  ',' + @MatrixGroups + ',') > 0)


Insert into @EntityIDs 
select EntityID
from V_OnlineCompaniesListView
where Active=@ShowInActive
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityID in (select EntityID from @ResultEntityIDs))) 
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@AccountNo IS NULL OR AccountNo like '%'+ @AccountNo + '%')
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@Industrys is null or @Industrys = '' OR CharIndex(',' + convert(varchar,IndustryID ) +',' ,  ',' + @Industrys + ',') > 0)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@ValueAddReps is null or @ValueAddReps = '' OR CharIndex(',' + convert(varchar,SalesValueID ) +',' ,  ',' + @ValueAddReps + ',') > 0)
and (@TeleSalesReps is null or @TeleSalesReps = '' OR CharIndex(',' + convert(varchar,SalesTeleID ) +',' ,  ',' + @TeleSalesReps + ',') > 0)
and (@SolutionReps is null or @SolutionReps = '' OR CharIndex(',' + convert(varchar,SalesSolutionID ) +',' ,  ',' + @SolutionReps + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and ((@isSingle=1 and
((@CompanySearch != 'all'
and((@CompanySearch='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Company,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@CompanySearch!='_' and Company like @CompanySearch + '%'))) 
or (@CompanySearch = 'all')))or
(@isSingle=0 and (@CompanySearch IS NULL OR Company like '%'+ @CompanySearch + '%' OR AccountNo like '%'+ @CompanySearch + '%' or  SalesCons like '%'+ @CompanySearch + '%'
or  LegalName like '%'+ @CompanySearch + '%'or  Email like '%'+ @CompanySearch + '%')))
and (@FinancialSearch IS NULL OR DefaultPriceCategory like '%'+ @FinancialSearch + '%' OR VATnum like '%'+ @FinancialSearch + '%' or  TaxType like '%'+ @FinancialSearch + '%'
or  VATexemptNum like '%'+ @FinancialSearch + '%' or  compregnum like '%'+ @FinancialSearch + '%' or  CreditLimit like '%'+ @FinancialSearch + '%' or  AccountTo like '%'+ @FinancialSearch + '%'
or  PaymentTerms like '%'+ @FinancialSearch + '%' or  AccountStatus like '%'+ @FinancialSearch + '%')
and (EntityID in (select EntityID from EntityAddress WHERE @AddressSearch   IS NULL OR Address1 like '%'+ @AddressSearch + '%' OR Address2 like '%'+ @AddressSearch + '%' 
or  Address3 like '%'+ @AddressSearch + '%' or  Address4 like '%'+ @AddressSearch + '%' or  Address5 like '%'+ @AddressSearch + '%' 
or  City like '%'+ @AddressSearch + '%' or  Region like '%'+ @AddressSearch + '%'or  Code like '%'+ @AddressSearch + '%' or  Country like '%'+ @AddressSearch + '%'
or  State like '%'+ @AddressSearch + '%'))
and ((ISNULL(@Sector1,'')='' and ISNULL(@Sector2,'')='' and ISNULL(@Sector3,'')='' and ISNULL(@Sector4,'')='') or
((@IsMatchAll=0 and EntityID in (select EntityID from EntitySector where
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0)and Sector=1) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0)and Sector=2) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0) and Sector=3) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0) and Sector=4)
)) or
(@IsMatchAll=1 and EntityID in (select EntityID from EntitySector where
((@Sector1 is null or @Sector1 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0 and sector=1)) and
(@Sector2 is null or @Sector2 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0 and sector=2)) and
(@Sector3 is null or @Sector3 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0 and sector=3)) and
(@Sector4 is null or @Sector4 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0 and sector=4))
)))))
and ((@GroupID is null)
or (@GroupID is not null and 
((@ControlType != 'Text') or
(@ControlType ='Text' and EntityID in (select cfv.EntityID from CustomFieldValues cfv 
join CustomFields cf on cfv.CustomFieldID = cf.CustomFieldID where cf.ControlType = @ControlType and 
(@TextValue IS NULL OR cfv.Value like '%'+ @TextValue + '%')
)))))
and ((@ContractInfoCommonSearch is null)
or (@ContractInfoCommonSearch is not null and 
EntityID in (select EntityID from EntityDivision where DivisionID in (select DivisionID from @ContractInfo))
and ((DynamicsAccNo in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo2 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo3 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo4 in (select Customer_Number from @ContractInfo)))))
and (@MatrixGroups is null or @MatrixGroups = '' OR CharIndex(',' + convert(varchar,EntityID ) +',' ,  ',' + @MatrixGroups + ',') > 0)


;WITH PetaQuery AS
(select  @RowCount as 'RowCount',ROW_NUMBER() OVER (
ORDER BY
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN Company END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN Company END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN SwitchBoard END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN SwitchBoard END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN Website END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN Website END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN Type END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN Type END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN BusCat END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN BusCat END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
            THEN AccountNo END ASC,
      CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
            THEN AccountNo END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
            THEN SalesCons END ASC,
      CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
            THEN SalesCons END DESC,
CASE WHEN @SortBy = 8 AND @SortOrder = 'ASC'
            THEN SubType END ASC,
      CASE WHEN @SortBy = 8 AND @SortOrder = 'DESC'
            THEN SubType END DESC,
CASE WHEN @SortBy = 9 AND @SortOrder = 'ASC'
            THEN ABC END ASC,
      CASE WHEN @SortBy = 9 AND @SortOrder = 'DESC'
            THEN ABC END DESC,
CASE WHEN @SortBy = 10 AND @SortOrder = 'ASC'
            THEN AccountStatus END ASC,
      CASE WHEN @SortBy = 10 AND @SortOrder = 'DESC'
            THEN AccountStatus END DESC,
CASE WHEN @SortBy = 11 AND @SortOrder = 'ASC'
            THEN AlternateCompany END ASC,
      CASE WHEN @SortBy = 11 AND @SortOrder = 'DESC'
            THEN AlternateCompany END DESC,
CASE WHEN @SortBy = 12 AND @SortOrder = 'ASC'
            THEN Comments END ASC,
      CASE WHEN @SortBy = 12 AND @SortOrder = 'DESC'
            THEN Comments END DESC,
CASE WHEN @SortBy = 13 AND @SortOrder = 'ASC'
            THEN Email END ASC,
      CASE WHEN @SortBy = 13 AND @SortOrder = 'DESC'
            THEN Email END DESC,
CASE WHEN @SortBy = 14 AND @SortOrder = 'ASC'
            THEN ValueAddRep END ASC,
      CASE WHEN @SortBy = 14 AND @SortOrder = 'DESC'
            THEN ValueAddRep END DESC,
CASE WHEN @SortBy = 15 AND @SortOrder = 'ASC'
            THEN TeleSalesRep END ASC,
      CASE WHEN @SortBy = 15 AND @SortOrder = 'DESC'
            THEN TeleSalesRep END DESC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'ASC'
            THEN SolutionRep END ASC,
CASE WHEN @SortBy = 16 AND @SortOrder = 'DESC'
            THEN SolutionRep END DESC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'ASC'
            THEN Industry END ASC,
CASE WHEN @SortBy = 17 AND @SortOrder = 'DESC'
            THEN Industry END DESC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'ASC'
            THEN Divisions END ASC,
CASE WHEN @SortBy = 18 AND @SortOrder = 'DESC'
            THEN Divisions END DESC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'ASC'
            THEN Divisions END ASC,
CASE WHEN @SortBy = 19 AND @SortOrder = 'DESC'
            THEN Divisions END DESC,
CASE WHEN @SortBy = 0  
            THEN Company END ASC

) as 'RowNumber',EntityID, Company as CompanyName,Email,Switchboard,website,Type,Buscat,AccountNo,SubType,ABC as ABCField,SalesCons,AccountStatus,AlternateCompany,
	   Industry,SolutionRep,TeleSalesRep,ValueAddRep,Divisions,Fax,DateAdded as DateCreated,DateModified,Comments,DefaultContact
from V_OnlineCompaniesListView
where Active=@ShowInActive
and ((@IsSupplier =1 OR IsSupplier >= @IsSupplier) or (@IsSupplier =0))
and ((@IsAdmin =1 and (@DefaultDivisions is null or @DefaultDivisions ='')) or(EntityID in (select EntityID from @ResultEntityIDs))) 
and (@ABCs is null or @ABCs = '' OR CharIndex(',' + convert(varchar,ABCCatID ) +',' ,  ',' + @ABCs + ',') > 0)
and (@AccountNo IS NULL OR AccountNo like '%'+ @AccountNo + '%')
and (@SalesCons is null or @SalesCons = '' OR CharIndex(',' + convert(varchar,SalesConsID ) +',' ,  ',' + @SalesCons + ',') > 0 OR SalesConsID is null)
and (@Industrys is null or @Industrys = '' OR CharIndex(',' + convert(varchar,IndustryID ) +',' ,  ',' + @Industrys + ',') > 0)
and (@BusCats is null or @BusCats = '' OR CharIndex(',' + convert(varchar,BusCatID ) +',' ,  ',' + @BusCats + ',') > 0)
and (@ValueAddReps is null or @ValueAddReps = '' OR CharIndex(',' + convert(varchar,SalesValueID ) +',' ,  ',' + @ValueAddReps + ',') > 0)
and (@TeleSalesReps is null or @TeleSalesReps = '' OR CharIndex(',' + convert(varchar,SalesTeleID ) +',' ,  ',' + @TeleSalesReps + ',') > 0)
and (@SolutionReps is null or @SolutionReps = '' OR CharIndex(',' + convert(varchar,SalesSolutionID ) +',' ,  ',' + @SolutionReps + ',') > 0)
and (@Types is null or @Types = '' OR CharIndex(',' + convert(varchar,EntityTypeID ) +',' ,  ',' + @Types + ',') > 0)
and (@SubTypes is null or @SubTypes = '' OR CharIndex(',' + convert(varchar,entitysubtypeid ) +',' ,  ',' + @SubTypes + ',') > 0)
and (@Region is null or @Region = '' OR EntityID in (select EntityID from EntityAddress ea where CharIndex(',' +ea.Region  +',' ,  ',' + @Region + ',') > 0))
and (@Country is null or @Country = '' OR EntityID in (select EntityID from EntityAddress ea where ea.Country LIKE '%'+@Country+'%'))
and ((@isSingle=1 and
((@CompanySearch != 'all'
and((@CompanySearch='_' and CharIndex(',' + convert(varchar,SUBSTRING(Isnull(Company,''), 1, 1) ) +',' ,  ',0,1,2,3,4,5,6,7,8,9,') > 0) 
or (@CompanySearch!='_' and Company like @CompanySearch + '%'))) 
or (@CompanySearch = 'all')))or
(@isSingle=0 and (@CompanySearch IS NULL OR Company like '%'+ @CompanySearch + '%' OR AccountNo like '%'+ @CompanySearch + '%' or  SalesCons like '%'+ @CompanySearch + '%'
or  LegalName like '%'+ @CompanySearch + '%'or  Email like '%'+ @CompanySearch + '%')))
and (@FinancialSearch IS NULL OR DefaultPriceCategory like '%'+ @FinancialSearch + '%' OR VATnum like '%'+ @FinancialSearch + '%' or  TaxType like '%'+ @FinancialSearch + '%'
or  VATexemptNum like '%'+ @FinancialSearch + '%' or  compregnum like '%'+ @FinancialSearch + '%' or  CreditLimit like '%'+ @FinancialSearch + '%' or  AccountTo like '%'+ @FinancialSearch + '%'
or  PaymentTerms like '%'+ @FinancialSearch + '%' or  AccountStatus like '%'+ @FinancialSearch + '%')
and (EntityID in (select EntityID from EntityAddress WHERE @AddressSearch   IS NULL OR Address1 like '%'+ @AddressSearch + '%' OR Address2 like '%'+ @AddressSearch + '%' 
or  Address3 like '%'+ @AddressSearch + '%' or  Address4 like '%'+ @AddressSearch + '%' or  Address5 like '%'+ @AddressSearch + '%' 
or  City like '%'+ @AddressSearch + '%' or  Region like '%'+ @AddressSearch + '%'or  Code like '%'+ @AddressSearch + '%' or  Country like '%'+ @AddressSearch + '%'
or  State like '%'+ @AddressSearch + '%'))
and ((ISNULL(@Sector1,'')='' and ISNULL(@Sector2,'')='' and ISNULL(@Sector3,'')='' and ISNULL(@Sector4,'')='') or
((@IsMatchAll=0 and EntityID in (select EntityID from EntitySector where
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0)and Sector=1) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0)and Sector=2) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0) and Sector=3) or
((CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0) and Sector=4)
)) or
(@IsMatchAll=1 and EntityID in (select EntityID from EntitySector where
((@Sector1 is null or @Sector1 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector1 + ',') > 0 and sector=1)) and
(@Sector2 is null or @Sector2 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector2 + ',') > 0 and sector=2)) and
(@Sector3 is null or @Sector3 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector3 + ',') > 0 and sector=3)) and
(@Sector4 is null or @Sector4 = '' OR (CharIndex(',' + convert(varchar,SectorID ) +',' ,  ',' + @Sector4 + ',') > 0 and sector=4))
)))))
and ((@GroupID is null)
or (@GroupID is not null and 
((@ControlType != 'Text') or
(@ControlType ='Text' and EntityID in (select cfv.EntityID from CustomFieldValues cfv 
join CustomFields cf on cfv.CustomFieldID = cf.CustomFieldID where cf.ControlType = @ControlType and 
(@TextValue IS NULL OR cfv.Value like '%'+ @TextValue + '%')
)))))
and ((@ContractInfoCommonSearch is null)
or (@ContractInfoCommonSearch is not null and 
EntityID in (select EntityID from EntityDivision where DivisionID in (select DivisionID from @ContractInfo))
and ((DynamicsAccNo in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo2 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo3 in (select Customer_Number from @ContractInfo))
or (DynamicsAccNo4 in (select Customer_Number from @ContractInfo)))))
and (@MatrixGroups is null or @MatrixGroups = '' OR CharIndex(',' + convert(varchar,EntityID ) +',' ,  ',' + @MatrixGroups + ',') > 0)
)
SELECT * FROM PetaQuery
WHERE (RowNumber > @Start AND (RowNumber <= (@length + @Start))) or @length=-1

Declare @StatusViewColumn Table
(
StatusID int,
Color nvarchar(max),
Position int
)

insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where UserID=@UserID and ClassType='CrmCompanyStats' and isListStatus=1 and isHidden !=1

Declare @UserCount int=0
set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
if @UserCount = 0
BEGIN
insert into @StatusViewColumn
select StatusID,StatusColor,Position from StatusViewColumn
where RoleID=@RoleID and ClassType='CrmCompanyStats' and isListStatus=1 and isHidden !=1
END

Declare @ContactCount int
select @ContactCount=count(EntityContactID) from EntityContact ec
join @EntityIDs e on ec.EntityID = e.EntityID
where ec.Inactive=1 

--Declare @ActivityCount int
--select @ActivityCount=count(ID) from V_COMPANY_ACTIVITY_REPORT_TOTAL  ar
--join @EntityIDs e on ar.EntityID = e.EntityID

Declare @ProspectCount int
select @ProspectCount=count(LeadID) from V_DEALS_LIST where Status='NEW PROSPECT' and EntityID in (select EntityID from @EntityIDs)

Declare @QuoteCount int
select @QuoteCount=count(DocID) from V_QUOTE_LIST where DocStatus='Completed' and EntityID in (select EntityID from @EntityIDs) 

Declare @StatusViewColumn1 Table
(
StatusID int,
Status nvarchar(max),
Count int
)
Insert into @StatusViewColumn1 values(1,'TOTAL COMPANIES',@RowCount)
Insert into @StatusViewColumn1 values(2,'TOTAL CONTACTS',@ContactCount)
--Insert into @StatusViewColumn1 values(3,'TOTAL ACTIVITIES',@ActivityCount)
Insert into @StatusViewColumn1 values(3,'TOTAL PROSPECTS',@ProspectCount)
Insert into @StatusViewColumn1 values(4,'TOTAL QUOTES',@QuoteCount)

select sc1.StatusID,sc.Color,sc1.Status,sc1.Count,CAST(0 as decimal(18,2)) as Value,sc.Position from @StatusViewColumn sc
join @StatusViewColumn1 sc1 on sc.StatusID=sc1.StatusID
order by sc.Position
GO