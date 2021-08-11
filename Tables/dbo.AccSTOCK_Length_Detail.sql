CREATE TABLE [dbo].[AccSTOCK_Length_Detail] (
  [LineID] [bigint] IDENTITY,
  [DocID] [bigint] NULL,
  [StockID] [int] NULL,
  [Length] [float] NULL,
  [ContainerID] [int] NULL,
  [IsOutput] [bit] NULL,
  CONSTRAINT [PK_AccSTOCK_Length_Detail] PRIMARY KEY CLUSTERED ([LineID])
)
ON [PRIMARY]
GO