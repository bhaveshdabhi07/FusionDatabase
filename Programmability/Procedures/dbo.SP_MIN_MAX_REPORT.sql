SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE Procedure [dbo].[SP_MIN_MAX_REPORT]
(
@FromDate datetime null,
@ToDate datetime null,
@SiteID INT NULL,
@LineID INT NULL,
@TankID INT NULL
)
AS
BEGIN
Declare @SiteTank Table 
	(
		SiteID int null,
		LineID int null,
		TankID int null,
		Min float null,
		Max float null
	)

	Insert into @SiteTank
	select t.SiteID,t.LineID,t.TankID,isnull(st.Min,0),isnull(st.Max,0) from tank t 
	left join SiteTank st on st.TankID=t.TankID
	where t.SiteID=@SiteID and 
	(@TankID is null or t.TankID=@TankID)  
	
	select twd.SiteName as [Site],twd.Line Line,twd.Tank Tank,isnull(td.Count,0) Count,twd.Min,twd.Max,isnull(td.UsageAverage,0) UsageAverage,isnull(td.ActualReadingAverage,0) ActualReadingAverage from 
	(select wd.*,sd.SiteName,ssl.LineName Line,st.Name Tank from @SiteTank wd
	left join (select * from SiteDetails where SiteID=@SiteID) sd on sd.SiteID = wd.SiteID
	left join (select LookupID,Value from Lookup where Class='SiteLine') sl on sl.LookupID = wd.LineID
	left join (select * from SiteLine where SiteID=@SiteID) ssl on sl.LookupID = ssl.LineID
	left join Tank st on st.TankID = wd.TankID
	) twd
	left join (select Count(sd.SiteID) Count,sd.SiteID,sd.SiteName as [Site],sl.LineID,t.TankID,avg(aru.Usage) UsageAverage,avg(aru.ActualReading) ActualReadingAverage
	from SiteDetails sd left join SiteLine sl on sd.SiteID=sl.SiteID
	join Tank t on sl.SiteID = t.SiteID and  sl.LineID=t.LineID
	left join SiteTank st on t.TankID=st.TankID 
	left join TankActualReadingUsage aru on sd.SiteID=aru.SiteID and t.TankID=aru.TankID
	where sd.SiteID = @SiteID and 
	(@LineID is null or sl.LineID=@LineID) and 
	(@TankID is null or t.TankID=@TankID) and 
	Cast(aru.UpdatedDate as date) >= @FromDate and Cast(aru.UpdatedDate as date) <=@ToDate
	group by sd.SiteID,sd.SiteName,sl.LineID,t.TankID) td
	on twd.SiteID=td.SiteID and twd.LineID=td.LineID and twd.TankID=td.TankID
	order by twd.Line,twd.Tank
END
GO