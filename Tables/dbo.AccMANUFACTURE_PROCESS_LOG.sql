CREATE TABLE [dbo].[AccMANUFACTURE_PROCESS_LOG] (
  [StockManufTypeLogID] [bigint] IDENTITY,
  [StockManufTypeID] [bigint] NULL,
  [LogDate] [datetime] NULL,
  [LogStatus] [varchar](100) NULL,
  [UserID] [int] NULL,
  [JobToken] [varchar](50) NULL,
  [TypeID] [int] NULL,
  [Reason] [nvarchar](max) NULL,
  [ManufType] [int] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_PROCESS_LOG] PRIMARY KEY CLUSTERED ([StockManufTypeLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO