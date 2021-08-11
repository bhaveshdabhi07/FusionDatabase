SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_ContactMatrix](@EntityContactID as int)
AS
Declare @set as varchar(max),
@query  AS NVARCHAR(MAX);

SET @set= (STUFF((SELECT distinct ',' + '['+ CAST(l.Value AS VARCHAR(max))+']'
         FROM Lookup  l  where Class = 'matrixcolumns' 
            FOR XML PATH('') , TYPE 
             ).value('.', 'NVARCHAR(MAX)'),1,1,''))
set @query = 'Select * from (Select mg.MatrixGroupID,mg.[Group],mg.[Rank],mi.MatrixItemID,mi.Item,mi.Rate, 
(Case
when ms.Lookupid is null then
0
else
1	
end) as result, 
mi.Value,
mi.Rank as ItemRank from 
(select l.Value,l.LookupID,mi.MatrixGroupID,mi.MatrixItemID,mi.Item,mi.Rate,mi.[Rank] from Lookup l 
cross join MatrixItem mi where class=''matrixcolumns'') mi
left join MatrixGroup mg
on mi.MatrixGroupID = mg.MatrixGroupID
left join (select * from MatrixSelectContact where EntityContactID='+CONVERT(VARCHAR(MAX), @EntityContactID)+') ms on 
mi.MatrixItemID = ms.MatrixItemID and ms.lookupid = mi.LookupID) x
pivot 
(
   max(result)
   for value in ('+@set+')
) p'

execute(@query)
GO