CREATE TABLE [dbo].[JobCheckListTemplate] (
  [JobCheckListTemplateId] [int] IDENTITY,
  [ModuleName] [nvarchar](max) NULL,
  [ModuleTypeId] [int] NULL,
  [Questions] [nvarchar](max) NULL,
  [checklistTypeID] [int] NULL,
  [Comments] [nvarchar](max) NULL,
  [IsRequireCompletion] [bit] NULL,
  [ActionBoardID] [int] NULL,
  [TypeID] [int] NULL,
  [SubTypeID] [int] NULL,
  [StatusID] [int] NULL,
  [Order] [int] NULL,
  [IsForceComment] [bit] NULL,
  CONSTRAINT [PK_JobCheckListTemplate] PRIMARY KEY CLUSTERED ([JobCheckListTemplateId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO