CREATE TABLE [dbo].[RecentSearch] (
  [RecentSearchID] [int] IDENTITY,
  [ForUserID] [int] NULL,
  [SearchPage] [nvarchar](4000) NULL,
  [SearchString] [nvarchar](max) NULL,
  [Date] [datetime] NULL,
  [TempID] [int] NULL,
  CONSTRAINT [PK_RecentSearch] PRIMARY KEY CLUSTERED ([RecentSearchID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO