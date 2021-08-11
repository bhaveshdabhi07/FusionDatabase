CREATE TABLE [dbo].[Installation] (
  [Version] [float] NULL,
  [Path] [varchar](255) COLLATE Latin1_General_CI_AS NULL,
  [Stream] [image] NULL,
  [Active] [bit] NULL
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO