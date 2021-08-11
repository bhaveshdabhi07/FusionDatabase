CREATE TABLE [dbo].[RateConfigurator_Matrix] (
  [HourID] [int] IDENTITY,
  [RateConfiguratorID] [int] NULL,
  [RateConfigID] [int] NULL,
  [UserRateID] [int] NULL,
  [Hour] [decimal](18, 2) NULL,
  CONSTRAINT [PK_cv_RateConfigurator_Hours] PRIMARY KEY CLUSTERED ([HourID])
)
ON [PRIMARY]
GO