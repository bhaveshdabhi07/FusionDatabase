CREATE TABLE [dbo].[Activity] (
  [ActivityID] [int] IDENTITY NOT FOR REPLICATION,
  [AddedByID] [int] NULL,
  [DivID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [EntityContactID] [int] NULL,
  [Comments] [varchar](5000) NULL,
  [DateAction] [datetime] NULL,
  [DateNextAction] [datetime] NULL,
  [CommentsNextAction] [varchar](5000) NULL,
  [ActivityTypeID] [int] NULL,
  [ActivityOutcomeID] [int] NULL,
  [OutcomeDetails] [varchar](5000) NULL,
  [UserID] [int] NULL,
  [AppiontmentID] [int] NULL,
  [EntityID] [int] NULL,
  [Reminder1ID] [bigint] NULL,
  [Reminder2ID] [bigint] NULL,
  [RecurringActionID] [int] NULL,
  [EntryID] [varchar](200) NULL,
  [DateSyncd] [datetime] NULL,
  [NotifyUserIDs] [varchar](8000) NULL,
  [LeadID] [int] NULL,
  [AssessmentID] [int] NULL,
  [isComplete] [bit] NULL,
  [Synced] [bit] NULL,
  [CanvasID] [int] NULL,
  [DealID] [int] NULL,
  [LearnerID] [int] NULL,
  [ActionSectionID] [int] NULL,
  [ProjectID] [bigint] NULL,
  [JobID] [int] NULL,
  [TicketID] [int] NULL,
  [OpportunityID] [int] NULL,
  [LastModifiedBy] [int] NULL,
  [LastModifiedDate] [datetime] NULL,
  [PriorityID] [int] NULL,
  [DateCompleted] [datetime] NULL,
  [DepartmentID] [int] NULL,
  [Subject] [varchar](max) NULL,
  [StaffID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  CONSTRAINT [PK_Activity] PRIMARY KEY CLUSTERED ([ActivityID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Activity_ProjectID]
  ON [dbo].[Activity] ([ProjectID], [isComplete], [DateAction], [UserID])
  ON [PRIMARY]
GO