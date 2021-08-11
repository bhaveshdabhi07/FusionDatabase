CREATE TABLE [dbo].[Income] (
  [IncomeID] [int] IDENTITY NOT FOR REPLICATION,
  [Month] [datetime] NULL,
  [Description] [varchar](30) NULL,
  [Amount] [money] NULL,
  [PayID] [int] NULL,
  [Notes] [varchar](70) NULL,
  CONSTRAINT [PK_Income] PRIMARY KEY CLUSTERED ([IncomeID])
)
ON [PRIMARY]
GO