SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_FLEET_SERVICE_LIST]
	(
		@Start AS INT,
		@Length AS INT,
		@SortBy as int ,
		@SortOrder as Nvarchar(max),
		@FleetID AS INT
	)
	as
	Begin
		Declare @ServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Service')  
		Declare @BrakeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Brake Service')  
		Declare @FridgeServiceTypeID int=(select Top 1 LookupID from Lookup where Class='FleetServiceType' and Value='Fridge Service')  
		Declare @VehicleTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Vehicle')  
		Declare @FridgeTypeID int=(select Top 1 LookupID from Lookup where Class='ODODescType' and Value='Fridge') 

		;WITH cte AS    
		( SELECT fh.*,    
			LAG(fh.CloseReadingNum) OVER (PARTITION BY fh.ODODescriptionID ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,    
			od.Description as ODODescription,    
			ROW_NUMBER() OVER (PARTITION BY fh.FleetID,fh.ODODescriptionID ORDER BY fh.ReadingDate desc,fh.CloseReadingNum desc) AS rn    
			FROM FleetODOAndHours fh    
			join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID    
			where od.ODODescTypeID=@VehicleTypeID  and fh.FleetID=@FleetID
		)
		SELECT FleetID,ODODescriptionID,CloseReadingNum,ReadingDate,ODODescription,PreviousReading,CloseReadingNum-isnull(PreviousReading,CloseReadingNum) LatestDistance  
		into #LastODOKms FROM cte    
		WHERE rn =1

		;WITH cte AS    
		(    
			SELECT fh.*,    
			LAG(fh.CloseReadingNum) OVER (PARTITION BY fh.ODODescriptionID ORDER BY fh.ReadingDate asc,fh.CloseReadingNum asc) as PreviousReading,    
			od.Description as ODODescription,    
			ROW_NUMBER() OVER (PARTITION BY fh.FleetID,fh.ODODescriptionID ORDER BY fh.ReadingDate desc,fh.CloseReadingNum DESC) AS rn    
			FROM FleetODOAndHours fh    
			join ODODescription od on fh.ODODescriptionID=od.ODODescriptionID    
			where od.ODODescTypeID=@FridgeTypeID  and fh.FleetID=@FleetID 
		)    
		SELECT * into #LastODOHrs
		FROM cte    
		WHERE rn = 1

		select ODODescriptionID,FleetServiceTypeID,MAX(ServiceDate) ServiceDate into #MaxServiceDate from FleetServiceDetails
		where FleetID=@FleetID
		group by ODODescriptionID,FleetServiceTypeID

		select srv.FleetServiceID,srv.FleetID,srv.FleetServiceTypeID,st.Value FleetServiceTypeName,
		srv.ServiceDate,srv.ServiceAt,srv.ODODescriptionID,od.Description ODODescriptionName,
		ods.Value StatusName,isnull(ods.Colour,'#000000') StatusColor,
		iif(ods.Value='Active',
			iif(st.Value='Service' and srv.ServiceDate=sd.ServiceDate,
				((isnull(srv.ServiceAt,0)+isnull(fd.ServiceInterval,0))-ld.CloseReadingNum),
					iif(st.Value='Brake Service' and srv.ServiceDate=sd.ServiceDate,
					((isnull(srv.ServiceAt,0)+isnull(fd.BrakesServInterval,0))-ld.CloseReadingNum),
							iif(st.Value='Fridge Service' and srv.ServiceDate=sd.ServiceDate,
							((isnull(srv.ServiceAt,0)+isnull(fd.FridgeServiceInterval,0))-lh.CloseReadingNum),
							null)
						)
				),
		null) KMSunitNextServiceDue into #FleetServices 
		from FleetServiceDetails srv
		join FleetDetails fd on srv.FleetID=fd.fleetID
		join #MaxServiceDate sd on srv.ODODescriptionID=sd.ODODescriptionID and srv.FleetServiceTypeID=sd.FleetServiceTypeID
		left join #LastODOKms ld on srv.fleetID=ld.FleetID and srv.ODODescriptionID=ld.ODODescriptionID    
		left join #LastODOHrs lh on srv.fleetID=lh.FleetID and srv.ODODescriptionID=lh.ODODescriptionID    
		left join Lookup st on srv.FleetServiceTypeID=st.LookupID
		left join ODODescription od on srv.ODODescriptionID=od.ODODescriptionID
		left join Lookup ods on od.ODODescStatusID=ods.LookupID
		where srv.FleetID=@FleetID

		Declare @Count int=0;
		select @Count=COUNT(FleetServiceID) from #FleetServices

		select @Count [RowCount],* from #FleetServices
		order by ServiceDate desc
			OFFSET     @Start ROWS       -- skip 10 rows
		FETCH NEXT @Length ROWS ONLY
	End
GO