CREATE TABLE [dbo].[TimesheetStatusLog] (
  [ID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [OldStatusID] [int] NULL,
  [Date] [datetime] NULL,
  [userid] [int] NULL,
  [OnlineApprover] [int] NULL,
  [TimesheetID] [int] NULL,
  [IPAddress] [varchar](50) NULL,
  CONSTRAINT [PK_TimesheetStatusLog] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO