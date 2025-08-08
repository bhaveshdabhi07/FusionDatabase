CREATE TABLE [dbo].[OtherDetails] (
  [OtherDetailsId] [int] IDENTITY,
  [StaffDetailId] [int] NULL,
  [TrailerExpId] [int] NULL,
  [HazchemExpId] [int] NULL,
  [OtherTraining] [nvarchar](max) NULL,
  [PDPExpiryDate] [datetime] NULL,
  [SARSTaxNo] [nvarchar](50) NULL,
  [PhysicalAddress1] [nvarchar](max) NULL,
  [Code1] [nvarchar](50) NULL,
  [PhysicalAddress2] [nvarchar](max) NULL,
  [Code2] [nvarchar](50) NULL,
  [TelNo1] [nvarchar](50) NULL,
  [TelNo2] [nvarchar](50) NULL,
  [ComputerLitariteId] [int] NULL,
  [ComputerLiteracyId] [int] NULL,
  [SARSRegistered] [int] NULL,
  [MaritialStatusId] [int] NULL,
  [SpouseRelative] [nvarchar](100) NULL,
  [PDPTypeID] [int] NULL,
  [FromDate] [datetime] NULL,
  [WageTaxID] [int] NULL,
  [FathersName] [varchar](200) NULL,
  [ProvidentFundNumber] [varchar](20) NULL,
  [PanNumber] [varchar](20) NULL,
  [TaxOffice] [varchar](250) NULL,
  CONSTRAINT [PK_OtherDetails] PRIMARY KEY CLUSTERED ([OtherDetailsId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO