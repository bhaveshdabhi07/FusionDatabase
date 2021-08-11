SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_USAGE_REPORT]
(
@FromDate datetime null,
@ToDate datetime null,
@SiteID INT NULL,
@LineID INT NULL,
@TankID INT NULL
)
AS
BEGIN
	Declare @TankWeekDate Table 
	(
		SiteID int null,
		LineID int null,
		TankID int null,
		Date datetime null,
		Min float null,
		Max float null
	)

	Insert into @TankWeekDate
	select @SiteID,@LineID,@TankID,DATEADD(DAY, nbr - 1, @FromDate),st.UsageMin,st.UsageMax
	FROM    ( SELECT    ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr
			  FROM      sys.columns c
			) nbrs
			join SiteTank st on st.TankID=@TankID
	WHERE   nbr - 1 <= DATEDIFF(DAY, @FromDate, @ToDate)

	select twd.Date,twd.SiteName as [Site],twd.Line,twd.Tank,isnull(td.Count,0) Count,ISNULL(twd.Min,0) as Min,ISNULL(twd.Max,0) as Max,isnull(td.UsageAverage,0) UsageAverage,isnull(td.ActualReadingAverage,0) ActualReadingAverage from 
	(select wd.*,sd.SiteName,ssl.LineName Line,st.Name Tank from @TankWeekDate wd
	left join (select * from SiteDetails where SiteID=@SiteID) sd on sd.SiteID = wd.SiteID
	left join (select LookupID,Value from Lookup where Class='SiteLine') sl on sl.LookupID = wd.LineID
	left join (select * from SiteLine where SiteID=@SiteID) ssl on sl.LookupID = ssl.LineID
	left join Tank st on st.TankID = wd.TankID
	) twd
	left join (select Count(sd.SiteID) Count,sd.SiteID,sd.SiteName as [Site],sl.LineID,t.TankID,
	sum(aru.Usage) UsageAverage,sum(aru.ActualReading) ActualReadingAverage,Cast(aru.UpdatedDate as date) UpdatedDate 
	from SiteDetails sd left join SiteLine sl on sd.SiteID=sl.SiteID
	join Tank t on sl.SiteID = t.SiteID and  sl.LineID=t.LineID
	left join SiteTank st on t.TankID=st.TankID 
	left join TankActualReadingUsage aru on sd.SiteID=aru.SiteID and t.TankID=aru.TankID
	where sd.SiteID = @SiteID and sl.LineID=@LineID and t.TankID=@TankID and 
	Cast(aru.UpdatedDate as date) >= @FromDate and Cast(aru.UpdatedDate as date) <=@ToDate
	group by Cast(aru.UpdatedDate as date),sd.SiteID,sd.SiteName,sl.LineID,t.TankID) td
	on twd.SiteID=td.SiteID and twd.LineID=td.LineID and twd.TankID=td.TankID and twd.Date=td.UpdatedDate
	
END
GO