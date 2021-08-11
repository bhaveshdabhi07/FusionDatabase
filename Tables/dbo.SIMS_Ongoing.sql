CREATE TABLE [dbo].[SIMS_Ongoing] (
  [SIMS_OngoingID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [HoldingCompanyID] [int] NULL,
  [PROVINCE] [varchar](100) NULL,
  [REGION_NAME] [varchar](100) NULL,
  [ProductSubType] [varchar](100) NULL,
  [ProductType] [varchar](100) NULL,
  [DISTRIBUTION_DATE] [date] NULL,
  [MSISDN] [varchar](100) NULL,
  [SIM] [varchar](100) NULL,
  [SERIAL_NUMBER] [varchar](100) NULL,
  [TRX_NUMBER] [float] NULL,
  [BOX_SERIAL_NUMBER] [varchar](100) NULL,
  [BRICK_SERIAL_NUMBER] [varchar](100) NULL,
  [ACTIVATION_DATE] [date] NULL,
  [COMM_MTH] [varchar](100) NULL,
  [COMM_EXCL] [float] NULL,
  [VAT] [float] NULL,
  [COMM_INCL] [float] NULL,
  CONSTRAINT [PK_SIMS_Ongoing] PRIMARY KEY CLUSTERED ([SIMS_OngoingID])
)
ON [PRIMARY]
GO