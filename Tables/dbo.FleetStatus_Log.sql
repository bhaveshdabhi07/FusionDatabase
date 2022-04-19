CREATE TABLE [dbo].[FleetStatus_Log] (
  [ID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [fleetID] [int] NULL,
  [StatusType] [varchar](50) NULL,
  [sStatus] [varchar](50) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](50) NULL,
  [DaysInStatus] [int] NULL,
  CONSTRAINT [PK_FleetStatus] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO