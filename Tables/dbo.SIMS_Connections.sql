CREATE TABLE [dbo].[SIMS_Connections] (
  [SIMS_ConnectionsID] [int] IDENTITY,
  [PROVINCE] [varchar](100) NULL,
  [REGION_NAME] [varchar](100) NULL,
  [DISTRIBUTION_DATE] [datetime] NULL,
  [MSISDN] [varchar](100) NULL,
  [SIM] [varchar](100) NULL,
  [SERIAL_NUMBER] [varchar](100) NULL,
  [TRX_NUMBER] [float] NULL,
  [BOX_SERIAL_NUMBER] [varchar](100) NULL,
  [BRICK_SERIAL_NUMBER] [varchar](100) NULL,
  [ACTIVATION_DATE] [datetime] NULL,
  [TRANSACTION_TYPE_ID] [int] NULL,
  [ACT_INC_PRT] [datetime] NULL,
  [DT_PORT_IN] [datetime] NULL,
  [PROV_FIRST_CONN] [varchar](5000) NULL,
  [CITY_FIRST_CONN] [varchar](5000) NULL,
  CONSTRAINT [PK_SIMS_Connections] PRIMARY KEY CLUSTERED ([SIMS_ConnectionsID])
)
ON [PRIMARY]
GO