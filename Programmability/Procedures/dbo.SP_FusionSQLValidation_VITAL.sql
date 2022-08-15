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
--ID int IDENTITY (1,1) NOT NULL,
AccountNum nvarchar(4000),
ReportCat nvarchar(4000),
PONum nvarchar(4000),
[Date] datetime,
Code nvarchar(4000),
[Description] nvarchar(4000),
Comments nvarchar(4000),
Divisions nvarchar(4000),
PayRun nvarchar(4000),
QTY nvarchar(4000),
Price nvarchar(4000),
--SubTotal nvarchar(4000),
--PriceIncl nvarchar(4000),
ErrorComment nvarchar(4000)
)

DECLARE @ErrorCount int = 0

--Validate Customers
Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
FS.Code,
FS.Description,
FS.Comments,
FS.PayRun,
FS.QTY,
FS.Price,
'Customer does not exist, or Customer is not linked to Division'
From VitalInvoiceImport FS
Left Join (Select E.accountnum, E.EntityID, L.Value as [Division] From Entity E Left Join EntityDivision ED ON E.EntityID = ED.EntityID Left Join Lookup L ON ED.DivisionID = L.LookupID Where ISNULL(IsSupplier,0) = 0) E
ON FS.AccountNum = E.accountnum AND E.Division = FS.Divisions
--Left Join (Select * From Lookup where Class = 'Divisions') ED
--ON FS.Divisions = ED.Value
--Left Join EntityDivision EDD
--ON E.EntityID = EDD.EntityID AND ED.LookupID = EDD.DivisionID
Where E.EntityID IS NULL


Delete FS From VitalInvoiceImport FS
Left Join (Select E.accountnum, E.EntityID, L.Value as [Division] From Entity E Left Join EntityDivision ED ON E.EntityID = ED.EntityID Left Join Lookup L ON ED.DivisionID = L.LookupID Where ISNULL(IsSupplier,0) = 0) E
ON FS.AccountNum = E.accountnum AND E.Division = FS.Divisions
--Left Join (Select * From Lookup where Class = 'Divisions') ED
--ON FS.Divisions = ED.Value
--Left Join EntityDivision EDD
--ON E.EntityID = EDD.EntityID AND ED.LookupID = EDD.DivisionID
Where E.EntityID IS NULL

--Validate Division
Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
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
Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
FS.Code,
FS.Description,
FS.Comments,
FS.PayRun,
FS.QTY,
FS.Price,
'Report Cat does not exist'
From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'GLReportCategory') E
ON FS.ReportCat = E.Value
Where E.LookupID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select * From Lookup where Class = 'GLReportCategory') E
ON FS.ReportCat = E.Value
Where E.LookupID IS NULL

--Validate Stock Code
Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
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
AND FS.Code <> 'Comment'

Delete FS From VitalInvoiceImport FS
Left Join (Select StockID, StockCode, StockDescription From AccStock UNION ALL Select GL.GLCodeID, Convert(varchar,GL.GLCode), L.VAlue From AccGLCode GL Left Join Lookup L ON GL.GLCategoryID = L.LookupID) E
ON FS.Code = E.StockCode
Where E.StockID IS NULL
AND FS.Code <> 'Comment'


--Validate PayRun
Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
FS.Code,
FS.Description,
FS.Comments,
FS.PayRun,
FS.QTY,
FS.Price,
'PayRun does not exist'
From VitalInvoiceImport FS
Left Join (Select ProjectID, PRojectNum, ProjectName From Projects) P
ON FS.Payrun = P.ProjectName
Where p.ProjectID IS NULL

Delete FS From VitalInvoiceImport FS
Left Join (Select ProjectID, PRojectNum, ProjectName From Projects) P
ON FS.Payrun = P.ProjectName
Where p.ProjectID IS NULL

SET @ErrorCount = (Select Count(*) From FusionSQLValidation)

IF (@ErrorCount > 0)
BEGIN

Insert Into FusionSQLValidation (Divisions,AccountNum, ReportCat, PONUm, [Date], Code, Description, Comments, PayRun, QTY, Price, ErrorComment)
Select
FS.Divisions,
FS.AccountNum,
FS.ReportCat,
FS.PONum,
FS.[Date],
FS.Code,
FS.Description,
FS.Comments,
FS.PayRun,
FS.QTY,
FS.Price,
'No Errors Found'
From VitalInvoiceImport FS

Delete From VitalInvoiceImport

Insert Into Messaging (SendEmail, SendSMS, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated, SendViaService, CreatedByUserID)
Select
1,
0,
'antoinette@stafflog.co.za;opsadmin@stafflog.co.za;avril@stafflog.co.za',
'',
'EDI Import File failed',
'Certain Validation failed on the EDI, please navigate to the EDI file location and open the File in the ErrorFiles folder',
GetDate(),
1,
1

END


Select
--Convert(Nvarchar(max),ID) as [ID],
AccountNum,
ReportCat,
PONum,
[Date],
Code,
Description,
Comments,
Divisions,
PayRun,
QTY,
Price,
ErrorComment

From FusionSQLValidation
GO