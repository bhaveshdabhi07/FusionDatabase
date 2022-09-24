CREATE TABLE [dbo].[AccInterest] (
  [ID] [bigint] IDENTITY,
  [EffectiveDate] [datetime] NULL,
  [InterestRate] [float] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_AccInterest] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO