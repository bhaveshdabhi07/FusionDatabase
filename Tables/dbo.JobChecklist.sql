CREATE TABLE [dbo].[JobChecklist] (
  [JobChecklistID] [int] IDENTITY,
  [JobDateTime] [datetime] NULL,
  [Questions] [varchar](200) NULL,
  [IsYes] [bit] NULL,
  [isNo] [bit] NULL,
  [Comments] [varchar](1000) NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  [JobID] [int] NULL,
  [Template] [bit] NULL,
  [questionID] [int] NULL,
  [isUncertain] [bit] NULL,
  [TicketID] [int] NULL,
  [AccomodationID] [int] NULL,
  [checklistTypeID] [int] NULL,
  [ActivityID] [int] NULL,
  [LeadID] [int] NULL,
  [StaffID] [int] NULL,
  [AppointmentID] [int] NULL,
  [QuoteID] [bigint] NULL,
  [TaskID] [int] NULL,
  [ActionID] [int] NULL,
  [checkListFileName] [varchar](500) NULL,
  [JobChecklistTemplateID] [int] NULL,
  [InvoiceID] [int] NULL,
  [StaffDetailID] [int] NULL,
  [StaffDisciplinaryID] [int] NULL,
  [Position] [int] NULL,
  [MachineID] [int] NULL,
  [ModuleTypeID] [int] NULL,
  [CourseID] [int] NULL,
  [TypeID] [int] NULL,
  [SubTypeID] [int] NULL,
  [StatusID] [int] NULL,
  [FleetInspectionHistoryID] [int] NULL,
  [AnsweredByID] [int] NULL,
  [AnsweredDate] [datetime] NULL,
  [DocID] [int] NULL,
  [FleetID] [int] NULL,
  [EntityId] [int] NULL,
  [ProjectDateID] [int] NULL,
  [MaintenanceID] [int] NULL,
  CONSTRAINT [PK_JobChecklist] PRIMARY KEY CLUSTERED ([JobChecklistID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_JobChecklist_ticketID]
  ON [dbo].[JobChecklist] ([TicketID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[JobChecklist]
  ADD CONSTRAINT [FK_JobChecklist_Entity] FOREIGN KEY ([EntityId]) REFERENCES [dbo].[Entity] ([EntityID])
GO

ALTER TABLE [dbo].[JobChecklist]
  ADD CONSTRAINT [FK_JobChecklist_Fleet] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO

ALTER TABLE [dbo].[JobChecklist]
  ADD CONSTRAINT [FK_JobChecklist_Project_Dates] FOREIGN KEY ([ProjectDateID]) REFERENCES [dbo].[Project_Dates] ([ProjectDateID])
GO

ALTER TABLE [dbo].[JobChecklist]
  ADD CONSTRAINT [FK_JobChecklist_Maintenance] FOREIGN KEY ([MaintenanceID]) REFERENCES [dbo].[Maintenance] ([MaintenanceID])
GO

ALTER TABLE [dbo].[JobChecklist]
  ADD CONSTRAINT [FK_JobChecklist_Users] FOREIGN KEY ([AnsweredByID]) REFERENCES [dbo].[Users] ([UserID])
GO