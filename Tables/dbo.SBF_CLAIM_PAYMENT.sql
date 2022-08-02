CREATE TABLE [dbo].[SBF_CLAIM_PAYMENT] (
  [ClaimPaymentID] [bigint] IDENTITY,
  [ClaimID] [bigint] NULL,
  [MemberID] [int] NULL,
  [PractitionerID] [int] NULL,
  [PaymentDate] [datetime] NULL,
  [PaymentAmount] [float] NULL,
  [ProcessedBy] [int] NULL,
  [PaymentTo] [varchar](500) NULL,
  [ModifiedDate] [datetime] NULL,
  CONSTRAINT [PK_SBF_CLAIM_PAYMENT] PRIMARY KEY CLUSTERED ([ClaimPaymentID])
)
ON [PRIMARY]
GO