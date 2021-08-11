CREATE TABLE [dbo].[Section_28] (
  [SectionID] [bigint] IDENTITY,
  [EntityID] [bigint] NOT NULL,
  [StartDate] [datetime] NULL,
  [EndDtae] [datetime] NULL,
  [UserID] [bigint] NULL,
  CONSTRAINT [PK_Section_28] PRIMARY KEY CLUSTERED ([SectionID])
)
ON [PRIMARY]
GO