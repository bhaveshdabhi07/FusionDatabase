CREATE TABLE [dbo].[Review] (
  [ReviewMainID] [int] IDENTITY,
  [ReviewName] [varchar](500) NULL,
  [ReviewPeriodID] [int] NULL,
  [Createdby] [int] NULL,
  [Datecreated] [datetime] NULL,
  [LastModified] [datetime] NULL,
  [Modifiedby] [int] NULL,
  [StartDate] [datetime] NULL,
  [EndDate] [datetime] NULL,
  [Source] [varchar](50) NULL,
  [ReviewStatus] [varchar](255) NULL,
  [TemplateType] [varchar](500) NULL,
  [ReviewType] [varchar](100) NULL,
  CONSTRAINT [PK_Review] PRIMARY KEY CLUSTERED ([ReviewMainID])
)
ON [PRIMARY]
GO