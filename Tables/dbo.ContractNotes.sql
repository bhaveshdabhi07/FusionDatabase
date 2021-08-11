CREATE TABLE [dbo].[ContractNotes] (
  [NoteID] [int] IDENTITY NOT FOR REPLICATION,
  [ContractID] [int] NULL,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [NoteTypeID] [int] NULL,
  [DivID] [int] NULL,
  [Date] [datetime] NULL,
  [Subject] [varchar](50) NULL,
  [Description] [varchar](1000) NULL,
  [Notes] [varchar](1000) NULL,
  [createbyid] [int] NULL,
  [ModifiedByid] [int] NULL,
  [PipelineID] [int] NULL
)
ON [PRIMARY]
GO