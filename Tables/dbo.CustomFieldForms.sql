CREATE TABLE [dbo].[CustomFieldForms] (
  [formID] [int] IDENTITY,
  [DisplayName] [varchar](100) NULL,
  [formName] [varchar](255) NULL,
  [isActive] [bit] NULL,
  CONSTRAINT [PK_CustomFieldForms] PRIMARY KEY CLUSTERED ([formID])
)
ON [PRIMARY]
GO