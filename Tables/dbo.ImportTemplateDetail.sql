CREATE TABLE [dbo].[ImportTemplateDetail] (
  [TemplateDetailID] [bigint] IDENTITY,
  [TemplateID] [bigint] NULL,
  [FieldFrom] [varchar](5000) NULL,
  [FieldTo] [varchar](5000) NULL,
  [FriendlyName] [varchar](5000) NULL,
  [Rank] [int] NULL
)
ON [PRIMARY]
GO