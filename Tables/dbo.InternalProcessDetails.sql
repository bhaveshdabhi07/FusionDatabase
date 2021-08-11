CREATE TABLE [dbo].[InternalProcessDetails] (
  [InternalProcessID] [int] IDENTITY,
  [regionalObjective] [varchar](300) NULL,
  [division] [int] NULL,
  [Target] [varchar](50) NULL,
  [Date] [datetime] NULL,
  [Actual] [varchar](50) NULL,
  [Complete] [bit] NULL,
  PRIMARY KEY CLUSTERED ([InternalProcessID])
)
ON [PRIMARY]
GO