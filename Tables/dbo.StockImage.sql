CREATE TABLE [dbo].[StockImage] (
  [SockImageID] [int] IDENTITY,
  [STockDesc] [varchar](850) NULL,
  [ProjectID] [int] NULL,
  [LineID] [int] NULL,
  CONSTRAINT [PK_StockImage] PRIMARY KEY CLUSTERED ([SockImageID])
)
ON [PRIMARY]
GO