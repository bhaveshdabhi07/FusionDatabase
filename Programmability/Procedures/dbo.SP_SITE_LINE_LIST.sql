SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_SITE_LINE_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@SiteID as int
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2020/08/27
--Modified by : 
--Last modified :
--Comments    : 

Declare @Count int=0

select @Count=COUNT(sl.SiteLineID) from SiteLine sl
where sl.SiteID=@SiteID

select @Count AS 'RowCount',sl.SiteLineID,sl.LineName,slk.Value Line,ec.FirstName+' '+ec.Surname Contact,
lc.ContactID,lc.LineContactID,ec.Email,lc.IsUsageChart,lc.IsMinMaxChart
 from SiteLine sl
 left join (select LookupID,Value from Lookup where Class='SiteLine') slk
 on sl.LineID = slk.LookupID
 left join LineContact lc
 on sl.SiteLineID = lc.SiteLineID
 left join EntityContact ec
 on lc.ContactID=ec.EntityContactID
 where sl.SiteID=@SiteID
order by sl.SiteLineID
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO