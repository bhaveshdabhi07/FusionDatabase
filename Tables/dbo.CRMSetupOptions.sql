CREATE TABLE [dbo].[CRMSetupOptions] (
  [OptionSetupID] [int] IDENTITY,
  [Variable] [varchar](50) NULL,
  [Selected] [bit] NULL,
  [FormName] [varchar](50) NULL,
  CONSTRAINT [PK_CRMSetupOptions] PRIMARY KEY CLUSTERED ([OptionSetupID])
)
ON [PRIMARY]
GO