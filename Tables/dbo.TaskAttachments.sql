CREATE TABLE [dbo].[TaskAttachments] (
  [TaskID] [int] NULL,
  [FileName] [varchar](4000) NULL,
  [Task_File_ID] [int] IDENTITY,
  PRIMARY KEY CLUSTERED ([Task_File_ID])
)
ON [PRIMARY]
GO