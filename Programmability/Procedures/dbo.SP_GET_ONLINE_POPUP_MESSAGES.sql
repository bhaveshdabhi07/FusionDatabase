SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_ONLINE_POPUP_MESSAGES]
(
@Module varchar(100),
@Page varchar(100)
)
AS
select 
MessageID,
Module,
Page,
Message,
Label,
Description
from OnlinePopupMessages
where Module = @Module AND Page = @Page
GO