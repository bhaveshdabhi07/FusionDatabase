CREATE TABLE [dbo].[ContractNoteMapping] (
  [ContractNoteLinkID] [int] IDENTITY,
  [NoteID] [int] NULL,
  [ContractTypeID] [int] NULL,
  [OccLevelID] [int] NULL,
  [OccCatID] [int] NULL,
  [Year] [int] NULL,
  CONSTRAINT [PK_ContractNoteMapping] PRIMARY KEY CLUSTERED ([ContractNoteLinkID])
)
ON [PRIMARY]
GO