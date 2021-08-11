CREATE TABLE [dbo].[StaffInsuranceType] (
  [InsuranceID] [int] IDENTITY,
  [MembershipNo] [varchar](250) NULL,
  [Broker] [varchar](250) NULL,
  [BrokerTel] [varchar](250) NULL,
  [Provider] [varchar](250) NULL,
  [PortionPercent] [varchar](250) NULL,
  [EmployeeContribution] [varchar](250) NULL,
  [EmployerContribution] [varchar](250) NULL,
  [OtherDetails] [varchar](8000) NULL,
  [StaffID] [int] NULL,
  [TypeID] [int] NULL,
  [InvestorAccNo] [varchar](250) NULL,
  [RaNo] [varchar](50) NULL,
  CONSTRAINT [PK_StaffInsuranceType] PRIMARY KEY CLUSTERED ([InsuranceID])
)
ON [PRIMARY]
GO