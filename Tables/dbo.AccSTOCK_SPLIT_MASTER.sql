CREATE TABLE [dbo].[AccSTOCK_SPLIT_MASTER] (
  [DocID] [int] IDENTITY,
  [Source] [varchar](100) NULL,
  [SourceLineID] [bigint] NULL,
  [DocStatus] [varchar](50) NULL,
  [DateCompleted] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [StaffID] [int] NULL,
  [TypeID] [int] NULL
)
ON [PRIMARY]
GO