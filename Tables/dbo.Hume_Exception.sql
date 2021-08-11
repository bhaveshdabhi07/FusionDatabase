CREATE TABLE [dbo].[Hume_Exception] (
  [ExceptionID] [int] IDENTITY,
  [Cust] [varchar](50) NULL,
  [CustDesc] [varchar](500) NULL,
  [StockID] [bigint] NULL,
  [CustPO] [varchar](500) NULL,
  [WarehouseID] [int] NULL,
  [SO] [varchar](50) NULL,
  [SOL] [int] NULL,
  [SODate] [datetime] NULL,
  [ShipQuantity] [varchar](50) NULL,
  [BOQ] [varchar](50) NULL,
  [UOM] [varchar](50) NULL,
  [S] [varchar](50) NULL,
  [HM] [varchar](50) NULL,
  [CustHM] [varchar](50) NULL,
  [Swop] [varchar](50) NULL,
  [RecDate] [datetime] NULL,
  [Container] [varchar](500) NULL,
  [Comment] [nvarchar](max) NULL,
  CONSTRAINT [PK_Hume_Exception] PRIMARY KEY CLUSTERED ([ExceptionID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO