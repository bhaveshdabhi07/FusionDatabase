CREATE TABLE [dbo].[ActivityActionType] (
  [ActivityActionTypeId] [int] IDENTITY,
  [ActionDateType] [varchar](50) NULL,
  [GroupId] [int] NULL,
  [ActionType] [int] NULL,
  [NewActionStatus] [int] NULL,
  [WarningPeriod] [float] NULL,
  [WarningType] [varchar](1) NULL,
  [IsSendToAssignee] [bit] NULL,
  [IsSendToOriginator] [bit] NULL,
  [StaffEmails] [varchar](max) NULL,
  [EmailBody] [varchar](max) NULL,
  CONSTRAINT [PK_ActivityActionType] PRIMARY KEY CLUSTERED ([ActivityActionTypeId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO