CREATE TABLE [dbo].[DivisionLabelCaption] (
  [DivisionLabelCaptionID] [int] IDENTITY NOT FOR REPLICATION,
  [Class] [varchar](50) NULL,
  [DivID] [int] NULL,
  [BusCat] [varchar](50) NULL,
  [ABC] [varchar](50) NULL,
  [Type] [varchar](50) NULL,
  [Category] [varchar](50) NULL,
  [Group] [varchar](50) NULL,
  [AccountType] [varchar](50) NULL,
  [SalesCons] [varchar](50) NULL,
  [StockContainer] [varchar](50) NULL,
  CONSTRAINT [PK_LabelCaption] PRIMARY KEY CLUSTERED ([DivisionLabelCaptionID])
)
ON [PRIMARY]
GO