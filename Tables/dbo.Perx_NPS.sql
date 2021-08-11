CREATE TABLE [dbo].[Perx_NPS] (
  [PerxNPSID] [int] IDENTITY,
  [CustomerName] [varchar](500) NULL,
  [CreatedDate] [datetime] NULL,
  [StartDate] [datetime] NULL,
  [CompleteDate] [datetime] NULL,
  [Scores] [float] NULL,
  [NPSDescription] [varchar](50) NULL,
  [Reason] [nvarchar](max) NULL,
  [EventID] [varchar](50) NULL,
  [CustomerID] [varchar](50) NULL,
  [CustomerAccountNumber] [varchar](50) NULL,
  [SupervisorFirstName] [varchar](100) NULL,
  [SupervisorSurName] [varchar](100) NULL,
  [SupervisorSalaryReferenceNumber] [varchar](20) NULL,
  [AgentFirstName] [varchar](100) NULL,
  [AgentSurName] [varchar](100) NULL,
  [AgentID] [varchar](100) NULL,
  [AgentSalaryReferenceNumber] [varchar](20) NULL,
  [AgentLoginName] [varchar](30) NULL,
  [Store] [varchar](50) NULL,
  [Period] [varchar](50) NULL,
  [CustomerType] [varchar](50) NULL,
  [RegionID] [int] NULL,
  CONSTRAINT [PK_Perx_NPS] PRIMARY KEY CLUSTERED ([PerxNPSID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO