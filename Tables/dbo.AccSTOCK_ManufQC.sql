CREATE TABLE [dbo].[AccSTOCK_ManufQC] (
  [QCID] [int] IDENTITY NOT FOR REPLICATION,
  [StockID] [int] NULL,
  [TestName] [varchar](100) NULL,
  [MinVal] [varchar](100) NULL,
  [TypVal] [varchar](100) NULL,
  [MaxVal] [varchar](100) NULL,
  [UOM] [varchar](50) NULL
)
ON [PRIMARY]
GO