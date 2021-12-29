CREATE TABLE [dbo].[RiskRegister] (
  [RiskRegisterID] [int] IDENTITY,
  [RiskDescription] [nvarchar](max) NULL,
  [GradingCategoryID] [int] NULL,
  [InherentLikelihoodID] [int] NULL,
  [InherentConsequenceID] [int] NULL,
  [InherentAutoRatingID] [int] NULL,
  [RiskStrategyID] [int] NULL,
  [MitigationControl] [nvarchar](max) NULL,
  [ResidualLikelihoodID] [int] NULL,
  [ResidualConsequenceID] [int] NULL,
  [ResidualAutoRatingID] [int] NULL,
  [Action] [nvarchar](max) NULL,
  [StatusID] [int] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  CONSTRAINT [PK_RiskRegister] PRIMARY KEY CLUSTERED ([RiskRegisterID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO