CREATE TABLE [dbo].[RateCofigarator] (
  [RateCofiigID] [int] IDENTITY,
  [ModifiedBy] [int] NULL,
  [datemodified] [datetime] NULL,
  [PeriodID] [int] NULL,
  [EscalationID] [int] NULL,
  [FactorID] [int] NULL,
  [SetOne] [varchar](200) NULL,
  [Settwo] [varchar](200) NULL,
  [SetThree] [varchar](200) NULL,
  [SetFour] [varchar](200) NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  PRIMARY KEY CLUSTERED ([RateCofiigID])
)
ON [PRIMARY]
GO