CREATE TABLE [dbo].[AccMANUFACTURE_PROCESS_LOG] (
  [StockManufTypeLogID] [bigint] IDENTITY,
  [StockManufTypeID] [bigint] NULL,
  [LogDate] [datetime] NULL,
  [LogStatus] [varchar](100) NULL,
  [UserID] [int] NULL,
  [JobToken] [varchar](50) NULL,
  CONSTRAINT [PK_AccMANUFACTURE_PROCESS_LOG] PRIMARY KEY CLUSTERED ([StockManufTypeLogID])
)
ON [PRIMARY]
GO