CREATE TABLE [dbo].[StaffMedicalAid] (
  [MedicalAidNo] [int] IDENTITY,
  [Provider] [int] NULL,
  [MembershipNo] [varchar](250) NULL,
  [TypeID] [int] NULL,
  [Broker] [varchar](250) NULL,
  [BrokerTel] [varchar](250) NULL,
  [Dependant] [varchar](250) NULL,
  [PortionPercentage] [varchar](250) NULL,
  [EmployeeContribution] [varchar](250) NULL,
  [EmployerContribution] [varchar](250) NULL,
  [HealthNote] [varchar](8000) NULL,
  [StaffID] [int] NULL,
  [IsDependant] [bit] NULL,
  CONSTRAINT [PK_StaffMedicalAid] PRIMARY KEY CLUSTERED ([MedicalAidNo])
)
ON [PRIMARY]
GO