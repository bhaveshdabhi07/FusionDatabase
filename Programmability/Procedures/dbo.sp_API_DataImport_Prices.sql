SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
create procedure [dbo].[sp_API_DataImport_Prices] (
@Code varchar(255),
@Description varchar(255),
@PriceCategory varchar(255),
@Price money,
@ValidToDate datetime,
@ValidFromDate datetime
)
as 
print 'Importing this row here'
GO