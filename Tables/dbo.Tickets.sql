CREATE TABLE [dbo].[Tickets] (
  [ticketID] [int] IDENTITY NOT FOR REPLICATION,
  [userID] [int] NULL,
  [EntityID] [int] NULL,
  [tSubj] [varchar](500) NULL,
  [tMessage] [nvarchar](max) NULL,
  [projectID] [int] NULL,
  [tStatus] [int] NULL,
  [contactID] [varchar](8000) NULL,
  [developerID] [int] NULL,
  [DateCaptured] [datetime] NULL,
  [LogByID] [int] NULL,
  [CallType] [varchar](50) NULL,
  [AccountStatus] [varchar](50) NULL,
  [TicketType] [varchar](50) NULL,
  [CurrentStatus] [varchar](50) NULL,
  [ProbType] [varchar](500) NULL,
  [ReminderDateTime] [datetime] NULL,
  [StockID] [int] NULL,
  [SerialNumber] [varchar](50) NULL,
  [SendEmail] [int] NULL,
  [SendSMS] [int] NULL,
  [Severity] [varchar](50) NULL,
  [issupplier] [bit] NULL,
  [SerialNum] [varchar](50) NULL,
  [DateCompleted] [datetime] NULL,
  [DivID] [int] NULL,
  [ClientPO] [varchar](500) NULL,
  [CEDocID] [bigint] NULL,
  [StockTypeID] [bigint] NULL,
  [SubStockTypeID] [bigint] NULL,
  [ArrivalDate] [datetime] NULL,
  [AssessmentID] [int] NULL,
  [Reference] [varchar](500) NULL,
  [DispatchDate] [datetime] NULL,
  [ExternalLink] [varchar](50) NULL,
  [SuppDocAdded] [bit] NULL,
  [isComplete] [bit] NULL,
  [EstimatedCost] [varchar](50) NULL,
  [EscalationEmailSent] [bit] NULL,
  [ResolutionType] [int] NULL,
  [tResults] [varchar](8000) NULL,
  [SeverityID] [int] NULL,
  [SupplierID] [int] NULL,
  [AddEntityID] [int] NULL,
  [ContainerID] [int] NULL,
  [isBillable] [bit] NULL,
  [TempID] [varchar](2000) NULL,
  [JobID] [int] NULL,
  [IncludeSalesRep] [bit] NULL,
  [IncludeAssignee] [bit] NULL,
  [ModuleID] [int] NULL,
  [SubTaskID] [int] NULL,
  [Durations] [decimal](18, 2) NULL,
  [Period] [varchar](20) NULL,
  [EntityTypeID] [int] NULL,
  [EntitySubtypeID] [int] NULL,
  [LastModifiedBy] [int] NULL,
  [LastModifiedDate] [datetime] NULL,
  [ActualFault] [varchar](500) NULL,
  [UploadPath] [varchar](4000) NULL,
  [percentageComplete] [int] NULL,
  [IsImported] [bit] NULL,
  [EmailSent] [bit] NULL,
  [ResolutionSubType] [int] NULL,
  [ProbSubType] [int] NULL,
  [TicketManagerID] [int] NULL,
  [Signature] [image] NULL,
  [SignOffDate] [datetime] NULL,
  [Thirdparty_SysLink] [varchar](4000) NULL,
  [IsDefault] [bit] NULL,
  [BillingStatus] [int] NULL,
  [IsMiTask] [bit] NULL,
  [ticketIDLink] [int] NULL,
  [Hostname] [varchar](50) NULL,
  [TicketSourceID] [int] NULL,
  [FromDoc] [varchar](200) NULL,
  [FromDocID] [int] NULL,
  [PriorityID] [int] NULL,
  [SubStatusID] [int] NULL,
  [SubSubStatusID] [int] NULL,
  [DepartmentID] [int] NULL,
  [IsArchived] [bit] NULL,
  [ReportedProblemType] [int] NULL,
  [ReportedProblemSubType] [int] NULL,
  [AdditionalText1] [varchar](500) NULL,
  [AdditionalText2] [varchar](500) NULL,
  [ResolutionMethodID] [int] NULL,
  [TicketDescription] [varchar](8000) NULL,
  [FleetInsuranceClaimID] [int] NULL,
  [TicketSubTypeID] [int] NULL,
  [TicketSubSubTypeID] [int] NULL,
  [SalesRegionID] [int] NULL,
  [AdditionalDate1] [datetime] NULL,
  [AdditionalDate2] [datetime] NULL,
  [AdditionalDate3] [datetime] NULL,
  [LinkedStaffID] [int] NULL,
  [BillingStatusID] [int] NULL,
  [AdditionalLookup1] [int] NULL,
  [AdditionalLookup2] [int] NULL,
  [AdditionalLookup3] [int] NULL,
  CONSTRAINT [PK_Tickets] PRIMARY KEY CLUSTERED ([ticketID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_AddEntityID]
  ON [dbo].[Tickets] ([AddEntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_AssessmentID]
  ON [dbo].[Tickets] ([AssessmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_Completed]
  ON [dbo].[Tickets] ([userID])
  INCLUDE ([ticketID], [isComplete])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_DivID]
  ON [dbo].[Tickets] ([DivID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_EntityID]
  ON [dbo].[Tickets] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_EntitySubtypeID]
  ON [dbo].[Tickets] ([EntitySubtypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_EntityTypeID]
  ON [dbo].[Tickets] ([EntityTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_SeverityID]
  ON [dbo].[Tickets] ([SeverityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Tickets_tStatus]
  ON [dbo].[Tickets] ([tStatus])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[Tickets]
  ADD CONSTRAINT [FK_Tickets_AdditionalLookup1] FOREIGN KEY ([AdditionalLookup1]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Tickets]
  ADD CONSTRAINT [FK_Tickets_AdditionalLookup2] FOREIGN KEY ([AdditionalLookup2]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Tickets]
  ADD CONSTRAINT [FK_Tickets_AdditionalLookup3] FOREIGN KEY ([AdditionalLookup3]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Tickets]
  ADD CONSTRAINT [FK_Tickets_FleetInsuranceClaim] FOREIGN KEY ([FleetInsuranceClaimID]) REFERENCES [dbo].[FleetInsuranceClaim] ([FleetInsuranceClaimID])
GO

ALTER TABLE [dbo].[Tickets]
  ADD CONSTRAINT [FK_Tickets_Staff] FOREIGN KEY ([LinkedStaffID]) REFERENCES [dbo].[Staff] ([StaffID])
GO