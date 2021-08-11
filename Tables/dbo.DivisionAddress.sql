CREATE TABLE [dbo].[DivisionAddress] (
  [DivisionAddressID] [int] IDENTITY,
  [DivisionID] [int] NULL,
  [Address1] [varchar](250) NULL,
  [Address2] [varchar](250) NULL,
  [Address3] [varchar](250) NULL,
  [City] [varchar](250) NULL,
  [Region] [varchar](250) NULL,
  [Code] [varchar](250) NULL,
  [Country] [varchar](250) NULL,
  [State] [varchar](250) NULL,
  [Email] [varchar](250) NULL,
  [Fax] [varchar](250) NULL,
  [Tel] [varchar](250) NULL,
  CONSTRAINT [PK_DivisionAddress] PRIMARY KEY CLUSTERED ([DivisionAddressID])
)
ON [PRIMARY]
GO