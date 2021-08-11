CREATE TABLE [dbo].[RecurringActionDays] (
  [RecurringActionDaysID] [bigint] IDENTITY,
  [RecurringActionID] [int] NULL,
  [Monday] [bit] NULL,
  [Tuesday] [bit] NULL,
  [Wednesday] [bit] NULL,
  [Thursday] [bit] NULL,
  [Friday] [bit] NULL,
  [Saturday] [bit] NULL,
  [Sunday] [bit] NULL,
  CONSTRAINT [PK_RecurringActionDays_1] PRIMARY KEY CLUSTERED ([RecurringActionDaysID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[RecurringActionDays]
  ADD CONSTRAINT [FK_RecurringActionDays_RecurringActions] FOREIGN KEY ([RecurringActionID]) REFERENCES [dbo].[RecurringActions] ([RecurringActionID])
GO