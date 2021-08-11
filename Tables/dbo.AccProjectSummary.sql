CREATE TABLE [dbo].[AccProjectSummary] (
  [BillingPeriodID] [int] IDENTITY,
  [TotalOpMargin] [decimal] NULL,
  [ClientID] [int] NULL,
  [TotalContractValue] [decimal] NULL,
  [TotalBilledPeriod] [decimal] NULL,
  [TotalHrs] [decimal] NULL,
  [TotalHrsBilled] [decimal] NULL,
  [TotalEarnedValue] [decimal] NULL,
  [TotalCosts] [decimal] NULL,
  [TotalProfit] [decimal] NULL,
  [PrDate] [datetime] NULL,
  [JobDepartmentID] [int] NULL,
  PRIMARY KEY CLUSTERED ([BillingPeriodID])
)
ON [PRIMARY]
GO