CREATE TABLE [dbo].[OnboardStatus_Log] (
  [ID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [StaffDetailID] [int] NULL,
  [StatusType] [varchar](5000) NULL,
  [sStatus] [varchar](5000) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](5000) NULL,
  [DaysInStatus] [int] NULL,
  [InterviewBoardFrom] [varchar](5000) NULL,
  [InterviewBoardTo] [varchar](5000) NULL,
  [OnboardingID] [int] NULL,
  CONSTRAINT [PK_OnboardStatus] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO