CREATE TABLE [dbo].[StatusAttribute] (
  [StatusAttributeID] [int] IDENTITY,
  [ForeignID] [int] NOT NULL,
  [Intials] [nvarchar](10) NULL,
  [Color] [nvarchar](20) NULL,
  CONSTRAINT [PK_StatusAttribute] PRIMARY KEY CLUSTERED ([StatusAttributeID])
)
ON [PRIMARY]
GO