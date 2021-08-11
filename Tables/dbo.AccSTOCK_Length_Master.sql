CREATE TABLE [dbo].[AccSTOCK_Length_Master] (
  [DocID] [bigint] IDENTITY,
  [SourceLineID] [bigint] NULL,
  [Source] [varchar](50) NULL,
  [DocStatus] [varchar](50) NULL,
  [DateCompleted] [datetime] NULL,
  [DateCreated] [datetime] NULL,
  [CreatedBy] [int] NULL,
  CONSTRAINT [PK_AccSTOCK_Length_Master] PRIMARY KEY CLUSTERED ([DocID])
)
ON [PRIMARY]
GO