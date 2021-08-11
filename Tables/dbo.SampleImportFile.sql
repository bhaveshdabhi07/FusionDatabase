CREATE TABLE [dbo].[SampleImportFile] (
  [SampleID] [int] IDENTITY,
  [Page] [varchar](500) NULL,
  [Filename] [varchar](5000) NULL,
  [Filepath] [varchar](5000) NULL,
  [AddedBy] [int] NULL,
  [DateAdded] [datetime] NULL,
  [UpdatedBy] [int] NULL,
  [DateUpdated] [datetime] NULL,
  CONSTRAINT [PK_SampleImportFile] PRIMARY KEY CLUSTERED ([SampleID])
)
ON [PRIMARY]
GO