CREATE TABLE [dbo].[StaffCost] (
  [StaffCostID] [bigint] IDENTITY,
  [StaffID] [int] NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [IsHourlyContractor] [bit] NULL,
  [HoursPerDay] [float] NULL,
  [AnnualWorkDays] [float] NULL,
  [AnnualLeaveDays] [float] NULL,
  [ClientPaidAnnualLeaveDays] [float] NULL,
  [AnnualSickLeaveDays] [float] NULL,
  [IdleDays] [float] NULL,
  [EstAnnualWorkDays] [float] NULL,
  [EstWorkHours] [float] NULL,
  [ExchangeRateID] [int] NULL,
  [AnnualPayrollCosts] [float] NULL,
  [AnnualExpenseClaims] [float] NULL,
  [AnnualOverheadCosts] [float] NULL,
  [AnnualBonusProvisions] [float] NULL,
  [AdditionalCostPerBillingHour] [float] NULL,
  [EstAnnualCost] [float] NULL,
  [EstMonthlyCost] [float] NULL,
  [EstHourlyCost] [float] NULL,
  [OverrideEstHourlyCost] [bit] NULL,
  [Additional1] [float] NULL,
  [Additional2] [float] NULL,
  [Additional3] [float] NULL,
  [Additional4] [float] NULL,
  [Additional5] [float] NULL,
  [Additional6] [float] NULL,
  [Additional7] [float] NULL,
  [Additional8] [float] NULL,
  [Additional9] [float] NULL,
  [Additional10] [float] NULL,
  [Additional11] [float] NULL,
  [Additional12] [float] NULL,
  CONSTRAINT [PK_StaffCost] PRIMARY KEY CLUSTERED ([StaffCostID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_StaffCost_StaffID]
  ON [dbo].[StaffCost] ([StaffID] DESC)
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[StaffCost]
  ADD CONSTRAINT [FK_StaffCost_StaffCost_StaffID] FOREIGN KEY ([StaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO