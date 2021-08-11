CREATE TABLE [dbo].[B2BApprovalLog] (
  [ApprovalLogID] [int] IDENTITY,
  [ApprovalStatus] [int] NULL,
  [ApprComments] [varchar](5000) NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ClientID] [int] NULL,
  CONSTRAINT [PK_B2BApprovalLog] PRIMARY KEY CLUSTERED ([ApprovalLogID])
)
ON [PRIMARY]
GO