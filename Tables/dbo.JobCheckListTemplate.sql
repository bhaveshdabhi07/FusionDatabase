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
  [PassedProcessFlowID] [int] NULL,
  [FailedProcessFlowID] [int] NULL,
  CONSTRAINT [PK_JobCheckListTemplate] PRIMARY KEY CLUSTERED ([JobCheckListTemplateId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO

ALTER TABLE [dbo].[JobCheckListTemplate]
  ADD CONSTRAINT [FK_JobCheckListTemplate_ProcessFlow] FOREIGN KEY ([PassedProcessFlowID]) REFERENCES [dbo].[ProcessFlow] ([ProcessFlowID])
GO

ALTER TABLE [dbo].[JobCheckListTemplate]
  ADD CONSTRAINT [FK_JobCheckListTemplate_ProcessFlow1] FOREIGN KEY ([FailedProcessFlowID]) REFERENCES [dbo].[ProcessFlow] ([ProcessFlowID])
GO