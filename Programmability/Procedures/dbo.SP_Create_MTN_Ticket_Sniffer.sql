SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[SP_Create_MTN_Ticket_Sniffer] (@MessageSubject VARCHAR(500), @MessageBody  NVARCHAR(MAX))
AS
/***************************************************************************
Created by        :     Mubin Saiyed
Created date      :     2025/08/07
Last modified by  :     
Last modified     :     

***************************************************************************/


BEGIN

	Insert into Messaging(SendEmail,SendTo,MessageSubject,MessageBody,DateCreated,FromDocType)
	Values (0,'facilities.help.za@mtn.com',@MessageSubject,@MessageBody,SYSDATETIME(),'Ticket')
END
GO