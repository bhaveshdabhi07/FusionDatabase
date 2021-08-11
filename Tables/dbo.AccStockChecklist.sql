CREATE TABLE [dbo].[AccStockChecklist] (
  [StockChecklistID] [bigint] IDENTITY,
  [CheckSkipped] [bit] NULL,
  [IsCritical] [bit] NULL,
  [ManufQCID] [bigint] NULL,
  [StockQCID] [bigint] NULL,
  [StockControlID] [bigint] NULL,
  [QCPass] [bit] NULL,
  [QCFail] [bit] NULL,
  [CreatedByUserID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [CapturedResult] [varchar](500) NULL,
  CONSTRAINT [PK_AccStockChecklist] PRIMARY KEY CLUSTERED ([StockChecklistID])
)
ON [PRIMARY]
GO