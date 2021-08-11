CREATE TABLE [dbo].[__DebtorAgeing] (
  [DocID] [bigint] NULL,
  [DocType] [varchar](max) NULL,
  [EntityID] [bigint] NULL,
  [TotalIncl] [money] NULL,
  [ROE] [int] NULL,
  [Currency] [varchar](max) NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO