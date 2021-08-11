CREATE TABLE [dbo].[AccASSET_ApprovalPending] (
  [AssetApprovalPendingID] [int] IDENTITY,
  [StockID] [bigint] NULL,
  [DateAquired] [datetime] NULL,
  [SerialNo] [varchar](255) NULL,
  [Notes] [varchar](1000) NULL,
  [AssetTypeID] [int] NULL,
  [StatusID] [int] NULL,
  [StaffID] [int] NULL,
  [Model] [varchar](1000) NULL,
  [Make] [bigint] NULL,
  [Peripherals] [varchar](4000) NULL,
  [DateReturned] [datetime] NULL,
  [AssetID] [int] NULL,
  [StaffApprovalPendingID] [int] NULL,
  [ApprovalStatus] [int] NULL,
  [UpdatedBy] [int] NULL,
  [Date] [datetime] NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK_AccASSET_ApprovalPending] PRIMARY KEY CLUSTERED ([AssetApprovalPendingID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO