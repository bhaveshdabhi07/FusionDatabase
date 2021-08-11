SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
--select * from [EmailServiceNotification]


CREATE Procedure [dbo].[SP_EmailServiceNotification]

@Subject Varchar(500)
,@Message varchar(max)
,@ToEmail nvarchar(max)
,@FromEmail nvarchar(1000)=null
,@Source Varchar(1000)=null
,@SourceID bigint =null
,@BCC nvarchar(max)
,@Attachments nvarchar(max)
as
Begin
SET NOCOUNT ON 
insert into [EmailServiceNotification]
(
IsEmail
,[Subject]
,[Message]
,ToEmail
,FromEmail
,Source
,SourceID
,BCC
,Attachments
)
Values
(
1
,@Subject 
,@Message 
,@ToEmail 
,@FromEmail 
,@Source 
,@SourceID  
,@BCC
,@Attachments
)
End
GO