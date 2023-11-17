CREATE TABLE [dbo].[StaffBankPendingApproval] (
  [BankApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [Accountname] [varchar](250) NULL,
  [AccountNum] [varchar](50) NULL,
  [BankID] [int] NULL,
  [BankName] [varchar](500) NULL,
  [AccountTypeID] [int] NULL,
  [BranchName] [nvarchar](255) NULL,
  [BranchCode] [varchar](50) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  [SwiftCode] [varchar](100) NULL,
  [IBANNumber] [varchar](100) NULL,
  CONSTRAINT [PK_StaffBankPendingApproval] PRIMARY KEY CLUSTERED ([BankApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO