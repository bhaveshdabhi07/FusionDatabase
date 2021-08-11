CREATE TABLE [dbo].[LeaveEmail] (
  [LeaveEmailID] [int] IDENTITY,
  [LeaveID] [int] NULL,
  [IsSent] [int] NULL,
  CONSTRAINT [PK_LeaveEmail] PRIMARY KEY CLUSTERED ([LeaveEmailID])
)
ON [PRIMARY]
GO