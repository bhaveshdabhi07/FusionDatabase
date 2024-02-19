CREATE TABLE [dbo].[CallLog] (
  [CallLogID] [int] IDENTITY NOT FOR REPLICATION,
  [CallCreatorID] [int] NULL,
  [CallDate] [datetime] NULL,
  [EntityContactID] [int] NULL,
  [DivID] [int] NULL,
  [UserID] [int] NULL,
  [CallDescription] [nvarchar](max) NULL,
  [Notes] [varchar](8000) NULL,
  [ApptDate] [datetime] NULL,
  [AppiontmentID] [int] NULL,
  [ActionID] [int] NULL,
  [ContactMethodID] [int] NULL,
  [CallOriginID] [int] NULL,
  [CallTypeID] [int] NULL,
  [CallSubject] [varchar](50) NULL,
  [BusResID] [int] NULL,
  [AdvCall] [bit] NULL,
  [CallDirection] [varchar](50) NULL,
  [CreateByID] [int] NULL,
  [isComplete] [bit] NULL,
  [RecurringActionID] [int] NULL,
  [LeadID] [int] NULL,
  [AssessmentID] [int] NULL,
  [LeadContactID] [int] NULL,
  [RefNo] [varchar](500) NULL,
  [CallDescritpion] [varchar](700) NULL,
  [OrderID] [int] NULL,
  [Enddate] [datetime] NULL,
  [Date] [datetime] NULL,
  [LearnerID] [int] NULL,
  [DealID] [int] NULL,
  [ReminderDate] [datetime] NULL,
  [RecurringActionID1] [int] NULL,
  [ProjectID] [bigint] NULL,
  [OpportunityId] [int] NULL,
  [DocumentName] [varchar](100) NULL,
  [CallLogEntityID] [int] NULL,
  [DateCompleted] [datetime] NULL,
  [PhoneNo] [varchar](50) NULL,
  [CallSubTypeID] [int] NULL,
  [StaffID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  CONSTRAINT [PK_CallLog] PRIMARY KEY CLUSTERED ([CallLogID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_ActionID]
  ON [dbo].[CallLog] ([ActionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_AppointmentID]
  ON [dbo].[CallLog] ([AppiontmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_AssessmentID]
  ON [dbo].[CallLog] ([AssessmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_BusResID]
  ON [dbo].[CallLog] ([BusResID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_CallCreatorID]
  ON [dbo].[CallLog] ([CallCreatorID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_CallDirection]
  ON [dbo].[CallLog] ([CallDirection])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_CallOriginID]
  ON [dbo].[CallLog] ([CallOriginID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_CallTypeID]
  ON [dbo].[CallLog] ([CallTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_ContactMethodID]
  ON [dbo].[CallLog] ([ContactMethodID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_CreateByID]
  ON [dbo].[CallLog] ([CreateByID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_DivID]
  ON [dbo].[CallLog] ([DivID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_EntityContactID]
  ON [dbo].[CallLog] ([EntityContactID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_ProjectID]
  ON [dbo].[CallLog] ([ProjectID], [isComplete], [UserID], [ApptDate])
  ON [PRIMARY]
GO

CREATE INDEX [IX_CallLog_UserID]
  ON [dbo].[CallLog] ([UserID])
  ON [PRIMARY]
GO