CREATE TABLE [dbo].[StaffAddressPendingApproval] (
  [AddressApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [UnitComplete] [varchar](max) NULL,
  [Address1] [varchar](max) NULL,
  [Address2] [varchar](max) NULL,
  [Address3] [varchar](max) NULL,
  [Code] [varchar](max) NULL,
  [City] [varchar](500) NULL,
  [State] [int] NULL,
  [Country] [varchar](500) NULL,
  [POUnitComplete] [varchar](max) NULL,
  [POAddress1] [varchar](max) NULL,
  [POAddress2] [varchar](max) NULL,
  [POAddress3] [varchar](max) NULL,
  [POCode] [varchar](max) NULL,
  [POCity] [varchar](500) NULL,
  [POState] [int] NULL,
  [POCountry] [varchar](500) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffAddressPendingApproval] PRIMARY KEY CLUSTERED ([AddressApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO