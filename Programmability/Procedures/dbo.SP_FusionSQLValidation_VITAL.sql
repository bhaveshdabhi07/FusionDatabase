SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_FusionSQLValidation_VITAL]
AS


--Validation Script
IF EXISTS (Select * From sys.objects where Object_ID = OBJECT_ID(N'dbo.FusionSQLValidation') AND Type in (N'U'))
BEGIN
Drop Table dbo.FusionSQLValidation
END

CREATE TABLE FusionSQLValidation
(
	ID int IDENTITY (1,1) NOT NULL,
	Division nvarchar(4000),
	AccountNum nvarchar(4000),
	ReportCat nvarchar(4000),
	Code nvarchar(4000),
	[Description] nvarchar(4000),
	Comments nvarchar(4000),
	PayRun nvarchar(4000),
	QTY nvarchar(4000),
	Price nvarchar(4000),
	SubTotal nvarchar(4000),
	PriceIncl nvarchar(4000),
	ErrorComment nvarchar(4000)
)

--Validate Customers
Insert Into FusionSQLValidation (Division,AccountNum, ReportCat, Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select 
	FS.Divisions,
	FS.AccountNum, 
	FS.ReportCat,
	FS.Code,
	FS.Description,
	FS.Comments,
	FS.PayRun,
	FS.QTY,
	FS.Price,
	'Customer does not exist'
From VitalInvoiceImport FS
Left Join (Select * From Entity Where ISNULL(IsSupplier,0) = 0) E
ON FS.AccountNum = E.accountnum
Where E.EntityID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select * From Entity Where ISNULL(IsSupplier,0) = 0) E
ON FS.AccountNum = E.accountnum
Where E.EntityID IS NULL

--Validate Division
Insert Into FusionSQLValidation (Division,AccountNum, ReportCat, Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select 
	FS.Divisions,
	FS.AccountNum, 
	FS.ReportCat,
	FS.Code,
	FS.Description,
	FS.Comments,
	FS.PayRun,
	FS.QTY,
	FS.Price,
	'Division does not exist'
From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'Divisions') E
ON FS.Divisions = E.Value
Where E.LookupID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'Divisions') E
ON FS.Divisions = E.Value
Where E.LookupID IS NULL


--Validate Report Cat
Insert Into FusionSQLValidation (Division,AccountNum, ReportCat, Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select 
	FS.Divisions,
	FS.AccountNum, 
	FS.ReportCat,
	FS.Code,
	FS.Description,
	FS.Comments,
	FS.PayRun,
	FS.QTY,
	FS.Price,
	'Report Cat does not exist'
From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'GLReportCategory') E
ON FS.Divisions = E.Value
Where E.LookupID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'GLReportCategory') E
ON FS.ReportCat = E.Value
Where E.LookupID IS NULL

--Validate Stock Code
Insert Into FusionSQLValidation (Division,AccountNum, ReportCat, Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select 
	FS.Divisions,
	FS.AccountNum, 
	FS.ReportCat,
	FS.Code,
	FS.Description,
	FS.Comments,
	FS.PayRun,
	FS.QTY,
	FS.Price,
	'Code does not exist'
From VitalInvoiceImport FS
Left Join (Select StockID, StockCode, StockDescription From AccStock UNION ALL Select GL.GLCodeID, Convert(varchar,GL.GLCode), L.VAlue From AccGLCode GL Left Join Lookup L ON GL.GLCategoryID = L.LookupID) E
ON FS.Code = E.StockCode
Where E.StockID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select StockID, StockCode, StockDescription From AccStock UNION ALL Select GL.GLCodeID, Convert(varchar,GL.GLCode), L.VAlue From AccGLCode GL Left Join Lookup L ON GL.GLCategoryID = L.LookupID) E
ON FS.Code = E.StockCode
Where E.StockID IS NULL


--Validate PayRun
Insert Into FusionSQLValidation (Division,AccountNum, ReportCat, Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select 
	FS.Divisions,
	FS.AccountNum, 
	FS.ReportCat,
	FS.Code,
	FS.Description,
	FS.Comments,
	FS.PayRun,
	FS.QTY,
	FS.Price,
	'PayRun does not exist'
From VitalInvoiceImport FS
Left Join (Select ProjectID, PRojectNum, ProjectName From Projects) P
ON FS.Payrun = P.ProjectNum
Where p.ProjectID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select ProjectID, PRojectNum, ProjectName From Projects) P
ON FS.Payrun = P.ProjectNum
Where p.ProjectID IS NULL


Select 
	Convert(Nvarchar(max),ID) as [ID], 
	Division,
	AccountNum, 
	ReportCat,
	Code,
	Description,
	Comments, 
	PayRun,
	QTY,
	Price,
	ErrorComment

From FusionSQLValidation
GO