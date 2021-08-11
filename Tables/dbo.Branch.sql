CREATE TABLE [dbo].[Branch] (
  [BranchID] [varchar](6) NOT NULL,
  [BranchName] [varchar](50) NULL,
  [IsDefault] [tinyint] NULL,
  PRIMARY KEY CLUSTERED ([BranchID])
)
ON [PRIMARY]
GO