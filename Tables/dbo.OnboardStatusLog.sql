CREATE TABLE [dbo].[OnboardStatusLog] (
  [OnboardStatusLogID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [StatusID] [int] NULL,
  [StaffDetailID] [int] NULL,
  [StatusDescription] [varchar](150) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](150) NULL,
  [DaysInStatus] [int] NULL,
  CONSTRAINT [PK_OnboardStatusLog] PRIMARY KEY CLUSTERED ([OnboardStatusLogID])
)
ON [PRIMARY]
GO