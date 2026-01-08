CREATE TABLE [dbo].[RateCardAmount] (
  [RateCardAmountID] [int] IDENTITY,
  [RateCardID] [int] NOT NULL,
  [ModuleID] [int] NOT NULL,
  [RateAmount] [float] NOT NULL,
  [ConsultantID] [int] NOT NULL,
  [ProjectID] [int] NOT NULL,
  [IsCostToCompany] [bit] NULL,
  [IsFixedMonthlyRate] [bit] NULL,
  [IsFixedClientRate] [bit] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [Instance] [bigint] NULL,
  [IsCostPlusMarkup] [bit] NULL,
  [IsCostPlusValue] [bit] NULL,
  [IsFixedDailyRate] [bit] NULL,
  [IsFixedWeeklyRate] [bit] NULL,
  [ModifiedBy] [int] NULL,
  [ModifiedDate] [datetime] NULL,
  CONSTRAINT [PK_RateCardAmount] PRIMARY KEY CLUSTERED ([RateCardAmountID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_ConsultantID]
  ON [dbo].[RateCardAmount] ([ConsultantID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_IsCost]
  ON [dbo].[RateCardAmount] ([IsCostToCompany])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_IsFixed]
  ON [dbo].[RateCardAmount] ([IsFixedMonthlyRate])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_ModuleID]
  ON [dbo].[RateCardAmount] ([ModuleID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_ProjectID]
  ON [dbo].[RateCardAmount] ([ProjectID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_ValidFrom]
  ON [dbo].[RateCardAmount] ([ValidFrom])
  ON [PRIMARY]
GO

CREATE INDEX [IX_RateCardAmount_ValidTo]
  ON [dbo].[RateCardAmount] ([ValidTo])
  ON [PRIMARY]
GO