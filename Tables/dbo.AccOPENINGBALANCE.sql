CREATE TABLE [dbo].[AccOPENINGBALANCE] (
  [Entityid] [int] NOT NULL,
  [DateCreated] [datetime] NULL,
  [AmtCurrent] [money] NULL,
  [Amt30] [money] NULL,
  [Amt60] [money] NULL,
  [Amt90] [money] NULL,
  [Amt120] [money] NULL,
  [UseEC] [bit] NULL,
  [Currency] [varchar](50) NULL,
  [DivisionID] [int] NULL,
  [ROE] [float] NULL,
  [AccPeriodID] [int] NULL
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[AccOPENINGBALANCE]
  ADD CONSTRAINT [FK_ACCOPENINGBALANCE_AccPeriodID] FOREIGN KEY ([AccPeriodID]) REFERENCES [dbo].[AccAccountingPeriod] ([AccPeriodID])
GO