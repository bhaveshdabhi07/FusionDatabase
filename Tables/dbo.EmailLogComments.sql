CREATE TABLE [dbo].[EmailLogComments] (
  [Id] [int] IDENTITY,
  [LogID] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  [IsSentlog] [bit] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [ModifiedBy] [int] NULL,
  [DateModified] [datetime] NULL,
  CONSTRAINT [PK_EmailLogComments] PRIMARY KEY CLUSTERED ([Id])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO