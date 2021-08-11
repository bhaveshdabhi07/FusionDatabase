CREATE TABLE [dbo].[Membership] (
  [MembershipID] [int] IDENTITY,
  [Tenant] [varchar](50) NULL,
  [CaseNo] [varchar](50) NULL,
  [Dates] [datetime] NULL,
  [Timein] [datetime] NULL,
  [Place] [varchar](50) NULL,
  [Received] [bit] NULL,
  [Disputereason] [varchar](50) NULL,
  [Comments] [varchar](5000) NULL,
  [ProcessID] [int] NULL,
  [EntityID] [int] NULL,
  [AuthNo] [varchar](50) NULL,
  [RegistrationDate] [datetime] NULL,
  [Planning] [varchar](50) NULL,
  [Telephone] [varchar](50) NULL,
  [Fax] [varchar](50) NULL,
  [CellNo] [varchar](50) NULL,
  [Email] [nvarchar](50) NULL,
  PRIMARY KEY CLUSTERED ([MembershipID])
)
ON [PRIMARY]
GO