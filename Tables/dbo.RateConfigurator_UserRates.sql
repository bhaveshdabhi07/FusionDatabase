CREATE TABLE [dbo].[RateConfigurator_UserRates] (
  [UserRateID] [int] IDENTITY,
  [RateConfiguratorID] [int] NULL,
  [DescID] [int] NULL,
  [Rate] [money] NULL,
  [Cost] [money] NULL,
  [DateModified] [datetime] NULL,
  [Reason] [varchar](50) NULL,
  CONSTRAINT [PK_RateConfigurator_UserRate] PRIMARY KEY CLUSTERED ([UserRateID])
)
ON [PRIMARY]
GO