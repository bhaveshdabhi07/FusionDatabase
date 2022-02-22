CREATE TABLE [dbo].[StaffDetailPendingApproval] (
  [DetailApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [Title] [varchar](50) NULL,
  [Initials] [varchar](50) NULL,
  [FirstName] [varchar](50) NULL,
  [NickName] [varchar](50) NULL,
  [Surname] [varchar](50) NULL,
  [FullName] [nvarchar](255) NULL,
  [IDNum] [varchar](50) NULL,
  [BirthDate] [datetime] NULL,
  [CountryOfIssue] [int] NULL,
  [PassportNum] [varchar](250) NULL,
  [Citizenship] [int] NULL,
  [TaxRefNo] [varchar](50) NULL,
  [TaxOffice] [varchar](250) NULL,
  [PhysicallyDisabled] [int] NULL,
  [Gender] [int] NULL,
  [MaritalStatus] [int] NULL,
  [SpouseName] [varchar](250) NULL,
  [NoOfChildren] [varchar](50) NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  [StaffPicture] [nvarchar](max) NULL,
  CONSTRAINT [PK_StaffDetailPendingApproval] PRIMARY KEY CLUSTERED ([DetailApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO