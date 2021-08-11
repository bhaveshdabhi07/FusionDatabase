CREATE TABLE [dbo].[EntityContactEmailDocs] (
  [EmailDocumentID] [int] IDENTITY NOT FOR REPLICATION,
  [EntityID] [int] NULL,
  [EntityContactID] [int] NULL,
  [Name] [nvarchar](300) NULL,
  [Path] [nvarchar](500) NULL,
  [DocTypeID] [int] NULL,
  [Keywords] [varchar](200) NULL,
  [ModuleID] [int] NULL,
  [PipelineID] [int] NULL,
  [DocSubID] [int] NULL,
  [staffid] [int] NULL,
  [learnerid] [int] NULL,
  [CourseID] [int] NULL,
  [LinkedCostEstimateDetailID] [int] NULL,
  [UserID] [int] NULL,
  CONSTRAINT [PK_EntityContactEmailDocs] PRIMARY KEY CLUSTERED ([EmailDocumentID])
)
ON [PRIMARY]
GO