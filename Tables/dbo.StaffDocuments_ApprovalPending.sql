CREATE TABLE [dbo].[StaffDocuments_ApprovalPending] (
  [StaffDocumentID] [int] IDENTITY,
  [DocumentName] [varchar](500) NULL,
  [FileName] [varchar](500) NULL,
  [Description] [varchar](8000) NULL,
  [StaffID] [int] NULL,
  [DateAdded] [datetime] NULL,
  [DocumentType] [int] NULL,
  [UserProfileID] [int] NULL,
  [DocumentID] [int] NULL,
  [StaffApprovalPendingID] [int] NULL,
  [ApprovalStatus] [int] NULL,
  [UpdatedBy] [int] NULL,
  [Date] [datetime] NULL,
  [ApprovedBy] [int] NULL,
  [ApprovedDate] [datetime] NULL,
  [ApprComments] [varchar](8000) NULL,
  [ChangeDetail] [nvarchar](max) NULL,
  CONSTRAINT [PK__StaffDoc__5CF824A82EB26FCD] PRIMARY KEY CLUSTERED ([StaffDocumentID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO