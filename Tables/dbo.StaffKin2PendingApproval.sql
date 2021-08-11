CREATE TABLE [dbo].[StaffKin2PendingApproval] (
  [Kin2ApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [sName2] [varchar](250) NULL,
  [sSurname2] [varchar](250) NULL,
  [sCell2] [varchar](250) NULL,
  [sTel2] [varchar](250) NULL,
  [sEmail2] [varchar](250) NULL,
  [Relationship2] [varchar](250) NULL,
  [NK2UnitComplete] [varchar](max) NULL,
  [NK2Address1] [varchar](max) NULL,
  [NK2Address2] [varchar](max) NULL,
  [NK2Address3] [varchar](max) NULL,
  [NK2Code] [varchar](max) NULL,
  [NK2City] [varchar](500) NULL,
  [NK2State] [int] NULL,
  [NK2Country] [varchar](500) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffKin2PendingApproval] PRIMARY KEY CLUSTERED ([Kin2ApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO