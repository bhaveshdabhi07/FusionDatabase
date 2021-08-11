CREATE TABLE [dbo].[Job_MANUFACTURE_MACHAREA] (
  [MachineAreaID] [int] IDENTITY,
  [Descr] [varchar](100) NULL,
  [AvailableFrom] [datetime] NULL,
  [AvailableTo] [datetime] NULL,
  [ShutDownTime] [int] NULL,
  [Deleted] [bit] NULL
)
ON [PRIMARY]
GO