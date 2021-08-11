CREATE TYPE [dbo].[UT_STOCK_IMPORT] AS TABLE (
  [SERIAL_NUMBER] [varchar](1000) NULL,
  [SimNo] [varchar](1000) NULL,
  [SimKitBoxNo] [varchar](1000) NULL,
  [SimKitBrickNo] [varchar](1000) NULL,
  [NetworkProvider] [varchar](max) NULL
)
GO