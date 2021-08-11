CREATE TABLE [dbo].[glpTask] (
  [TaskID] [int] IDENTITY NOT FOR REPLICATION,
  [TaskIDParent] [int] NULL,
  [DisplayName] [varchar](50) NULL,
  [FormName] [varchar](50) NULL,
  [ObjectKey] [varchar](100) NULL,
  [ObjectKeyVals] [varchar](100) NULL,
  [ValueRegistry] [varchar](100) NULL,
  [G1SQL] [varchar](100) NULL,
  [G1Value] [varchar](50) NULL,
  [IsG1] [tinyint] NULL,
  [Rank] [int] NULL,
  [Icon] [varchar](8000) NULL,
  [Hidden] [tinyint] NULL,
  [IsGLPTask] [bit] NULL CONSTRAINT [DF_glpTask_IsGLPTask] DEFAULT (1),
  [IsMainMenuTask] [bit] NULL CONSTRAINT [DF_glpTask_IsMainMenuTask] DEFAULT (0),
  [MainMenuImgKey] [varchar](50) NULL,
  [NavigationGroup] [varchar](255) NULL,
  CONSTRAINT [PK_glpTask] PRIMARY KEY CLUSTERED ([TaskID])
)
ON [PRIMARY]
GO