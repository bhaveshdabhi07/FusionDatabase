CREATE TABLE [dbo].[StaffContactPendingApproval] (
  [ContactApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [Cell] [varchar](50) NULL,
  [BusCell] [varchar](50) NULL,
  [Tel] [varchar](50) NULL,
  [BusinessEmail] [varchar](250) NULL,
  [BusinessEmail2] [varchar](250) NULL,
  [Email] [varchar](50) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  [Ext] [varchar](50) NULL,
  [PassportNum] [varchar](500) NULL,
  [ForeignNationalID] [int] NULL,
  [WorkPermitNo] [varchar](500) NULL,
  [ExpiryDate] [datetime] NULL,
  [CountryOfIssue] [int] NULL,
  CONSTRAINT [PK_StaffContactPendingApproval] PRIMARY KEY CLUSTERED ([ContactApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO