SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE procedure [dbo].[spDynamicReport] (@FromDate date, @ContanerIds varchar(max), @DocIds varchar(MAX), @userId int)
as
select top 10 Convert(varchar(8000),DD.LineID)	as [Field1],
Convert(varchar(8000),DD.DocID)  as [Field2],
Convert(varchar(8000),DD.Qty) as [Field3],
Convert(varchar(8000),DD.StockDescription) as [Field4],
Convert(varchar(8000),DD.AssetID) as [Field5],
Convert(varchar(8000),NULL) as [Field6],
Convert(varchar(8000),NULL) as [Field7],
Convert(varchar(8000),NULL) as [Field8],
Convert(varchar(8000),NULL) as [Field9],
Convert(varchar(8000),NULL) as [Field10],
Convert(varchar(8000),NULL) as [Field11],
Convert(varchar(8000),NULL) as [Field12]
From DEBTOR_DETAIL DD
GO