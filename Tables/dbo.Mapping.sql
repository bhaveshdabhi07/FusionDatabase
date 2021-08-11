CREATE TABLE [dbo].[Mapping] (
  [MappingID] [bigint] IDENTITY,
  [OriginalID] [bigint] NULL,
  [OriginalClass] [varchar](255) NULL,
  [MappedToID1] [bigint] NULL,
  [MappedToID2] [bigint] NULL,
  [MappedToID3] [bigint] NULL,
  CONSTRAINT [PK_Mapping] PRIMARY KEY CLUSTERED ([MappingID])
)
ON [PRIMARY]
GO