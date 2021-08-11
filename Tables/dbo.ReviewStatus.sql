CREATE TABLE [dbo].[ReviewStatus] (
  [ID] [int] IDENTITY,
  [ReviewID] [int] NULL,
  [StaffID] [int] NULL,
  [ReviewerID] [int] NULL,
  [Status] [varchar](50) NULL,
  [DateAdded] [datetime] NULL,
  [Comments] [varchar](100) NULL,
  CONSTRAINT [PK_ReviewStatus] PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO