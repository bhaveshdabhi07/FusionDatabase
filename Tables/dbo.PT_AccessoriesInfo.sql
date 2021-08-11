CREATE TABLE [dbo].[PT_AccessoriesInfo] (
  [AccessoriesID] [int] IDENTITY,
  [Item] [varchar](500) NULL,
  [Sales] [float] NULL,
  [Highs] [varchar](5000) NULL,
  [Lows] [varchar](5000) NULL,
  CONSTRAINT [PK_PT_AccessoriesInfo] PRIMARY KEY CLUSTERED ([AccessoriesID])
)
ON [PRIMARY]
GO