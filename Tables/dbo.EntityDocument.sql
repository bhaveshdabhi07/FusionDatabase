CREATE TABLE [dbo].[EntityDocument] (
  [EntityDocumentID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  [Keywords] [varchar](200) NULL,
  [ModuleID] [int] NULL,
  [PipelineID] [int] NULL,
  [DocSubID] [int] NULL,
  [staffid] [int] NULL,
  [learnerid] [int] NULL,
  [CourseID] [int] NULL,
  [LinkedCostEstimateDetailID] [int] NULL,
  [LinkedSalesOrderID] [int] NULL,
  [ProjectID] [int] NULL,
  [LinkedStockItem] [int] NULL,
  [CanvasID] [int] NULL,
  [LinkedChangeControl] [int] NULL,
  [LeadID] [int] NULL,
  [AppointmentID] [int] NULL,
  [DateLinked] [datetime] NULL,
  [TicketID] [int] NULL,
  [MachineID] [int] NULL,
  [SectionID] [int] NULL,
  [SecrionRecordID] [int] NULL,
  [AssessmentID] [int] NULL,
  [Description] [varchar](4000) NULL,
  [isReportDoc] [bit] NULL,
  [formID] [int] NULL,
  [Approved] [bit] NULL,
  [CheckedOut] [bit] NULL,
  [CheckedOutBy] [int] NULL,
  [ManufactureID] [int] NULL,
  [RiskAssessmentID] [int] NULL,
  [RiskAssessmentItemID] [int] NULL,
  [FleetID] [int] NULL,
  [PFLearnProgramID] [int] NULL,
  [isStaffDocument] [bit] NULL,
  [OpportunityID] [int] NULL,
  [actionid] [int] NULL,
  [InvoiceID] [int] NULL,
  [DocID] [int] NULL,
  [Revision] [varchar](10) NULL,
  [DocStatusID] [int] NULL,
  [DebtorID] [int] NULL,
  [CreditorID] [int] NULL,
  [DealID] [int] NULL,
  [DealTag] [varchar](100) NULL,
  [HardcopyLocation] [varchar](255) NULL,
  [Appr1ID] [int] NULL,
  [Appr2ID] [int] NULL,
  [Appr3ID] [int] NULL,
  [Appr1Value] [int] NULL,
  [Appr2Value] [int] NULL,
  [Appr3Value] [int] NULL,
  [ApprComments] [varchar](4000) NULL,
  [ExpiryDate] [datetime] NULL,
  [CourseScheduleID] [int] NULL,
  [CertificateBatchID] [int] NULL,
  [DocumentStatus] [int] NULL,
  [ImageGroupID] [int] NULL,
  [IsTimesheetDocument] [bit] NULL,
  [StaffDetailID] [int] NULL,
  [IsAppDocument] [bit] NULL,
  [gpslocation] [varchar](50) NULL,
  [StaffDisciplinaryID] [int] NULL,
  [LineID] [bigint] NULL,
  [TimesheetID] [int] NULL,
  [IsTimesheet] [bit] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [TaskBillingID] [bigint] NULL,
  [LiabilityID] [bigint] NULL,
  [CallLogID] [int] NULL,
  [OnboardID] [int] NULL,
  [StaffCalendarID] [int] NULL,
  [PublicID] [uniqueidentifier] NULL,
  [StorageName] [uniqueidentifier] NULL,
  [StaffBookingDateID] [int] NULL,
  [LeaveID] [int] NULL,
  [PremiseID] [int] NULL,
  [CustomFieldValueID] [int] NULL,
  [PermitID] [int] NULL,
  [CustomFieldID] [int] NULL,
  [TimeAndAttenanceID] [int] NULL,
  CONSTRAINT [PK_EntityDocuments] PRIMARY KEY CLUSTERED ([EntityDocumentID])
)
ON [PRIMARY]
GO

CREATE INDEX [IX_EntityDocument_TicketID]
  ON [dbo].[EntityDocument] ([TicketID])
  ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_EntityDocument_CustomFieldId] ON [dbo].[EntityDocument]
(
	[CustomFieldID] ASC,
	[PublicID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_EntityDocument_CustomFieldValueId] ON [dbo].[EntityDocument]
(
	[CustomFieldValueID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO


ALTER TABLE [dbo].[EntityDocument]
  ADD FOREIGN KEY ([TimeAndAttenanceID]) REFERENCES [dbo].[TimeAndAttendance] ([ID])
GO

ALTER TABLE [dbo].[EntityDocument]
  ADD CONSTRAINT [FK_EntityDocument_AddPremises] FOREIGN KEY ([PremiseID]) REFERENCES [dbo].[AddPremises] ([ID])
GO

ALTER TABLE [dbo].[EntityDocument]
  ADD CONSTRAINT [FK_EntityDocument_CustomFields] FOREIGN KEY ([CustomFieldID]) REFERENCES [dbo].[CustomFields] ([CustomFieldID])
GO

ALTER TABLE [dbo].[EntityDocument]
  ADD CONSTRAINT [FK_EntityDocument_Leave] FOREIGN KEY ([LeaveID]) REFERENCES [dbo].[Leave] ([LeaveID])
GO

ALTER TABLE [dbo].[EntityDocument]
  ADD CONSTRAINT [FK_PermitID_EntityDocument] FOREIGN KEY ([PermitID]) REFERENCES [dbo].[Permit] ([ID])
GO