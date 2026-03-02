CREATE TABLE [dbo].[LeadDetails] (
  [LeadID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [ProbabilityID] [int] NULL,
  [InitialAmount] [money] NULL,
  [LeadFromID] [int] NULL,
  [StatusID] [int] NULL,
  [Products] [varchar](1000) NULL,
  [DivisionID] [int] NULL,
  [Converted] [bit] NULL,
  [PipelineNextDate] [datetime] NULL,
  [PipelineLastDate] [datetime] NULL,
  [LeadDocument] [nvarchar](250) NULL,
  [Notes] [nvarchar](4000) NULL,
  [SalesConsID] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ProductTypes] [nvarchar](max) NULL,
  [Description] [varchar](500) NULL,
  [EntityTypeID] [int] NULL,
  [EntitySubTypeID] [int] NULL,
  [ABCCatID] [int] NULL,
  [isDeal] [bit] NULL,
  [LeadNum] [nvarchar](250) NULL,
  [LeadName] [varchar](250) NULL,
  [SalesPresalesID] [int] NULL,
  [SaleLeadID] [int] NULL,
  [SalesTeleID] [int] NULL,
  [ExpectedCloseDate] [datetime] NULL,
  [Sales_Region] [int] NULL,
  [Qty] [float] NULL,
  [PortionQuoteID] [bigint] NULL,
  [SalesboardID] [int] NULL,
  [RejectReasonID] [int] NULL,
  [ProspectStageID] [int] NULL,
  [CreatedBy] [int] NULL,
  [RejectSubReasonID] [int] NULL,
  [LostComments] [varchar](255) NULL,
  [ProjectID] [int] NULL,
  [WonComments] [nvarchar](500) NULL,
  [WonReasonID] [int] NULL,
  [WonSubReasonID] [int] NULL,
  CONSTRAINT [PK_LeadDetails] PRIMARY KEY CLUSTERED ([LeadID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_DivisionID]
  ON [dbo].[LeadDetails] ([DivisionID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_EntityContactID]
  ON [dbo].[LeadDetails] ([EntityContactID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_EntityID]
  ON [dbo].[LeadDetails] ([EntityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_LeadFromID]
  ON [dbo].[LeadDetails] ([LeadFromID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_ProbabilityID]
  ON [dbo].[LeadDetails] ([ProbabilityID])
  ON [PRIMARY]
GO

CREATE INDEX [IX_LeadDetails_StatusID]
  ON [dbo].[LeadDetails] ([StatusID])
  ON [PRIMARY]
GO

ALTER TABLE [dbo].[LeadDetails]
  ADD CONSTRAINT [FK_LeadDetails_Lookup] FOREIGN KEY ([RejectSubReasonID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO

ALTER TABLE [dbo].[LeadDetails]
  ADD CONSTRAINT [FK_LeadDetails_Projects] FOREIGN KEY ([ProjectID]) REFERENCES [dbo].[Projects] ([ProjectID])
GO

ALTER TABLE [dbo].[LeadDetails]
  ADD CONSTRAINT [FK_LeadDetails_WonReasonID] FOREIGN KEY ([WonReasonID]) REFERENCES [dbo].[Lookup] ([LookupID])
GO

ALTER TABLE [dbo].[LeadDetails]
  ADD CONSTRAINT [FK_LeadDetails_WonSubReasonID] FOREIGN KEY ([WonSubReasonID]) REFERENCES [dbo].[LinkLookup] ([LinkLookupID])
GO