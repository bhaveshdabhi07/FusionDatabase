CREATE TABLE [dbo].[PublicHoliday] (
  [PublicHolidayID] [int] IDENTITY NOT FOR REPLICATION,
  [Description] [nvarchar](255) NULL,
  [Date] [datetime] NULL,
  [CompanyOpen] [bit] NULL,
  [thisYear] [bit] NULL,
  [CountryID] [int] NULL,
  [IsOptional] [bit] NULL,
  [IsWorkDay] [bit] NULL,
  CONSTRAINT [PK_PublicHoliday] PRIMARY KEY CLUSTERED ([PublicHolidayID])
)
ON [PRIMARY]
GO