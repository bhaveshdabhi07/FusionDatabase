CREATE TABLE [dbo].[Contact] (
  [ContactID] [int] IDENTITY,
  [ContactFirstname] [varchar](50) NULL,
  [ContactLastname] [varchar](50) NULL,
  [ContactEmail] [varchar](200) NULL,
  PRIMARY KEY CLUSTERED ([ContactID])
)
ON [PRIMARY]
GO