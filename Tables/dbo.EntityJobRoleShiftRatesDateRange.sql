CREATE TABLE [dbo].[EntityJobRoleShiftRatesDateRange] (
  [ID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [Description] [varchar](2000) NULL,
  CONSTRAINT [PK_EntityJobRoleShiftRatesDateRange] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO

ALTER TABLE [dbo].[EntityJobRoleShiftRatesDateRange]
  ADD CONSTRAINT [FK_EntityJobRoleShiftRatesDateRange_Entity] FOREIGN KEY ([EntityID]) REFERENCES [dbo].[Entity] ([EntityID])
GO