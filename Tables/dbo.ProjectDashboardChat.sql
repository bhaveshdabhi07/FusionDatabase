CREATE TABLE [dbo].[ProjectDashboardChat] (
  [ChatID] [int] IDENTITY,
  [InProgress] [bit] NULL,
  [IsReplied] [bit] NULL,
  [ProjectID] [int] NULL,
  [CreatedByID] [int] NULL,
  [CreatedDate] [datetime] NULL,
  [AssigneeID] [int] NULL,
  [Comments] [varchar](4000) NULL,
  [Query] [bit] NULL,
  [Complete] [bit] NULL,
  [Confirmed] [bit] NULL,
  PRIMARY KEY CLUSTERED ([ChatID])
)
ON [PRIMARY]
GO