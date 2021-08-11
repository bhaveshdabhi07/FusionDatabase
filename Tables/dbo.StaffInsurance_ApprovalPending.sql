CREATE TABLE [dbo].[StaffInsurance_ApprovalPending] (
  [ID] [int] IDENTITY,
  [OtherDetails] [varchar](8000) NULL,
  [InvestorAccNo] [varchar](250) NULL,
  [RaNo] [varchar](50) NULL,
  [StaffApprovalPendingID] [int] NULL,
  [InsuranceID] [int] NOT NULL,
  [MembershipNo] [varchar](250) NULL,
  [StaffID] [int] NULL,
  [TypeID] [int] NULL,
  [Broker] [varchar](250) NULL,
  [BrokerTel] [varchar](250) NULL,
  [Provider] [varchar](250) NULL,
  [PortionPercent] [varchar](250) NULL,
  [EmployeeContribution] [varchar](250) NULL,
  [EmployerContribution] [varchar](250) NULL,
  [ApprovalStatus] [int] NULL,
  [UpdatedBy] [int] NULL,
  [Date] [datetime] NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO