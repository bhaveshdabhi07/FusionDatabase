SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO




CREATE PROCEDURE [dbo].[SP_GetStaffReviewSummary]
    @StaffID int,
    @ReviewID int,
	@ReviewerID int
AS   
/***************************************************************************
Created by        :     
Created date      :     
Last modified by  :     Bhavesh Dabhi
Last modified     :     2020/08/25
Note			  :	    Added the rating if weight is hidden

***************************************************************************/
BEGIN
Declare @cols as varchar(1000),
@sumcols as varchar(1000),
@HideWeight as bit,
@ShowRatingText as bit,
@query  AS NVARCHAR(MAX);

set @HideWeight = (CASE WHEN (select TOP 1 SettingValue from SystemSetting where SettingName = 'HIDE_WEIGHT_COLUMN') = 'TRUE' THEN 1 ELSE 0 END)
set @ShowRatingText = (CASE WHEN (select TOP 1 SettingValue from SystemSetting where SettingName = 'SHOW_RATING_TAXTBOX') = 'TRUE' THEN 1 ELSE 0 END)

SET @cols= (STUFF((SELECT distinct ',' + '['+ CAST(l.Value AS VARCHAR(max))+']' FROM [ReviewComments] p1 join LinkLookup l on ReviewAreaID = l.LinkLookupID  and l.LinkedTo =  @ReviewID
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,''))

SET @sumcols= (STUFF((SELECT distinct ',' + 'SUM(['+ CAST(l.Value AS VARCHAR(max))+']) AS [' + CAST(l.Value AS VARCHAR(max)) + ']' FROM [ReviewComments] p1 join LinkLookup l on ReviewAreaID = l.LinkLookupID  and l.LinkedTo =  @ReviewID
            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,''))

set @query = 
'SELECT 
	ReviewerID ,
	ReviewerName as [Reviewer Name] ,
	'+@sumcols+ ',
	SUM(ISNULL(Weight,0)) as [Reviewer Weight],
	''0'' as Average,
	Status,
	Comments,
	'''' as [View]
FROM (SELECT '+(CASE WHEN @HideWeight = 1 AND @ShowRatingText = 1 THEN 'SUM(Convert(decimal(2),ISNULL(res.Rate,''0'')))' ELSE 'SUM(rr.Weight)' END)+' as Weight, 
l.Value  as AreaName,rc.ReviewerID,SUM(Convert(decimal(2),ISNULL(res.Rate,''0''))) as Rate,SUM(rc.score) as score, s.firstname+'' ''+s.surname  as ReviewerName,rs.Status,rs.Comments
FROM ReviewComments rc join staff s on rc.ReviewerID =  s.StaffID 
LEFT JOIN ReviewReviewer rr on rr.ReviewID = '+ CONVERT(VARCHAR(10), @ReviewID) +' AND rr.StaffID = '+ CONVERT(VARCHAR(10), @StaffID) +' AND rr.ReviewerID = rc.ReviewerID
left join (select * from ReviewScore where ReviewID = '+ CONVERT(VARCHAR(10), @ReviewID) +') res on rc.RatingID = res.ReviewScoreID
join LinkLookup l on rc.ReviewAreaID = l.LinkLookupID 
join ReviewStatus rs on rc.ReviewerID = rs.ReviewerID 
and rs.staffid=rc.StaffID
where rc.StaffID= '+ CONVERT(VARCHAR(10), @StaffID) +' and l.LinkedTo = '+ CONVERT(VARCHAR(10), @ReviewID) +'
group by l.Value,rc.ReviewerID, s.firstname,s.surname,rs.Status,rs.Comments) AS ReviewData
PIVOT('+ (CASE WHEN @HideWeight = 1 AND @ShowRatingText = 1 THEN 'SUM(Rate)' ELSE 'SUM(score)' END) + ' FOR AreaName IN ('+@cols+ ')) as A 
GROUP BY ReviewerID,ReviewerName,Status,Comments
order by ReviewerName'

execute(@query)
END
GO