CREATE TABLE [dbo].[TempGL] (
  [DateCompleted] [datetime] NULL,
  [DocID] [int] NULL,
  [DivisionID] [int] NULL,
  [Doc] [varchar](500) NULL,
  [GL] [varchar](500) NULL,
  [Type] [varchar](100) NULL,
  [Description] [varchar](1000) NULL,
  [DR] [money] NULL,
  [CR] [money] NULL,
  [StockID] [int] NULL,
  [Ref] [varchar](500) NULL,
  [JournalID] [int] NULL,
  [ReportCategoryID] [int] NULL,
  [Notes] [varchar](1000) NULL
)
ON [PRIMARY]
GO