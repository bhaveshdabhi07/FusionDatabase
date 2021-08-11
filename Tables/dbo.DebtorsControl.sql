CREATE TABLE [dbo].[DebtorsControl] (
  [DebtorsControlID] [int] IDENTITY,
  [Email] [varchar](50) NULL,
  [InvNum] [varchar](8) NULL,
  [InvType] [int] NULL,
  [InvDate] [datetime] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [JobDescription] [varchar](1000) NULL,
  [Status] [varchar](20) NULL,
  [TotalEx] [money] NULL,
  [TotalInc] [money] NULL,
  [Vat] [money] NULL,
  PRIMARY KEY CLUSTERED ([DebtorsControlID])
)
ON [PRIMARY]
GO