CREATE TABLE [dbo].[FleetFine] (
  [FleetFineID] [int] IDENTITY,
  [FleetID] [int] NOT NULL,
  [FineDate] [datetime] NULL,
  [FineNoticeDate] [datetime] NULL,
  [FineDueDate] [datetime] NULL,
  [FineTypeID] [int] NULL,
  [FineAmount] [decimal](18, 2) NULL,
  [FineStatusID] [int] NULL,
  [IsPaidFull] [bit] NULL,
  [LiablePersonID] [int] NULL,
  [isDriverAODSigned] [bit] NULL,
  [isDriverAODPaidFull] [bit] NULL,
  [FineDetails] [nvarchar](max) NULL,
  [DriverStaffID] [int] NULL,
  [PRNumber] [varchar](50) NULL,
  [NoticeNumber] [varchar](50) NULL,
  [Address1] [varchar](250) NULL,
  [Address2] [varchar](250) NULL,
  [Address3] [varchar](250) NULL,
  [City] [varchar](250) NULL,
  [Code] [varchar](250) NULL,
  [Region] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [Municipality] [varchar](250) NULL,
  CONSTRAINT [PK_FleetFine] PRIMARY KEY CLUSTERED ([FleetFineID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[FleetFine]
  ADD CONSTRAINT [FK_FleetFine_FleetDetails] FOREIGN KEY ([FleetID]) REFERENCES [dbo].[FleetDetails] ([fleetID])
GO