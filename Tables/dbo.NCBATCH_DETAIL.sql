CREATE TABLE [dbo].[NCBATCH_DETAIL] (
  [BatchDetailID] [int] NOT NULL,
  [NameOfCC] [char](10) NULL,
  [CCNo] [varchar](50) NULL,
  [EntityID] [int] NULL,
  [ExpMonth] [int] NULL,
  [ExpYear] [int] NULL,
  [CardType] [int] NULL,
  [IsCreditCard] [int] NULL,
  [StatementRef] [varchar](50) NULL,
  [EntityContactID] [int] NULL,
  [BatchID] [int] NULL,
  [AccNo] [varchar](50) NULL,
  [AccRef] [varchar](22) NULL,
  [AccName] [varchar](50) NULL,
  [BankName] [varchar](50) NULL,
  [AccType] [int] NULL,
  [BranchCode] [int] NULL,
  [ContrarAmt] [money] NULL,
  [BatchAmt] [money] NULL,
  [DocId] [int] NULL,
  [Extra1] [varchar](50) NULL,
  [Extra2] [varchar](50) NULL,
  [Extra3] [varchar](50) NULL,
  [Email] [varchar](50) NULL
)
ON [PRIMARY]
GO