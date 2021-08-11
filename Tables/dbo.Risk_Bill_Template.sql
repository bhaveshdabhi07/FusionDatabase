CREATE TABLE [dbo].[Risk_Bill_Template] (
  [BillTemplateID] [bigint] IDENTITY,
  [TemplateName] [varchar](500) NULL,
  [ValidFrom] [datetime] NULL,
  [ValidTo] [datetime] NULL,
  [CreatedBy] [int] NULL,
  [DateCreated] [datetime] NULL,
  [AssessmentTypeID] [int] NULL,
  CONSTRAINT [PK_Risk_Bill_Template] PRIMARY KEY CLUSTERED ([BillTemplateID])
)
ON [PRIMARY]
GO