SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO



CREATE PROCEDURE [dbo].[SP_SITE_TANK_LIST](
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
--Modified by : MUBIN SAIYED
--Last modified : 2020/10/08
--Comments    :  Changes done for LineName display

Declare @Count int=0

select @Count=COUNT(tk.TankID) from Tank tk
where tk.SiteID=@SiteID

select @Count AS 'RowCount',st.SiteTankID,st.TankID,sl.LookupID LineID,ssl.LineName Line,tk.Name Tank,st.Min,st.Max,st.UsageMin,st.UsageMax
 from Tank tk
 join SiteTank st on tk.TankID=st.TankID
  left join (select LookupID,Value from Lookup where Class='SiteLine') sl
 on tk.LineID = sl.LookupID
 left join (select * from SiteLine where SiteID=@SiteID) ssl
 on sl.LookupID = ssl.LineID
 where tk.SiteID=@SiteID
order by st.SiteTankID
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY
End
GO