CREATE TABLE [dbo].[Notes] (
  [NoteID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [NoteTypeID] [int] NULL,
  [DivID] [int] NULL,
  [Date] [datetime] NULL,
  [Subject] [varchar](500) NULL,
  [Description] [varchar](8000) NULL,
  [Notes] [varchar](5000) NULL,
  [createbyid] [int] NULL,
  [ModifiedByID] [int] NULL,
  [PipelineID] [int] NULL,
  [ModuleID] [int] NULL,
  [AppointmentID] [int] NULL,
  [ProjectID] [int] NULL,
  [AssessmentID] [int] NULL,
  [isComplete] [bit] NULL,
  [isPopup] [bit] NULL,
  [TicketID] [int] NULL,
  [ListenerID] [varchar](150) NULL,
  [OpportunityID] [int] NULL,
  [LearnerID] [int] NULL,
  [TicketStatusID] [int] NULL,
  [DealID] [int] NULL,
  [DealStatusID] [int] NULL,
  [QuoteID] [int] NULL,
  [LeadID] [int] NULL,
  [IsInternal] [bit] NULL,
  [InvoiceID] [bigint] NULL,
  [ActivityID] [int] NULL,
  [OrderComments] [bit] NULL,
  [StaffDetailID] [int] NULL,
  [isUrgent] [bit] NULL,
  [StaffDisciplinaryID] [int] NULL,
  [MemberID] [int] NULL,
  [PractitionerID] [int] NULL,
  [LiabilityID] [bigint] NULL,
  [NoteSubTypeID] [int] NULL,
  [StaffID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  [EmailLogID] [int] NULL,
  [ChecklistTemplateID] [int] NULL,
  [EntityDocumentID] [int] NULL,
  [CreditorDocID] [bigint] NULL,
  CONSTRAINT [PK_Notes] PRIMARY KEY CLUSTERED ([NoteID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_CreatedBy]
  ON [dbo].[Notes] ([createbyid])
  ON [PRIMARY]
GO

CREATE INDEX [IX_DealID]
  ON [dbo].[Notes] ([DealID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadId]
  ON [dbo].[Notes] ([LeadID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Notes_ProjectID]
  ON [dbo].[Notes] ([ProjectID], [NoteID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Notes_ticketID]
  ON [dbo].[Notes] ([TicketID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_NoteTypeID]
  ON [dbo].[Notes] ([NoteTypeID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[Notes]
  ADD CONSTRAINT [FK_Notes_CREDITOR_MASTER] FOREIGN KEY ([CreditorDocID]) REFERENCES [dbo].[CREDITOR_MASTER] ([DocID])
GO

ALTER TABLE [dbo].[Notes]
  ADD CONSTRAINT [FK_Notes_EntityDocument] FOREIGN KEY ([EntityDocumentID]) REFERENCES [dbo].[EntityDocument] ([EntityDocumentID])
GO

ALTER TABLE [dbo].[Notes]
  ADD CONSTRAINT [FK_Notes_JobCheckListTemplate] FOREIGN KEY ([ChecklistTemplateID]) REFERENCES [dbo].[JobCheckListTemplate] ([JobCheckListTemplateId])
GO