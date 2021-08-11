CREATE TABLE [dbo].[staffMedical_ApprovalPending] (
  [ID] [int] IDENTITY,
  [StaffApprovalPendingID] [int] NOT NULL,
  [MedicalAidNo] [int] NULL,
  [EmployerContribution] [varchar](250) NULL,
  [HealthNote] [varchar](8000) NULL,
  [StaffID] [int] NULL,
  [IsDependant] [bit] NULL,
  [Provider] [int] NULL,
  [MembershipNo] [varchar](250) NULL,
  [TypeID] [int] NULL,
  [Broker] [varchar](250) NULL,
  [BrokerTel] [varchar](250) NULL,
  [Dependant] [varchar](250) NULL,
  [PortionPercentage] [varchar](250) NULL,
  [EmployeeContribution] [varchar](250) NULL,
  [ApprovalStatus] [int] NULL,
  [UpdatedBy] [int] NULL,
  [Date] [datetime] NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK__staffMedical_App__646E96A9] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO