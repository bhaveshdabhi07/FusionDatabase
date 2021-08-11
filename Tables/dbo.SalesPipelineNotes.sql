CREATE TABLE [dbo].[SalesPipelineNotes] (
  [PipelineNoteID] [int] IDENTITY NOT FOR REPLICATION,
  [PipelineID] [int] NULL,
  [Notes] [varchar](1000) NULL,
  [Date] [datetime] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [NotetypeID] [int] NULL,
  [DivID] [int] NULL,
  [Subject] [varchar](50) NULL,
  [Description] [varchar](1000) NULL,
  [CreatebyID] [int] NULL,
  [ModifiedByID] [int] NULL,
  CONSTRAINT [PK_SalesPipelineNotes] PRIMARY KEY CLUSTERED ([PipelineNoteID])
)
ON [PRIMARY]
GO