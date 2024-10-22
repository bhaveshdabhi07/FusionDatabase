CREATE TABLE [dbo].[StaffHRPendingApproval] (
  [HRApprovalID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NULL,
  [Position] [int] NULL,
  [DateEmployed] [datetime] NULL,
  [Ethnicity] [int] NULL,
  [DepartmentID] [int] NULL,
  [JobDepartment] [int] NULL,
  [ApprovalStatus] [int] NOT NULL,
  [UpdatedBy] [int] NOT NULL,
  [Date] [datetime] NOT NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  [IsSexualOffender] [bit] NULL,
  [MedicalAdditional1] [varchar](100) NULL,
  [MedicalAdditional2] [int] NULL,
  CONSTRAINT [PK_StaffHRPendingApproval] PRIMARY KEY CLUSTERED ([HRApprovalID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO