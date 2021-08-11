CREATE TABLE [dbo].[DirectoryBranch] (
  [DirectoryBranchID] [int] IDENTITY,
  [EntityID] [int] NULL,
  [DirectoryID] [int] NULL,
  [PhysicalAdress] [varchar](300) NULL,
  [Poastaladdress] [varchar](300) NULL,
  [Switchboard] [varchar](20) NULL,
  [Fax] [varchar](20) NULL,
  [Email] [nvarchar](50) NULL,
  [Website] [varchar](50) NULL,
  [Title1] [varchar](10) NULL,
  [Mobile1] [varchar](20) NULL,
  [Email1] [varchar](20) NULL,
  [Title2] [varchar](10) NULL,
  [Mobile2] [varchar](20) NULL,
  [Email2] [nvarchar](50) NULL,
  [EntityContact1] [int] NULL,
  [EntityContact2] [int] NULL,
  [BrandNo] [varchar](50) NULL,
  CONSTRAINT [PK_DirectoryBranch] PRIMARY KEY CLUSTERED ([DirectoryBranchID])
)
ON [PRIMARY]
GO