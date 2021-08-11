SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_App_Member_Details] (@productmemberid INT)
AS


/***************************************************************************
Created by        :     Johan The Legend Beukes
Created date      :     2018/03/01
Last modified by  :     
Last modified     :     

***************************************************************************/

--DECLARE @productmemberid INT

--SET @productmemberid = 'BI-6000-0138-9980'


SELECT 
ISNULL(GM.FirstName, '') + ' ' + ISNULL(GM.Surname, '') AS [Member Name]
,ISNULL(GM.Telephone, '') as [Telephone]
,ISNULL(GM.Cell, '') as [Cell]
,ISNULL(PM.MembershipNo, '') AS [Member-_ID]
,ISNULL(GM.Email, '') AS [Email Address]
FROM            
ProductMember AS PM 
LEFT JOIN dbo.Product AS P ON P.ProductDetailID = PM.ProductDetailID
LEFT JOIN dbo.GroupMembership AS GM ON GM.MembershipID = PM.MemberID 
WHERE PM.ProductMemberID = @productmemberid AND ISNULL(PM.ProductMemberID,0) <> 0
GO