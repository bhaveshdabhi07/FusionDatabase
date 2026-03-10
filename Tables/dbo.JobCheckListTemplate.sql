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
  [IsForceComment] [bit] NOT NULL CONSTRAINT [DF_JobCheckListTemplate_IsForceComment] DEFAULT (0),
  [IsAppRequireImage] [bit] NULL,
  [PassedStatusID] [int] NULL,
  [FailedStatusID] [int] NULL,
  [IsRequiresDocumentUpload] [bit] NOT NULL DEFAULT (0),
  [IsForceProjectDates] [bit] NOT NULL DEFAULT (0),
  CONSTRAINT [PK_JobCheckListTemplate] PRIMARY KEY CLUSTERED ([JobCheckListTemplateId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO