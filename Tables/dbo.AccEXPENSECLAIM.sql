CREATE TABLE [dbo].[AccEXPENSECLAIM] (
  [AccExpenseClaimID] [int] IDENTITY,
  [IncurredBy] [int] NULL,
  [PaidBy] [int] NULL,
  [DatePaid] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [PaymentRef] [varchar](100) NULL,
  [DocStatus] [varchar](50) NULL,
  [AttentionOf] [int] NULL,
  [Period] [int] NULL,
  [FromAccount] [int] NULL,
  CONSTRAINT [PK_AccEXPENSECLAIM] PRIMARY KEY CLUSTERED ([AccExpenseClaimID])
)
ON [PRIMARY]
GO