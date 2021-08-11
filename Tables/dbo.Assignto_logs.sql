CREATE TABLE [dbo].[Assignto_logs] (
  [AssignToLogID] [int] IDENTITY,
  [DocID] [int] NULL,
  [Module] [varchar](50) NULL,
  [OldAssignToID] [int] NULL,
  [NewAssignToID] [int] NULL,
  [ChangedBy] [int] NULL,
  [DateChanged] [datetime] NULL,
  CONSTRAINT [PK_Assignto_logs] PRIMARY KEY CLUSTERED ([AssignToLogID])
)
ON [PRIMARY]
GO