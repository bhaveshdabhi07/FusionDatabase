CREATE TABLE [dbo].[ProjectTeam] (
  [TeamID] [int] IDENTITY NOT FOR REPLICATION,
  [TeamName] [varchar](100) NULL,
  [ProjectManagerID] [int] NULL,
  [DivisionID] [int] NULL,
  [StatusID] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [PositionID] [int] NULL,
  [UseDates] [bit] NULL,
  [IsActive] [bit] NULL
)
ON [PRIMARY]
GO