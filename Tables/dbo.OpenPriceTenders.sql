CREATE TABLE [dbo].[OpenPriceTenders] (
  [OPTenderID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [StockCode] [varchar](500) NULL,
  [StockDescription] [varchar](6000) NULL,
  [QtyRequired] [float] NULL,
  [TenderStartDate] [datetime] NULL,
  [TenderEndDate] [datetime] NULL,
  [Notes] [varchar](5000) NULL,
  CONSTRAINT [PK_OpenPriceTenders] PRIMARY KEY CLUSTERED ([OPTenderID])
)
ON [PRIMARY]
GO