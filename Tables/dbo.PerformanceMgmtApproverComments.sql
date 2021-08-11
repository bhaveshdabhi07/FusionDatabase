CREATE TABLE [dbo].[PerformanceMgmtApproverComments] (
  [CommentID] [int] IDENTITY,
  [ContractID] [int] NULL,
  [NavID] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  CONSTRAINT [PK_PerformanceMgmtApproverComments] PRIMARY KEY CLUSTERED ([CommentID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO