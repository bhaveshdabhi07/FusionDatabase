CREATE TABLE [dbo].[ListSearch] (
  [SearchID] [int] IDENTITY,
  [ForUserID] [int] NULL,
  [SearchPage] [nvarchar](4000) NULL,
  [SearchString] [nvarchar](4000) NULL,
  CONSTRAINT [PK_UserSearch] PRIMARY KEY CLUSTERED ([SearchID])
)
ON [PRIMARY]
GO