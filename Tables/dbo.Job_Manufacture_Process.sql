CREATE TABLE [dbo].[Job_Manufacture_Process] (
  [StockManufTypeid] [int] IDENTITY,
  [JobID] [int] NULL,
  [ManufType] [int] NULL,
  [ManufDesc] [varchar](8000) NULL,
  [DurationInMins] [int] NULL,
  [MachineAreaID] [int] NULL,
  [StartTime] [datetime] NULL,
  [EndTime] [datetime] NULL,
  [OutputID] [int] NULL,
  [IsComplete] [bit] NULL,
  CONSTRAINT [PK_Job_Manufacture_Process] PRIMARY KEY CLUSTERED ([StockManufTypeid])
)
ON [PRIMARY]
GO