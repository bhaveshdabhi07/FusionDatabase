SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE procedure [dbo].[SP_App_Member_Login] (@membernum VARCHAR(500) , @password VARCHAR(1000))
AS


/***************************************************************************
Created by        :     Johan The Legend Beukes
Created date      :     2018/03/01
Last modified by  :     
Last modified     :     

***************************************************************************/

--DECLARE @membernum VARCHAR(500)
--DECLARE @password VARCHAR(1000)

--SET @membernum = 'BI-6000-0138-9980'
--SET @password = 'password'

UPDATE ProductMember SET AppPassword = @password WHERE MembershipNo = @membernum AND AppPassword IS NULL

SELECT
ISNULL(ProductMemberID,0)
FROM ProductMember PM
WHERE PM.MembershipNo = @membernum AND PM.AppPassword = @password
GO