SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_USAGE_CONSOLIDATED_REPORT]    
(    
@FromDate datetime null,    
@ToDate datetime null,    
@SiteID INT NULL    
)    
AS    
BEGIN    
select sd.*,@FromDate FromDate,@ToDate ToDate,COALESCE(st.ActualReading, 0) as ActualReadingAverage,COALESCE(st.Usage, 0) as UsageAverage,
st.Date from (select sd.SiteID,sd.SiteName,st.LineID,sl.LineName,st.TankID,st.Name TankName,
COALESCE(sst.Min, 0) as Min,COALESCE(sst.Max, 0) as Max, ISNULL(sst.UsageMin,0) as UsageMin, ISNULL(sst.UsageMax,0) as UsageMax,
(select top 1 ISNULL(ActualReading,0) from TankActualReadingUsage where SiteID = sd.SiteID AND TankID = st.TankID order by UpdatedDate desc)
as ActualReading
from SiteDetails sd    
join Tank st on sd.SiteID =st.SiteID    
join SiteLine sl on st.LineID=sl.LineID and st.SiteID=sl.SiteID    
left join SiteTank sst on st.TankID=sst.TankID and st.SiteID=sd.SiteID    
where sd.SiteID=@SiteID) sd    
left join (select TankID,avg(isnull(ActualReading,0)) ActualReading,avg(isnull(Usage,0)) Usage,Max(UpdatedDate) Date from TankActualReadingUsage    
where SiteID=@SiteID and    
Cast(UpdatedDate as date) >= @FromDate and Cast(UpdatedDate as date) <=@ToDate    
Group by TankID) st    
on sd.TankID=st.TankID    
End 
GO