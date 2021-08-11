CREATE TABLE [dbo].[Repairs] (
  [RepairID] [int] IDENTITY,
  [CarMake] [varchar](50) NULL,
  [CarModel] [varchar](50) NULL,
  [RefNo] [varchar](500) NULL,
  [Driverid] [int] NULL,
  [IncDate] [datetime] NULL,
  [Descr] [varchar](2000) NULL,
  [StatusID] [int] NULL,
  [DueDate] [datetime] NULL,
  [IncType] [varchar](50) NULL,
  [Cost] [int] NULL,
  [FleetID] [int] NULL,
  [OdoReading] [varchar](50) NULL,
  [ServiceInt] [varchar](50) NULL,
  CONSTRAINT [PK_Repairs] PRIMARY KEY CLUSTERED ([RepairID])
)
ON [PRIMARY]
GO