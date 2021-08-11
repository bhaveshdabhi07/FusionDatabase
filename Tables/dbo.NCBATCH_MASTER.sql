CREATE TABLE [dbo].[NCBATCH_MASTER] (
  [BatchID] [int] NOT NULL,
  [UserName] [varchar](50) NULL,
  [PassWord] [varchar](50) NULL,
  [Pin] [int] NULL,
  [Instruction] [varchar](50) NULL,
  [ActionDate] [datetime] NULL,
  [IsSent] [bit] NULL,
  [SendDate] [datetime] NULL
)
ON [PRIMARY]
GO