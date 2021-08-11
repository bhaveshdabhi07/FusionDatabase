CREATE TABLE [dbo].[SystemEnhancement] (
  [EnhancementID] [int] IDENTITY,
  [UserModuleID] [int] NULL,
  [UserSubModuleID] [int] NULL,
  [ImageName] [varchar](800) NULL,
  [ImageLink] [varchar](800) NULL,
  [DisplayOrder] [int] NULL,
  [Version] [varchar](50) NULL,
  CONSTRAINT [PK_ModuleEnhancement] PRIMARY KEY CLUSTERED ([EnhancementID])
)
ON [PRIMARY]
GO