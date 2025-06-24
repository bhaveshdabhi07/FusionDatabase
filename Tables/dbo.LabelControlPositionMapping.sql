CREATE TABLE [dbo].[LabelControlPositionMapping] (
  [LabelControlID] [int] IDENTITY,
  [LabelID] [int] NULL,
  [UserlevelID] [int] NULL,
  [TypeID] [int] NULL,
  [Position] [int] NULL,
  [ColumnNo] [int] NULL,
  CONSTRAINT [PK_LabelControlPositionMapping] PRIMARY KEY CLUSTERED ([LabelControlID])
)
ON [PRIMARY]
GO