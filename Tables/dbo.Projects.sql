CREATE TABLE [dbo].[Projects] (
  [ProjectID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [ProjectName] [varchar](255) NULL,
  [DateStart] [datetime] NULL,
  [DateEnd] [datetime] NULL,
  [ProjectTypeID] [int] NULL,
  [DeveloperID] [int] NULL,
  [ProjectNotes] [varchar](8000) NULL,
  [DateAdded] [datetime] NULL,
  [ProjectStateID] [int] NULL,
  [RevDate1] [datetime] NULL,
  [RevDate2] [datetime] NULL,
  [ServerDate] [datetime] NULL,
  [RolloutDate] [datetime] NULL,
  [ProjectManagerID] [int] NULL,
  [isEvent] [int] NULL,
  [VenueID] [int] NULL,
  [Coordinator] [varchar](50) NULL,
  [partnerratenormal] [money] NULL,
  [specialratenormal] [money] NULL,
  [engineernormal] [money] NULL,
  [assistantnormal] [money] NULL,
  [AdminAssNormal] [money] NULL,
  [identificationnormal] [money] NULL,
  [indexingnormal] [money] NULL,
  [typingnormal] [money] NULL,
  [legalnormal] [money] NULL,
  [partnerrateexpert] [money] NULL,
  [specialrateexpert] [money] NULL,
  [EngineerExpert] [money] NULL,
  [StartDate] [datetime] NULL,
  [PEndDate] [datetime] NULL,
  [EscalationDate] [datetime] NULL,
  [Path] [varchar](500) NULL,
  [bcaRateDetailID] [int] NULL,
  [OldJobCode] [varchar](20) NULL,
  [JobCode] [varchar](1000) NULL,
  [OpeningBalance] [money] NULL,
  [OBEstCost] [money] NULL,
  [OBActCost] [money] NULL,
  [DateCompleted] [datetime] NULL,
  [Period] [int] NULL,
  [IsComplete] [bit] NULL,
  [projTypeID] [int] NULL,
  [technicianID] [int] NULL,
  [CompletionNotes] [varchar](8000) NULL,
  [isJob] [bit] NULL,
  [TicketID] [int] NULL,
  [JobStockTransferID] [int] NULL,
  [AdditionalJobStockTransferID] [int] NULL,
  [ClientPO] [varchar](500) NULL,
  [DivID] [int] NULL,
  [ContainerID] [int] NULL,
  [isBillable] [bit] NULL,
  [EscalationId] [int] NULL,
  [UseEC] [bit] NULL,
  [HoursSpent] [float] NULL,
  [CEDocID] [bigint] NULL,
  [Servername] [varchar](255) NULL,
  [IPAddress] [varchar](255) NULL,
  [LiveDB] [varchar](255) NULL,
  [RemoteAccess] [int] NULL,
  [AccessDetails] [varchar](255) NULL,
  [UserName] [varchar](255) NULL,
  [Password] [varchar](255) NULL,
  [FSSharedFolder] [varchar](255) NULL,
  [FTPDetails] [varchar](255) NULL,
  [CEID] [int] NULL,
  [DateModified] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [ControllerID] [int] NULL,
  [AssessmentID] [int] NULL,
  [IsDone] [bit] NULL,
  [CustomerSID] [int] NULL,
  [ProjectNum] [varchar](50) NULL,
  [AddEntityID] [int] NULL,
  [MangementNotes] [varchar](5000) NULL,
  [ProjPriority] [int] NULL,
  [FromDoc] [varchar](200) NULL,
  [FromDocID] [int] NULL,
  [ManufacturingTime] [float] NULL,
  [DateManufactured] [datetime] NULL,
  [ReleaseDate] [datetime] NULL,
  [CustomerDueDate] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [Container1ID] [int] NULL,
  [CreatedFromProjectID] [int] NULL,
  [QuoteAccepted] [varchar](255) NULL,
  [OrderNumber] [varchar](255) NULL,
  [FullName] [varchar](255) NULL,
  [SignOffDate] [datetime] NULL,
  [Signature] [image] NULL,
  [IsApproved] [bit] NULL,
  [Designation] [varchar](255) NULL,
  [Fnumber] [varchar](255) NULL,
  [isContract] [bit] NULL,
  [TaxTypeID] [int] NULL,
  [Tax] [float] NULL,
  [Currency] [varchar](10) NULL,
  [ROE] [float] NULL,
  [DeliveryAddress] [varchar](1000) NULL,
  [isPublic] [bit] NULL,
  [isSaturday] [bit] NULL,
  [isSunday] [bit] NULL,
  [isHalfDay] [bit] NULL,
  [IsCanceled] [bit] NULL,
  [IDNumber] [varchar](50) NULL,
  [DamageWaiver] [varchar](255) NULL,
  [Sites] [varchar](255) NULL,
  [isDefault] [bit] NULL,
  [TempID] [varchar](5000) NULL,
  [UseDates] [bit] NULL,
  [JobDepartmentID] [int] NULL,
  [projectsHrs] [varchar](50) NULL,
  [PONum] [varchar](50) NULL,
  [TimesheetBillingFormat] [int] NULL,
  [RecurrFromJobID] [int] NULL,
  [ModuleID] [int] NULL,
  [JobWeight] [int] NULL,
  [IsInActive] [bit] NULL,
  [BillingStatusID] [int] NULL,
  [DoNotDisplay_Claims] [bit] NULL,
  [ProjectReportCategoryID] [int] NULL,
  [BillingTypeID] [int] NULL,
  [FixedClientRate] [money] NULL,
  [FixedProjectRate] [money] NULL,
  [SalesRepID] [int] NULL,
  [Location] [varchar](500) NULL,
  [GpsLocation] [varchar](100) NULL,
  [isLastDate] [bit] NULL,
  [ProjectDifficultyIndex] [float] NULL,
  [ProjectSizeIndex] [float] NULL,
  [TrackingStatusID] [int] NULL,
  [FeeUnitOfMesure] [int] NULL,
  [ProjectTotalValue] [int] NULL,
  [Additional1] [varchar](200) NULL,
  [Additional2] [varchar](200) NULL,
  [Additional3] [varchar](200) NULL,
  [Additional4] [varchar](200) NULL,
  [Additional5] [varchar](200) NULL,
  [Additional6] [varchar](200) NULL,
  [additional7] [varchar](200) NULL,
  [additional8] [varchar](200) NULL,
  [RecurringActionID] [int] NULL,
  [ProjectSubTypeID] [int] NULL,
  [MasterAssetID] [int] NULL,
  [SupplierID] [bigint] NULL,
  [Archived] [bit] NULL,
  [EngineerID] [int] NULL,
  [Vehicle] [int] NULL,
  [SignOffJobTypeName] [varchar](250) NULL,
  [SignOffJobTitle] [varchar](250) NULL,
  [SignOffContactNo] [varchar](250) NULL,
  [SignOffComments] [varchar](250) NULL,
  [IsClientSignature] [bit] NULL,
  [InvoiceEntityID] [int] NULL,
  [signatureConsignors0] [image] NULL,
  [signatureDrivers] [image] NULL,
  [signatureConsignors1] [image] NULL,
  [signatureConsignors0Val] [varchar](max) NULL,
  [signatureConsignors0Date] [datetime] NULL,
  [signatureDriversVal] [varchar](max) NULL,
  [signatureDriversDate] [datetime] NULL,
  [signatureConsignors1Val] [varchar](max) NULL,
  [signatureConsignors1Date] [datetime] NULL,
  [GeofenceRadius] [float] NULL,
  [SupplierContactID] [int] NULL,
  [RepairStockID] [bigint] NULL,
  [SignedID] [int] NULL,
  [QuoteForID] [int] NULL,
  [LeadID] [bigint] NULL,
  [ShippedWith] [int] NULL,
  [WarrentySupplierID] [int] NULL,
  [TechDroppedOff] [int] NULL,
  [TechReceived] [int] NULL,
  [AdditionalDate1] [datetime] NULL,
  [AdditionalDate2] [datetime] NULL,
  [AdditionalDate3] [datetime] NULL,
  [SalesRegionID] [int] NULL,
  [BillingStockCodeID] [int] NULL,
  [PositionID] [int] NULL,
  [SubJobDepartmentID] [int] NULL,
  [Additional9] [int] NULL,
  [Additional10] [int] NULL,
  CONSTRAINT [PK_Projects_1] PRIMARY KEY CLUSTERED ([ProjectID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_Archived]
  ON [dbo].[Projects] ([Archived])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_DivID]
  ON [dbo].[Projects] ([DivID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_EntityID]
  ON [dbo].[Projects] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_JobDepartmentID]
  ON [dbo].[Projects] ([JobDepartmentID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_ProjectStateID]
  ON [dbo].[Projects] ([ProjectStateID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_ProjectTypeID]
  ON [dbo].[Projects] ([ProjectTypeID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_Projects_ticketID]
  ON [dbo].[Projects] ([TicketID])
  INCLUDE ([ProjectName])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[Projects]
  ADD FOREIGN KEY ([PositionID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Projects]
  ADD FOREIGN KEY ([SubJobDepartmentID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[Projects]
  ADD CONSTRAINT [FK_Projects_Lookup_Additional10] FOREIGN KEY ([Additional10]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[Projects]
  ADD CONSTRAINT [FK_Projects_Lookup_Additional9] FOREIGN KEY ([Additional9]) REFERENCES [dbo].[Lookup] ([LookupID])
GO