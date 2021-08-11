CREATE TABLE [dbo].[AccountsPayable] (
  [APID] [int] IDENTITY,
  [Email] [varchar](100) NULL,
  [Description] [varchar](1000) NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [DateInvoiced] [datetime] NULL,
  [DueDate] [datetime] NULL,
  [InvNo] [varchar](10) NULL,
  [TotalInc] [money] NULL,
  [TotalEx] [money] NULL,
  [VAT] [money] NULL
)
ON [PRIMARY]
GO