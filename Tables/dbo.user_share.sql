CREATE TABLE [dbo].[user_share] (
  [ID] [int] IDENTITY,
  [SecondaryUserID] [int] NULL,
  [userID] [int] NULL,
  CONSTRAINT [PK_user_share] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO