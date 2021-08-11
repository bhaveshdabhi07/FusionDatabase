CREATE TABLE [dbo].[AreaSetup] (
  [AreaSetupID] [int] IDENTITY,
  [ContractPricingID] [int] NULL,
  [AreaID] [int] NULL,
  [DaysPA] [float] NULL,
  [PublicHolPA] [float] NULL,
  [PremSunday] [float] NULL,
  [PremPublicHol] [float] NULL,
  [LeaveProvPerDays] [float] NULL,
  [CompLeavePerYear] [float] NULL,
  [SickPay] [float] NULL,
  [StudyLeave] [float] NULL,
  [NightShiftAllowance] [float] NULL,
  [ProvidentFund] [float] NULL,
  [Bonus] [float] NULL,
  [UIF] [float] NULL,
  [SDL] [float] NULL,
  [COID/WCA] [float] NULL,
  [Uniform] [float] NULL,
  [Training] [float] NULL,
  [Cleaning] [float] NULL
)
ON [PRIMARY]
GO