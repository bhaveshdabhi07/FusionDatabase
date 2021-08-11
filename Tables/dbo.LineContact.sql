CREATE TABLE [dbo].[LineContact] (
  [LineContactID] [int] IDENTITY,
  [SiteLineID] [int] NULL,
  [ContactID] [int] NULL,
  [IsUsageChart] [bit] NULL,
  [IsMinMaxChart] [bit] NULL,
  CONSTRAINT [PK_LineContact] PRIMARY KEY CLUSTERED ([LineContactID])
)
ON [PRIMARY]
GO