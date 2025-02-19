CREATE TABLE [dbo].[DEBTOR_DETAIL_ADDITIONAL] (
  [AdditionalID] [bigint] IDENTITY,
  [LineID] [bigint] NOT NULL,
  [OverwriteLength] [float] NULL,
  [OverwriteHeight] [float] NULL,
  [OverwriteWidth] [float] NULL,
  [OverwriteWeight] [float] NULL,
  CONSTRAINT [PK_DEBTOR_DETAIL_ADDNL] PRIMARY KEY CLUSTERED ([AdditionalID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[DEBTOR_DETAIL_ADDITIONAL]
  ADD CONSTRAINT [FK_DEBTOR_DETAIL_ADDNL_LINEID] FOREIGN KEY ([LineID]) REFERENCES [dbo].[DEBTOR_DETAIL] ([LineID])
GO