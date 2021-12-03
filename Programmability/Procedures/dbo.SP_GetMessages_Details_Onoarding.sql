SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GetMessages_Details_Onoarding]
(@StaffID int)
as

--Created by		 :      Freddy Schlechter
--Created date       :      2019/05/13 13:30
--Last modified by   :      Freddy Schlechter
--Last modified      :      2019/11/28 19:30
--Comment			 :		Added where clause to exclude Inactive staff from Leave

SELECT 
	S.Firstname + ' ' + S.Surname AS [StaffName],
	S.StaffPicture as StaffPic,
	sop.PositionName AS JobPositions,
	ojd.DepartmentName AS Department
from PreAssessmentStatus ps
join StaffDetails s on ps.StaffID = s.StaffDetailsID
join StaffOnboardPositions sop 
on ps.OnboardPositionID=sop.OnboardPositionID
join OnboardJobDeparment ojd 
on sop.DepartmentID=ojd.OnboardJobDepID
join OnboardSiteManager osm
on ojd.OnboardJobDepID = osm.DepartmentID
where ps.OnboardPositionID is not null
and osm.StaffID=@StaffID

GO