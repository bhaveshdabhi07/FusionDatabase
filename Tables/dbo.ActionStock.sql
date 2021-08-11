CREATE TABLE [dbo].[ActionStock] (
  [LineID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](255) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [Comments] [varchar](8000) NULL,
  [PriceCategoryID] [int] NULL,
  [ContainerID] [int] NOT NULL,
  [ActivityID] [int] NULL,
  CONSTRAINT [PK_ActionStock] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO