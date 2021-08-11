CREATE TABLE [dbo].[Wizard] (
  [WizardID] [int] IDENTITY,
  [Page] [nvarchar](50) NULL,
  [ControlID] [nvarchar](50) NULL,
  [Text] [nvarchar](4000) NULL,
  [WizardOrder] [int] NULL,
  [Status] [bit] NULL,
  [ControlName] [nvarchar](100) NULL,
  CONSTRAINT [PK_Wizard] PRIMARY KEY CLUSTERED ([WizardID])
)
ON [PRIMARY]
GO