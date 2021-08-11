SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SITE_NOTE_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@SiteID AS INT
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/11/25
--Modified by : MUBIN SAIYED
--Last modified :2020/12/09
--Comments    : 
Declare @Count int=0
select @Count=COUNT(sn.SiteNoteID) from SiteNote sn 
join Tank t on sn.TankID=t.TankID
where t.SiteID= @SiteID

select @Count AS 'RowCount',sn.SiteNoteID,sn.DateAdded,u.FirstName+' '+u.Surname CreatedByName,li.Value+'-'+sl.LineName LineName,t.Name Tank,sn.Header,sn.Description from SiteNote sn 
join Tank t on sn.TankID=t.TankID
left join SiteLine sl on t.LineID=sl.LineID and sn.SiteID=sl.SiteID
left join Lookup li on t.LineID=li.LookupID
left join SiteDetails sd on t.SiteID=sd.SiteID
left join Users u on sn.CreatedBy=u.UserID
where t.SiteID= @SiteID
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
            THEN sn.DateAdded END ASC,
      CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
            THEN sn.DateAdded END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
            THEN u.FirstName+' '+u.Surname END ASC,
      CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
            THEN u.FirstName+' '+u.Surname END DESC,
			CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
            THEN li.Value+'-'+sl.LineName END ASC,
      CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
            THEN li.Value+'-'+sl.LineName END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
            THEN t.Name END ASC,
      CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
            THEN t.Name END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
            THEN sn.Header END ASC,
      CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
            THEN sn.Header END DESC,
		CASE WHEN @SortBy = 0 
            THEN sd.LastDateRecorded END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
END
GO