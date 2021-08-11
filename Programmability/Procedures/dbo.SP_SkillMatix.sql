SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_SkillMatix](@StaffIDs VARCHAR(500))
AS
--CREATED BY	: D.D Du plessis
--CREATED DATE	: 11/03/2019
--MODIFIED BY	: D.D Du plessis
--Modified DATE	: 11/03/2019
--

--DECLARE @StaffIDS VARCHAR(500)
--set @StaffIDS = '1'

select l1.Value as Skills, ISNULL(b.FirstName,'') + ' ' + ISNULL(b.Surname,'') as [Staff Name], l2.Value as [Exp Level], l3.Value as Rating
FROM UserSkill a
LEFT JOIN Staff b
	ON a.UserID = b.StaffID
LEFT JOIN Lookup l1
	ON 	l1.LookupID = a.SkillTypeID 
LEFT JOIN Lookup l2
	ON a.ExperienceID = l2.LookupID
LEFT JOIN Lookup l3
	ON a.RatingID = l3.LookupID
WHERE (@StaffIDS = '0' OR CHARINDEX(','+ convert(varchar,b.StaffID) +',',  ','+ @StaffIDS +',')>0)
ORDER BY l1.Value
GO