CREATE TABLE [dbo].[UserClientMapping] (
  [UserClientMappingID] [int] IDENTITY,
  [ClientID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_UserClientMapping] PRIMARY KEY CLUSTERED ([UserClientMappingID])
)
ON [PRIMARY]
GO