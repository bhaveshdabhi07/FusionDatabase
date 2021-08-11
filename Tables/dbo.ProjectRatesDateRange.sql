CREATE TABLE [dbo].[ProjectRatesDateRange] (
  [ProjectRatesDateRangeID] [int] IDENTITY,
  [DateFrom] [datetime] NULL,
  [DateTo] [datetime] NULL,
  [DescriptionSellRateHourly] [varchar](500) NULL,
  [DescriptionSellRateMonthly] [varchar](500) NULL,
  [DescriptionCostRateHourly] [varchar](500) NULL,
  [DescriptionSellRateClient] [varchar](500) NULL,
  [ProjectID] [int] NULL,
  [DescriptionCostMarkup] [varchar](500) NULL,
  [DescriptionCostValue] [varchar](500) NULL,
  [DescriptionSellRateDaily] [varchar](500) NULL,
  [DescriptionSellRateWeekly] [varchar](500) NULL,
  CONSTRAINT [PK__ProjectRatesDate__78EA90A2] PRIMARY KEY CLUSTERED ([ProjectRatesDateRangeID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_ProjectRatesDateRange_ProjectID]
  ON [dbo].[ProjectRatesDateRange] ([ProjectID])
  ON [PRIMARY]
GO