SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_SAVE_DAMAGED_COMMENTS]
@ID as INT,
@Comments as NVARCHAR(MAX)
AS
/***************************************************************************
Created by        :     Bhavesh Dabhi
Created date      :     2020-03-12
Last modified by  :     
Last modified     :     
Comments          :     

***************************************************************************/
BEGIN
	update Hume_ExpiredDamaged
	set Comment = @Comments
	where ExpiredDamageID = @ID
END
GO