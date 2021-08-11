CREATE TABLE [dbo].[__DebtorVariances] (
  [DocID] [int] NULL,
  [DocType] [varchar](max) NULL,
  [DebAgeVal] [money] NULL,
  [GLVal] [money] NULL,
  [Variance] [money] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO