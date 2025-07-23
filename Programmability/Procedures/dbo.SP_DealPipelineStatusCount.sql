SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_DealPipelineStatusCount]
(
@start BIGINT = null,
@end BIGINT = null,
@Order Int = null,
@Column varchar(max) = null,
@CompanyName varchar(max) = null,
@SalesRepIDs varchar(max) = null,
@LeadFromIDs varchar(max) = null,
@ProbabilityIDs varchar(max) = null,
@Status int  = null,
@Year int  = null,
@DivisionIDs varchar(max) = null,
@DateFrom datetime = null,
@DateTo datetime = null,
@ExpectedCloseDateFrom datetime = null,
@ExpectedCloseDateTo datetime = null,
@IsAdmin bit = null,
@UserId int = null,
@isSalesForcast bit = null,
@PreSalesRepId nvarchar(max)=null,
@LeadGenerator nvarchar(max)=null,
@TeleSalesRep nvarchar(max)=null,
@AreaCountry nvarchar(max) = null,
@ABCList nvarchar(max)=null,
@Dealname nvarchar(max)=null,
@IndustryList nvarchar(max)=null,
@ProductOfInterestList StringArray readonly,
@ProductTypeOfInterest StringArray readonly,
@RegionList nvarchar(max)=null,
@StatusList nvarchar(max)=null,
@TypeList nvarchar(max)=null,
@SubTypeList nvarchar(max)=null,
@ShowWeightedForcast bit = 0,
@RoleID int = null,
@SalesboardID int = null,
@MachineDetails nvarchar(max) = null
--@TimelineStatus nvarchar(max) = null,
--@TimelineDateFrom datetime = null,
--@TimelineDateTo datetime = null
)
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     10/04/2020
Last modified by  :     Bhavesh Dabhi
Last modified     :     2025/07/22
Comments		  :		Resolved prospect kanban display based on position
***************************************************************************/
SET ARITHABORT ON
BEGIN
DECLARE @IsEnableSalesBoard AS BIT
SET @IsEnableSalesBoard=(select top 1 SettingValue from SystemSetting where SettingName='ENABLE_SALES_BOARD')

DECLARE @IsSalesManager as bit

set @IsSalesManager = (Select ISNULL(IsSalesManager,0) From Users U Left Join Staff S ON U.StaffID = S.StaffID Where U.UserID = @UserId)

Declare @DealIDs Table    
(    
  DealID int    
)   

if(@MachineDetails is not null and @MachineDetails != '')    
Begin    
	Insert into @DealIDs    
	select jm.LeadID from LeadMachine jm join MachineDetails md on jm.MachineID = md.MachineConfigID    
	left join LinkLookup ll on md.MachineMakeID = ll.LinkLookupID 
	Left Join Staff sm  
	ON MD.StaffMemberID = sm.StaffID  
	Left Join Staff cu  
	ON MD.CurrentUserID = cu.StaffID  
	Left Join Lookup ws  
	ON MD.WarrentySupplierID = ws.LookupID  
	Left Join Lookup LMD  
	On MD.StatusID = LMD.LookupID  
	Left Join AccStock AST  
	ON MD.StockID = AST.StockID  
	Left Join Lookup ST  
	ON AST.StockType = ST.LookupID  
	Left Join LinkLookup SST  
	ON AST.SubTypeID = SST.LinkLookupID  
	Left Join Lookup MM  
	On MD.MachineMakeID = MM.LookupID
	where (md.MachineDescription LIKE '%'+@MachineDetails+'%' 
	OR ll.Value LIKE '%'+@MachineDetails+'%' 
	OR md.Serialno LIKE '%'+@MachineDetails+'%' 
	OR md.MachineNumber LIKE '%'+@MachineDetails+'%'
	OR MD.Framalink LIKE '%'+@MachineDetails+'%'
	OR AST.StockCode LIKE '%'+@MachineDetails+'%'
	OR AST.StockDescription LIKE '%'+@MachineDetails+'%'
	OR ST.Value LIKE '%'+@MachineDetails+'%'
	OR SST.Value LIKE '%'+@MachineDetails+'%'
	OR MM.Value LIKE '%'+@MachineDetails+'%'
	OR LMD.Value LIKE '%'+@MachineDetails+'%'
	OR ws.Value LIKE '%'+@MachineDetails+'%'
	OR cu.Firstname LIKE '%'+@MachineDetails+'%'
	OR cu.Surname LIKE '%'+@MachineDetails+'%'
	OR sm.Firstname LIKE '%'+@MachineDetails+'%'
	OR sm.Surname LIKE '%'+@MachineDetails+'%'
	OR MD.Licenceno LIKE '%'+@MachineDetails+'%' 
	OR MD.CDNo LIKE '%'+@MachineDetails+'%' 
	OR MD.Notes LIKE '%'+@MachineDetails+'%'  
	OR MD.IPAddress LIKE '%'+@MachineDetails+'%' 
	OR MD.InterfaceScale LIKE '%'+@MachineDetails+'%' 
	OR MD.Options LIKE '%'+@MachineDetails+'%'
	)    
End 

Declare @StatusViewColumn Table
	(
	StatusID int,
	[Status] nvarchar(max),
	Color nvarchar(max),
	Position int,
	UseCustomColor bit
	)

	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where UserID=@UserId and ClassType='dealstatus' and ISNULL(isListStatus,0)=0 AND ((ISNULL(@IsEnableSalesBoard,0) =1 AND LinkTo = isnull(@SalesboardID,-1)) OR (ISNULL(@IsEnableSalesBoard,0) !=1 AND LinkTo IS NULL))
	 
	Declare @UserCount int=0
	set @UserCount=(SELECT COUNT(*) FROM @StatusViewColumn)
	if @UserCount = 0
	BEGIN
	insert into @StatusViewColumn
	select StatusID,l.Value,StatusColor,Position,UseCustomColor from StatusViewColumn
	JOIN Lookup l on StatusID = l.LookupID
	where RoleID=@RoleID and ClassType='dealstatus' and ISNULL(isListStatus,0)=0 AND ISNULL(isHidden,0)!=1 AND ((ISNULL(@IsEnableSalesBoard,0) =1 AND LinkTo = isnull(@SalesboardID,-1)) OR (ISNULL(@IsEnableSalesBoard,0) !=1 AND LinkTo IS NULL))
	END


DECLARE @productofinterestcount int = (select count([value]) from @ProductOfInterestList);
DECLARE @producttypeofinterestcount int = (select count([value]) from @ProductTypeOfInterest);

DECLARE @WonStatus INT
DECLARE @LostStatus INT
set @WonStatus = (select LookupID from Lookup where Class = 'dealstatus' AND Value = 'WON' AND ((@SalesboardID IS NULL AND LookupID NOT IN (select DISTINCT StatusID from SalesBoardStatusLink)) OR (@SalesboardID IS NOT NULL AND LookupID IN (select DISTINCT StatusID from SalesBoardStatusLink where SalesboardID = @SalesboardID))))
set @LostStatus = (select LookupID from Lookup where Class = 'dealstatus' AND Value = 'LOST' AND ((@SalesboardID IS NULL AND LookupID NOT IN (select DISTINCT StatusID from SalesBoardStatusLink)) OR (@SalesboardID IS NOT NULL AND LookupID IN (select DISTINCT StatusID from SalesBoardStatusLink where SalesboardID = @SalesboardID))))

	if(isnull(@isSalesForcast,0) = 0)
	Begin
		Select svc.StatusID StatusID,svc.Status Status,ISNULL(y.Count,0) Count,ISNULL(y.Total,'0.00') Total,
		ISNULL(y.TotalQty,'0') TotalQty,ISNULL(y.WeightedForecast,'0.00') WeightedForecast,ISNULL(y.WeightedQty,'0') WeightedQty,
		svc.Color as StatusColor, svc.UseCustomColor
		from @StatusViewColumn svc 
		left join 
		(SELECT X.StatusID,X.Status,COUNT(X.LeadID) Count,FORMAT(SUM(X.Value),'0.00') Total,FORMAT(SUM(X.Qty),'0.#') TotalQty,
		FORMAT(SUM(X.WeightedForecast),'0.00') WeightedForecast,FORMAT(SUM(X.WeightedQty),'0.#') WeightedQty
		 FROM 
		(SELECT distinct
		LD.LeadID AS LeadID,
		EN.Company,
		EC.FirstName AS Firstname,
		EC.Surname,
		LD.DateCreated,
		ISNULL(LD.Qty,0) as Qty,
		L.Value AS Status,
		PP.Value AS Probability,
		IIF( @ShowWeightedForcast=1 AND LD.ProbabilityID IS NOT NULL AND PP.Perc !=0 AND ISNULL(LD.InitialAmount,0)!=0, (ISNULL(LD.InitialAmount, 0 )*PP.Perc/100),  0) WeightedForecast,
		IIF(@ShowWeightedForcast=1 AND LD.ProbabilityID IS NOT NULL AND PP.Perc !=0 AND ISNULL(LD.QTY,0)!=0, (ISNULL(LD.QTY, 0 )*PP.Perc/100),  0) WeightedQty,
		LD.InitialAmount AS Value,
		EN.EntityID AS EntityID,
		EC.EntityContactID AS EntityContactID,
		LD.StatusID,
		PP.LookupID AS ProbabilityID,
		LD.LeadFromID AS LeadFromID,
		LF.Value AS LeadFromName,
		LD.SalesConsID AS SalesRepID,
		SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
		SALREP.StaffPicture as SalesRepImage,
		EC.Email AS Email,
		LD.DivisionID AS DivisionID,
		EC.IndustryID AS IndustryID,
		IND.Value AS IndustryName,
		CONVERT(bit, 'false') AS isExpired,
		LD.ProductTypes AS ProductType,
		LD.Products AS Products,
		LD.LeadName,
		LD.Notes,
		(SELECT STUFF
		((SELECT DISTINCT ', ' + StockDescription
		FROM AccStock
		WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
		FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
		'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
		LD.ExpectedCloseDate,
		(select TOP 1 Date from LeadStatusLog where LeadID = LD.LeadID order by Date desc) as StatusDate,
		EN.Email as CompanyEmail
		FROM dbo.LeadDetails AS LD
		LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID

		-- Kyle 2018.10.12 10:37
		-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
		LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
		LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID

		LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
		LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
		--LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID
		LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
		LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID
		LEFT OUTER JOIN (select LookupID,Class,Value,REPLACE(value,'%','') Perc from dbo.Lookup 
		where Class='pipelineprobability' 
		and ISNUMERIC(REPLACE(value,'%',''))=1) PP ON LD.ProbabilityID=PP.LookupID
		WHERE ISNULL(LD.isDeal,0) = 1 
		AND ((ISNULL(@IsAdmin, 0) = 1) OR ((@IsSalesManager = 1 AND LD.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserId)) OR 
(@IsSalesManager = 0 AND SALREP1.UserID = @UserId)))
		AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
		AND (@SalesRepIDs IS NULL OR CharIndex(',' + convert(varchar, LD.SalesConsID) +',' ,  ',' + @SalesRepIDs + ',') > 0)
		AND (@ProbabilityIDs IS NULL OR CharIndex(',' + convert(varchar, LD.ProbabilityID) +',' ,  ',' + @ProbabilityIDs + ',') > 0) 
		AND (@LeadFromIDs IS NULL OR CharIndex(',' + convert(varchar, LD.LeadFromID) +',' ,  ',' + @LeadFromIDs + ',') > 0) 
		AND (@DivisionIDs IS NULL OR CharIndex(',' + convert(varchar, LD.DivisionID) +',' ,  ',' + @DivisionIDs + ',') > 0) 
		AND (@Status IS NULL OR LD.StatusID = @Status)
		AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
		AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
		AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
		AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
		AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))
		AND (@PreSalesRepId IS NULL OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0) 
		AND (@TeleSalesRep IS NULL OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0) 
		AND (@LeadGenerator IS NULL OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0) 
		AND (@AreaCountry IS NULL OR LD.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
		AND (@Dealname IS NULL OR LD.LeadName like '%'+ @Dealname + '%')
		AND (@RegionList IS NULL OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@RegionList+',')>0)
		AND (@IndustryList  IS NULL OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryList+',')>0)
		AND (@TypeList IS NULL OR charIndex(','+convert(varchar,LD.EntityTypeID)+',',','+ @TypeList+',')>0)
		AND (@SubTypeList IS NULL OR charIndex(','+convert(varchar,LD.EntitySubTypeID)+',',','+@SubTypeList+',')>0)
		AND (@ABCList IS NULL OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCList+',')>0)
		AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select DealID from @DealIDs))
		--AND ((@TimelineStatus IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
		--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
		--(@TimelineStatus IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
		--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
		--)

		AND (@productofinterestcount = 0 OR (
		 EXISTS 
			( 
				SELECT * 
				FROM @ProductOfInterestList AS i 
				WHERE CharIndex(','+ convert(varchar,i.value)+',',','+LD.Products+',')>0
			)
		))
		AND (@producttypeofinterestcount = 0 OR (
		 EXISTS 
			( 
				SELECT * 
				FROM @ProductTypeOfInterest AS i 
				WHERE 
					CharIndex(','+ convert(varchar,i.value)+',',','+LD.ProductTypes+',')>0
			)
		))
		AND (@StatusList IS NULL or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@StatusList+',')>0)
		) X 
		WHERE X.StatusID !=0 
		Group By X.StatusID,X.Status) y
		on svc.StatusID= y.StatusID
		order by svc.Position

	END
	ELSE
	BEGIN
		Declare @FirstDate datetime=DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
		Declare @LastDate datetime=EOMONTH(DATEADD(month,3,@FirstDate))
		Declare @MonthDetails Table
		(
			StatusID int,
			Status nvarchar(max),
			Year nvarchar(6)
		)
		Insert into @MonthDetails
		SELECT  isnull(DATEPART(mm,DATEADD(MONTH, x.number, @FirstDate)),0),isnull(FORMAT(DATEADD(MONTH, x.number, @FirstDate), 'MMMM'),'Set Close date!'),FORMAT(DATEADD(MONTH, x.number, @FirstDate), 'yyyy')
		FROM    master.dbo.spt_values x
		WHERE   x.type = 'P'        
		AND     x.number <= DATEDIFF(MONTH, @FirstDate, @LastDate)
		
		Insert into @MonthDetails
		select 0,'Set Close date!',null

		Select svc.StatusID,svc.Status,svc.Year,ISNULL(y.Count,0) Count,ISNULL(y.Total,'0.00') Total,
		ISNULL(y.TotalQty,'0') TotalQty,ISNULL(y.WeightedForecast,'0.00') WeightedForecast,ISNULL(y.WeightedQty,'0') WeightedQty
		from @MonthDetails svc 
		left join 
		(
		SELECT  isnull(DATEPART(mm,X.ExpectedCloseDate),0) StatusID,isnull(FORMAT(X.ExpectedCloseDate, 'MMMM'),'Set Close date!') Status,FORMAT(X.ExpectedCloseDate, 'yyyy') Year,COUNT(X.LeadID) Count,FORMAT(SUM(X.Value),'0.00') Total,FORMAT(SUM(X.Qty),'0.#') TotalQty,
		FORMAT(SUM(X.WeightedForecast),'0.00') WeightedForecast,FORMAT(SUM(X.WeightedQty),'0.#') WeightedQty,
		MIN(ExpectedCloseDate) ExpectedCloseDate
		 FROM 
		(
		SELECT distinct
		LD.LeadID AS LeadID,
		EN.Company,
		EC.FirstName AS Firstname,
		EC.Surname,
		LD.DateCreated,
		ISNULL(LD.Qty,0) as Qty,
		L.Value AS Status,
		PP.Value AS Probability,
		IIF( @ShowWeightedForcast=1 AND LD.ProbabilityID IS NOT NULL AND PP.Perc !=0 AND ISNULL(LD.InitialAmount,0)!=0, (ISNULL(LD.InitialAmount, 0 )*PP.Perc/100),  0) WeightedForecast,
		IIF(@ShowWeightedForcast=1 AND LD.ProbabilityID IS NOT NULL AND PP.Perc !=0 AND ISNULL(LD.QTY,0)!=0, (ISNULL(LD.QTY, 0 )*PP.Perc/100),  0) WeightedQty,
		LD.InitialAmount AS Value,
		EN.EntityID AS EntityID,
		EC.EntityContactID AS EntityContactID,
		LD.StatusID,
		PP.LookupID AS ProbabilityID,
		LD.LeadFromID AS LeadFromID,
		LF.Value AS LeadFromName,
		LD.SalesConsID AS SalesRepID,
		SALREP1.FirstName + ' ' + SALREP1.Surname AS SalesRepname,
		SALREP.StaffPicture as SalesRepImage,
		EC.Email AS Email,
		LD.DivisionID AS DivisionID,
		EC.IndustryID AS IndustryID,
		IND.Value AS IndustryName,
		CONVERT(bit, 'false') AS isExpired,
		LD.ProductTypes AS ProductType,
		LD.Products AS Products,
		LD.LeadName,
		LD.Notes,
		(SELECT STUFF
		((SELECT DISTINCT ', ' + StockDescription
		FROM AccStock
		WHERE StockID IN (SELECT Split.a.value('.', 'VARCHAR(100)') AS CVS
		FROM (SELECT CAST('<M>' + REPLACE(LD.Products, ',', '</M><M>') + '</M>' AS XML) AS CVS) AS A CROSS APPLY CVS.nodes('/M') AS Split(a)) FOR XML PATH(''), TYPE ).value('.',
		'NVARCHAR(MAX)'), 1, 2, '')) ProductList,
		LD.ExpectedCloseDate,
		(select TOP 1 Date from LeadStatusLog where LeadID = LD.LeadID order by Date desc) as StatusDate,
		EN.Email as CompanyEmail
		FROM dbo.LeadDetails AS LD
		LEFT OUTER JOIN dbo.Entity AS EN ON LD.EntityID = EN.EntityID

		-- Kyle 2018.10.12 10:37
		-- PLEASE DO NOT CHANGE THIS TO A USERID AS THIS NEEDS TO USE THE STAFFID
		LEFT OUTER JOIN dbo.Staff AS SALREP ON LD.SalesConsID = SALREP.StaffID
		LEFT OUTER JOIN dbo.Users AS SALREP1 ON SALREP.StaffID = SALREP1.StaffID

		LEFT OUTER JOIN dbo.EntityContact AS EC ON LD.EntityContactID = EC.EntityContactID
		LEFT OUTER JOIN dbo.Lookup AS L ON LD.StatusID = L.LookupID
		--LEFT OUTER JOIN dbo.Lookup AS Probability ON LD.ProbabilityID = Probability.LookupID
		LEFT OUTER JOIN dbo.Lookup AS LF ON LD.LeadFromID = LF.LookupID
		LEFT OUTER JOIN dbo.Lookup AS IND ON EC.IndustryID = IND.LookupID
		LEFT OUTER JOIN (select LookupID,Class,Value,REPLACE(value,'%','') Perc from dbo.Lookup 
		where Class='pipelineprobability' 
		and ISNUMERIC(REPLACE(value,'%',''))=1) PP ON LD.ProbabilityID=PP.LookupID
		WHERE ISNULL(LD.isDeal,0) = 1 
		AND ((ISNULL(@IsAdmin, 0) = 1) OR ((@IsSalesManager = 1 AND LD.DivisionID IN (SELECT DivisionID FROM UserDivisions WHERE UserID = @UserId)) OR 
(@IsSalesManager = 0 AND SALREP1.UserID = @UserId)))
		AND (@CompanyName IS NULL OR EN.Company like '%' + @CompanyName + '%' OR EC.Cell like '%' + @CompanyName + '%' OR EC.Phone1 like '%' + @CompanyName + '%' OR (EC.FirstName +' '+EC.Surname) like '%' + @CompanyName + '%' OR EC.Email like '%' + @CompanyName + '%')
		AND (@SalesRepIDs IS NULL OR CharIndex(',' + convert(varchar, LD.SalesConsID) +',' ,  ',' + @SalesRepIDs + ',') > 0)
		AND (@ProbabilityIDs IS NULL OR CharIndex(',' + convert(varchar, LD.ProbabilityID) +',' ,  ',' + @ProbabilityIDs + ',') > 0) 
		AND (@LeadFromIDs IS NULL OR CharIndex(',' + convert(varchar, LD.LeadFromID) +',' ,  ',' + @LeadFromIDs + ',') > 0) 
		AND (@DivisionIDs IS NULL OR CharIndex(',' + convert(varchar, LD.DivisionID) +',' ,  ',' + @DivisionIDs + ',') > 0) 
		AND (
		(((@Status IS NULL AND LD.ExpectedCloseDate is NULL) OR (CAST(LD.ExpectedCloseDate as date) > CAST(@FirstDate as date) AND CAST(LD.ExpectedCloseDate as date) <= CAST(@LastDate as date))) AND (@WonStatus IS NULL OR (@WonStatus IS NOT NULL AND LD.StatusID != @WonStatus)) AND (@LostStatus IS NULL OR (@LostStatus IS NOT NULL AND LD.StatusID != @LostStatus)))
		)
		AND (@SalesboardID IS NULL OR LD.SalesboardID = @SalesboardID)
		AND (@DateFrom IS NULL OR CAST(LD.DateCreated as DATE) >= CAST(@DateFrom as DATE))
		AND (@DateTo IS NULL OR CAST(LD.DateCreated as DATE) <= CAST(@DateTo as DATE))
		AND (@ExpectedCloseDateFrom IS NULL OR CAST(LD.ExpectedCloseDate as DATE) >= CAST(@ExpectedCloseDateFrom as DATE))
		AND (@ExpectedCloseDateTo IS NULL OR CAST(LD.ExpectedCloseDate as DATE) <= CAST(@ExpectedCloseDateTo as DATE))
		AND (@PreSalesRepId IS NULL OR CharIndex(',' + convert(varchar,LD.SalesPresalesID ) +',' ,  ',' + @PreSalesRepId + ',') > 0) 
		AND (@TeleSalesRep IS NULL OR CharIndex(',' + convert(varchar,LD.SalesTeleID ) +',' ,  ',' + @TeleSalesRep + ',') > 0) 
		AND (@LeadGenerator IS NULL OR CharIndex(',' + convert(varchar,LD.SaleLeadID ) +',' ,  ',' + @LeadGenerator + ',') > 0) 
		AND (@AreaCountry IS NULL OR LD.EntityID IN (select EntityID from EntityAddress where Region LIKE '%'+@AreaCountry+'%' OR Country LIKE '%'+@AreaCountry+'%'))
		AND (@Dealname IS NULL OR LD.LeadName like '%'+ @Dealname + '%')
		AND (@RegionList IS NULL OR CharIndex(','+convert(varchar,LD.Sales_Region)+',',','+@RegionList+',')>0)
		AND (@IndustryList  IS NULL OR CharIndex(','+convert(varchar,EC.IndustryID)+',',','+@IndustryList+',')>0)
		AND (@TypeList IS NULL OR charIndex(','+convert(varchar,LD.EntityTypeID)+',',','+ @TypeList+',')>0)
		AND (@SubTypeList IS NULL OR charIndex(','+convert(varchar,LD.EntitySubTypeID)+',',','+@SubTypeList+',')>0)
		AND (@ABCList IS NULL OR CharIndex(','+ convert(varchar,LD.ABCcatid)+',',','+@ABCList+',')>0)
		AND (ISNULL(@MachineDetails,'') = '' OR LD.LeadID IN (select DealID from @DealIDs))
		--AND ((@TimelineStatus IS NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL) OR
		--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NULL AND @TimelineDateTo IS NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0)) OR
		--(@TimelineStatus IS NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE))) OR
		--(@TimelineStatus IS NOT NULL AND @TimelineDateFrom IS NOT NULL AND @TimelineDateTo IS NOT NULL AND LD.LeadID IN (select lst.LeadID from LeadStatusLog lst where  CAST(lst.Date as DATE) >= CAST(@TimelineDateFrom as DATE) AND CAST(lst.Date as DATE) <= CAST(@TimelineDateTo as DATE) AND  CHARINDEX(','+ convert(varchar,lst.StatusID)+',',','+@TimelineStatus+',')>0))
		--)

		AND (@productofinterestcount = 0 OR (
		 EXISTS 
			( 
				SELECT * 
				FROM @ProductOfInterestList AS i 
				WHERE CharIndex(','+ convert(varchar,i.value)+',',','+LD.Products+',')>0
			)
		))
		AND (@producttypeofinterestcount = 0 OR (
		 EXISTS 
			( 
				SELECT * 
				FROM @ProductTypeOfInterest AS i 
				WHERE 
					CharIndex(','+ convert(varchar,i.value)+',',','+LD.ProductTypes+',')>0
			)
		))
		AND (@StatusList IS NULL or CHARINDEX(','+ convert(varchar,LD.StatusID)+',',','+@StatusList+',')>0)
		) X 
		Group By DATEPART(mm,X.ExpectedCloseDate),FORMAT(X.ExpectedCloseDate, 'MMMM'),FORMAT(X.ExpectedCloseDate, 'yyyy')
		) y
		on svc.StatusID= y.StatusID
		order by ISNULL(svc.Year,0), StatusID
	END
END
GO