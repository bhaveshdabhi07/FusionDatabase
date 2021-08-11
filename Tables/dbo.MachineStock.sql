CREATE TABLE [dbo].[MachineStock] (
  [LineID] [bigint] IDENTITY,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](500) NULL,
  [StockDescription] [varchar](8000) NULL,
  [Qty] [float] NULL,
  [Comments] [nvarchar](max) NULL,
  [PriceCategoryID] [int] NULL,
  [ContainerID] [int] NULL,
  [MachineID] [int] NULL,
  CONSTRAINT [PK_MachineStock] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO