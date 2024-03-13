CREATE TABLE [dbo].[LeaveStatus_Log] (
  [ID] [int] IDENTITY,
  [StatusID] [int] NULL,
  [LeaveID] [int] NOT NULL,
  [Status] [nvarchar](500) NULL,
  [Date] [datetime] NOT NULL,
  [UserID] [int] NOT NULL,
  [CurrentStatus] [nvarchar](500) NULL,
  [Type] [nvarchar](100) NOT NULL,
  CONSTRAINT [PK_LeaveStatus_Log] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO