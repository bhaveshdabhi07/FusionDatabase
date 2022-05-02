SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SITE_READING_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@SiteID AS INT
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/12/09
--Modified by : MUBIN SAIYED
--Last modified : 2020/12/10
--Comments    : 
Declare @Count int=0
select @Count=COUNT(tr.TankActualReadingUsageID) from TankActualReadingUsage tr 
join Tank t on tr.TankID=t.TankID and tr.SiteID=t.SiteID
where t.SiteID= @SiteID

select @Count AS 'RowCount',
tr.TankActualReadingUsageID,
tr.UpdatedDate,
tr.SiteID,
tr.TankID,
t.LineID,
lk.Value+'-'+sl.LineName Line,
t.Name Tank,
isnull(tr.Usage,0) Usage,
isnull(tr.ActualReading,0) ActualReading
from TankActualReadingUsage tr 
join Tank t on tr.TankID=t.TankID and tr.SiteID=t.SiteID
left join Lookup lk on t.LineID=lk.LookupID
left join Siteline sl on t.LineID=sl.LineID and sl.SiteID=tr.SiteID
left join SiteDetails sd on t.SiteID=sd.SiteID
where t.SiteID= @SiteID
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN tr.UpdatedDate END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN tr.UpdatedDate END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN lk.Value+'-'+t.Name END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN lk.Value+'-'+t.Name END DESC,
	   CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN t.Name END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN t.Name END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN tr.Usage END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN tr.Usage END DESC,
			CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN tr.ActualReading END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN tr.ActualReading END DESC,
		CASE WHEN @SortBy = 0 
            THEN sd.LastDateRecorded END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO