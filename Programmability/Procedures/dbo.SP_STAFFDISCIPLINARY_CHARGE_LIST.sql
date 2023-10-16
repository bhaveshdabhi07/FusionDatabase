SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_STAFFDISCIPLINARY_CHARGE_LIST](
@Start AS INT,
@Length AS INT,
@SortBy as int ,
@SortOrder as Nvarchar(max),
@StaffDisciplinaryID as varchar(max),
@StaffDisciplinaryChargeIDs as Nvarchar(max)
)
AS 
Begin
--Created by : MUBIN SAIYED
--Created date : 2023/05/10
--Modified by : MUBIN SAIYED
--Last modified :2023/05/13
--Comments    : 
Declare @Count int=0

select @Count=COUNT(dc.StaffDisciplinaryChargeID) from StaffDisciplinaryCharge dc
where dc.StaffDisciplinaryID=@StaffDisciplinaryID

select @Count AS 'RowCount',dc.StaffDisciplinaryChargeID,dc.StaffDisciplinaryID,cd.Value CategoryDescriptionName,
ofc.Value OffenceName,ofd.Value OffenceDescriptionName,fof.Value FirstOffenceName,
sof.Value SecondOffenceName,tof.Value ThirdOffenceName,foof.Value FourthOffenceName
from StaffDisciplinaryCharge dc
left join Lookup cd on dc.CategoryDescriptionID=cd.LookupID
left join LinkLookup ofc on dc.OffenceID=ofc.LinkLookupID
left join LinkLookup ofd on dc.OffenceDescriptionID=ofd.LinkLookupID
left join Lookup fof on dc.FirstOffenceID=fof.LookupID
left join Lookup sof on dc.SecondOffenceID=sof.LookupID
left join Lookup tof on dc.ThirdOffenceID=tof.LookupID
left join Lookup foof on dc.FourthOffenceID=foof.LookupID
where (@StaffDisciplinaryID is null or dc.StaffDisciplinaryID=@StaffDisciplinaryID)
and (@StaffDisciplinaryChargeIDs = '' or  CharIndex( ',' + convert(varchar,dc.StaffDisciplinaryChargeID) +',' ,  ',' + @StaffDisciplinaryChargeIDs + ',') > 0)
order by
CASE WHEN @SortBy = 1 AND @SortOrder = 'ASC'
     THEN cd.Value END ASC,
CASE WHEN @SortBy = 1 AND @SortOrder = 'DESC'
     THEN cd.Value END DESC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'ASC'
     THEN ofc.Value END ASC,
CASE WHEN @SortBy = 2 AND @SortOrder = 'DESC'
     THEN ofc.Value END DESC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'ASC'
     THEN ofd.Value END ASC,
CASE WHEN @SortBy = 3 AND @SortOrder = 'DESC'
     THEN ofd.Value END DESC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'ASC'
     THEN fof.Value END ASC,
CASE WHEN @SortBy = 4 AND @SortOrder = 'DESC'
     THEN fof.Value END DESC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'ASC'
     THEN sof.Value END ASC,
CASE WHEN @SortBy = 5 AND @SortOrder = 'DESC'
     THEN sof.Value END DESC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'ASC'
     THEN tof.Value END ASC,
CASE WHEN @SortBy = 6 AND @SortOrder = 'DESC'
     THEN tof.Value END DESC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'ASC'
     THEN foof.Value END ASC,
CASE WHEN @SortBy = 7 AND @SortOrder = 'DESC'
     THEN foof.Value END DESC,
CASE WHEN @SortBy = 0 
     THEN cd.Value END DESC
OFFSET     @Start ROWS       -- skip 10 rows
FETCH NEXT @Length ROWS ONLY

END
GO