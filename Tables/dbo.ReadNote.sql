CREATE TABLE [dbo].[ReadNote] (
  [ID] [int] IDENTITY,
  [NoticeID] [int] NOT NULL,
  [UserID] [int] NOT NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO