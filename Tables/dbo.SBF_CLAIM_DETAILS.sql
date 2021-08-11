CREATE TABLE [dbo].[SBF_CLAIM_DETAILS] (
  [PatientID] [bigint] IDENTITY,
  [ClaimID] [bigint] NULL,
  [DependentID] [int] NULL,
  [ConsultationDate] [datetime] NULL,
  [NHCRateID] [int] NULL,
  [Qty] [int] NULL,
  [ClaimAmount] [float] NULL,
  [BenefitAmount] [float] NULL,
  [SBFValue] [float] NULL,
  [PaymentAmount] [float] NULL,
  [IsMainMember] [bit] NULL,
  CONSTRAINT [PK_SBF_CLAIM_DETAILS] PRIMARY KEY CLUSTERED ([PatientID])
)
ON [PRIMARY]
GO