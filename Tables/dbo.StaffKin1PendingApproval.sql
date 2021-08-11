CREATE TABLE [dbo].[StaffKin1PendingApproval] (
  [Kin1ApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [sName] [varchar](50) NULL,
  [sSurname] [varchar](50) NULL,
  [sCell] [varchar](50) NULL,
  [sTel] [varchar](50) NULL,
  [sEmail] [varchar](50) NULL,
  [Relationship] [varchar](50) NULL,
  [NK1UnitComplete] [varchar](max) NULL,
  [NK1Address1] [varchar](max) NULL,
  [NK1Address2] [varchar](max) NULL,
  [NK1Address3] [varchar](max) NULL,
  [NK1Code] [varchar](max) NULL,
  [NK1City] [varchar](500) NULL,
  [NK1State] [int] NULL,
  [NK1Country] [varchar](500) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffKin1PendingApproval] PRIMARY KEY CLUSTERED ([Kin1ApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO