CREATE TABLE [dbo].[SkillRequest] (
  [RequestID] [int] IDENTITY,
  [StaffID] [int] NULL,
  [SkillName] [varchar](2000) NULL,
  [Description] [varchar](4000) NULL,
  [SkillTypeID] [int] NULL,
  [Status] [varchar](100) NULL,
  [UpdatedBy] [int] NULL,
  [Comments] [varchar](max) NULL,
  CONSTRAINT [PK_SkillRequest] PRIMARY KEY CLUSTERED ([RequestID])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO