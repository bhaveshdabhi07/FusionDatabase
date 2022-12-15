CREATE TABLE [dbo].[DataImportConfigFieldValidationRules] (
  [ValidationRuleId] [bigint] IDENTITY,
  [Disabled] [bit] NULL,
  [RunOrder] [int] NULL,
  [RuleSQL] [ntext] NULL,
  [ErrorMessage] [nvarchar](500) NULL,
  [ImportFieldID] [bigint] NULL,
  CONSTRAINT [PK_DataImportConfigFieldValidationRules] PRIMARY KEY CLUSTERED ([ValidationRuleId])
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO