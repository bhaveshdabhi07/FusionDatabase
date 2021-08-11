CREATE TABLE [dbo].[AccMANUFACTURE_ASSISTANT_LOG] (
  [StockManufAssistID] [bigint] IDENTITY,
  [StockManufTypeID] [bigint] NULL,
  [StaffID] [bigint] NULL,
  [ActiveFrom] [datetime] NULL,
  [ActiveTo] [datetime] NULL,
  CONSTRAINT [PK_AccMANUFACTURE_ASSISTANT_LOG] PRIMARY KEY CLUSTERED ([StockManufAssistID])
)
ON [PRIMARY]
GO