CREATE TABLE [dbo].[LeadStatusLog] (
  [LeadStatusLogID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [StatusID] [int] NULL,
  [LeadID] [int] NULL,
  [StatusDescription] [varchar](150) NULL,
  [Date] [datetime] NULL,
  [UserID] [int] NULL,
  [CurrentStatus] [varchar](150) NULL,
  [DaysInStatus] [int] NULL,
  [SalesBoardFrom] [varchar](5000) NULL,
  [SalesBoardTo] [varchar](5000) NULL,
  [Type] [varchar](50) NULL,
  CONSTRAINT [PK_LeadStatusLog] PRIMARY KEY CLUSTERED ([LeadStatusLogID])
)
ON [PRIMARY]
GO