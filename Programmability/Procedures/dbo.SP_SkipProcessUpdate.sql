SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE Procedure [dbo].[SP_SkipProcessUpdate]
AS

IF OBJECT_ID('tempdb..#Temp') IS NOT NULL
Drop Table #Temp


Declare @FormID INT = (SELECT formID FROM CustomFieldForms WHERE formName = 'frmJobStockItem')
Declare @CompleteteID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'Complete')
Declare @PendingID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'Pending')
Declare @InProcessID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'In Process')
Declare @OnHoldID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'On Hold')
DECLARE @WBEID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'Ready For invoicing WBE')
DECLARE @ReadyForInvoiceID INT = (Select TOP 1 LookupID FROM Lookup WHERE Class = 'ProjectState' AND Value = 'Ready for Invoice')
--DECLARE @TEMP AS TABLE
--(
--	ProjectID INT
--)

CREATE TABLE #Temp
(
ProjectID int
)

--set pending
UPDATE P Set ProjectStateID = @PendingID
FROM Projects P
LEFT JOIN JobTechnician JT
On Jt.ProjectID = P.ProjectID and JT.IsTechnician='true'
LEFT JOIN Staff S
On S.StaffID = JT.StaffID
WHERE ISNULL(P.IsjOB,0) = 1
AND ISNULL(P.Archived,0)  = 0
AND P.ProjectStateID <> @PendingID
And P.ProjectStateID <> @CompleteteID
AND P.ProjectStateID <> @OnHoldID
AND P.ProjectStateID <> @WBEID
AND P.ProjectStateID <> @ReadyForInvoiceID
And (CONVERT(DATE,P.CustomerDueDate) > CONVERT(DATE, GETDATE()) Or S.StaffID Is NULL)
And @PendingID Is Not NULL


--set in process
UPDATE P Set ProjectStateID = @InProcessID
FROM Projects P
LEFT JOIN JobTechnician JT
On Jt.ProjectID = P.ProjectID and JT.IsTechnician='true'
WHERE ISNULL(P.IsjOB,0) = 1
AND ISNULL(P.Archived,0)  = 0
AND P.ProjectStateID = @PendingID
And CONVERT(DATE,P.CustomerDueDate) <= CONVERT(DATE, GETDATE())
And JT.StaffID IN (SELECT StaffID FROM Staff)
And @InProcessID Is Not NULL

--carry over jobs (likely to cause shit)
UPDATE P
Set
DateStart = DATEADD(Day, 1, Datestart),
DateEnd = DATEADD(Day, 1, DateEnd)
FROM Projects P
LEFT JOIN JobTechnician JT
On Jt.ProjectID = P.ProjectID and JT.IsTechnician='true'
WHERE ISNULL(P.IsjOB,0) = 1
AND ISNULL(P.Archived,0)  = 0
AND P.ProjectStateID = @InProcessID
And CONVERT(DATE,DATEADD(DAY,0,P.DateStart)) < CONVERT(DATE, GETDATE())
And JT.StaffID IN (SELECT StaffID FROM Staff)
And @InProcessID Is Not NULL

--set completed
--now called @ReadyForInvoiceID, accounts will set completed
DECLARE @MinID INT = (SELECT MIN(P.ProjectID) FROM Projects P
						WHERE P.ProjectStateID <> @CompleteteID 
							AND ISNULL(P.IsjOB,0) = 1
							AND ISNULL(P.Archived,0)  = 0
							AND P.ProjectStateID <> @WBEID
							AND P.ProjectStateID <> @ReadyForInvoiceID
							AND P.ProjectStateID <> @PendingID
							AND P.ProjectStateID <> @OnHoldID)
DECLARE @MaxID INT = (SELECT MAX(P.ProjectID) FROM Projects P
						WHERE P.ProjectStateID <> @CompleteteID 
							AND ISNULL(P.IsjOB,0) = 1
							AND ISNULL(P.Archived,0)  = 0
							AND P.ProjectStateID <> @WBEID
							AND P.ProjectStateID <> @ReadyForInvoiceID
							AND P.ProjectStateID <> @PendingID
							AND P.ProjectStateID <> @OnHoldID)

;
With CTE As
(
Select TOP 30000
        P.ProjectID,
		Case WHEN ISNULL(CFV7.value,'') = '' THEN
			CASE CFV1.Value
			WHEN 'EX' THEN
			Case WHEN ISNULL(CFV2.value,'') <> '' AND  ISNULL(CFV3.value,'') <> '' AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'PLC' THEN
			Case WHEN ISNULL(CFV2.value,'') <> '' AND  ISNULL(CFV3.value,'') = '' AND ISNULL(CFV5.value,'') = 'Placement Complete' THEN 1 ELSE 0 END
			WHEN 'UPL' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') <> '' AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'REPO' THEN
			Case WHEN ISNULL(CFV2.value,'') <> '' AND  ISNULL(CFV3.value,'') <> '' AND ISNULL(CFV5.value,'') = '' THEN 1 ELSE 0 END
			WHEN 'OTTO_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'OTTO EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'HINO_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'Bakkie_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'IBC_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'DRUM_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'PPBags_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'OTFEL_EX' THEN
			Case WHEN ISNULL(CFV2.value,'') = '' AND  ISNULL(CFV3.value,'') = ''  AND  ISNULL(Js.ActQty,0) > 0 AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			WHEN 'DEL' THEN
			Case WHEN ISNULL(CFV8.value,'') <> '' AND ISNULL(CFV5.value,'') = 'Tipped' THEN 1 ELSE 0 END
			End 
		ELSE 1 END
		As UDFFlag
		,
		Case ISNULL(CASE WHEN CFV6.value = '' THEN 'No' ELSE CFV6.value END,'No')
					WHEN 'Yes' THEN
		Case WHEN P.[Signature] Is Not NULL And P.SignatureConsignors0 Is Not NULL And P.SignatureConsignors1 Is Not NULL And P.Signaturedrivers Is Not NULL THEN 1 ELSE 0 END
		WHEN 'No' THEN
		Case WHEN P.[Signature] Is Not NULL THEN 1 ELSE 0 END
		End As SigFlag,
		JS.LineID
FROM Projects P
LEFT JOIN Job_Stock JS
On JS.ProjectID = P.ProjectID
LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'SO Type' AND FormName = @FormID)) CFV1
On CFV1.EntityID = JS.LineID
--And CFV1.CustomForm = @FormID
--And CFV1.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'SO Type' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Bin Dropped' AND FormName = @FormID)) CFV2
On CFV2.EntityID = JS.LineID
--And CFV2.CustomForm = @FormID
--And CFV2.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Bin Dropped' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Bin Lifted' AND FormName = @FormID)) CFV3
On CFV3.EntityID = JS.LineID
--And CFV3.CustomForm = @FormID
--And CFV3.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Bin Lifted' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'QTY DONE' AND FormName = @FormID)) CFV4
On CFV4.EntityID = JS.LineID
--And CFV4.CustomForm = @FormID
--And CFV4.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'QTY DONE' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Status' AND FormName = @FormID)) CFV5
On CFV5.EntityID = JS.LineID
--And CFV5.CustomForm = @FormID
--And CFV5.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Status' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Manifest Required' AND FormName = @FormID)) CFV6
On CFV6.EntityID = JS.LineID
--And CFV6.CustomForm = @FormID
--And CFV6.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Manifest Required' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'No Service' AND FormName = @FormID)) CFV7
On CFV7.EntityID = JS.LineID
--And CFV7.CustomForm = @FormID
--And CFV7.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'No Service' AND FormName = @FormID)

LEFT JOIN (Select * From CustomFieldValues Where CustomForm = @FormID AND CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Weight - Unit of Measure (Tons)' AND FormName = @FormID)) CFV8
On CFV8.EntityID = JS.LineID
--And CFV8.CustomForm = @FormID
--And CFV8.CustomFieldID = (Select CustomFieldID From CustomFields WHERE FieldName = 'Weight - Unit of Measure (Tons)' AND FormName = @FormID)

WHERE P.ProjectStateID <> @CompleteteID 
	AND ISNULL(P.IsjOB,0) = 1
	AND ISNULL(P.Archived,0)  = 0
	AND P.ProjectStateID <> @WBEID
	AND P.ProjectStateID <> @ReadyForInvoiceID
	AND P.ProjectStateID <> @PendingID
	AND P.ProjectStateID <> @OnHoldID

	AND P.ProjectID >= @MinID
	AND P.ProjectID <= @MaxID
)


INSERT INTO #Temp
Select
	ProjectID
FROM
(
	Select
		ProjectID,
		COUNT(LineID) As CLine,
		SUM(UDFFlag) As UDFFlag,
		  SUM(SigFlag) As SigFlag
	FROM CTE
	GROUP BY projectID
) A
WHERE A.CLine > 0 And
A.CLine = A.UDFFlag And
            A.CLine = A.SigFlag


--no longer set complete, but now @ReadyForInvoiceID
UPDATE Projects Set ProjectStateID = @ReadyForInvoiceID,
DateCompleted = GETDATE(),
TempID = 0
WHERE ProjectID In (SELECT ProjectID FROm #Temp)




INSERT INTO Messaging(SendEmail, SendTo, SentFrom, MessageSubject, MessageBody, DateCreated, SendViaService)
SELECT 
	1,
	EM.Email,
	'Jobs@SkipWaste.co.za',
	'Job ' + CONVERT(VARCHAR,T.ProjectID) + ' has been updated',
	REPLACE(
	REPLACE(
	REPLACE(
	REPLACE(
	REPLACE(
	REPLACE(
	REPLACE(
	REPLACE('
			<table align="center" border="0" cellpadding="1" cellspacing="0" style="width:100%">
				<tbody>
					<tr>
						<td colspan="2" rowspan="1" style="text-align:center; width:40%">
						<p style="text-align:left"><span style="font-size:16px"><em><strong><span style="font-family:Verdana,Geneva,sans-serif">Consolidated&nbsp;Waste (Pty) Ltd t/a SKIPWASTE - <span style="color:#02075d">Job Notification </span></strong></em></span></p>
						</td>
						<td rowspan="2" style="text-align:right; width:70%"><span style="font-size:12px"><img alt="" src="http://images.fusioncloud.co.za/SKIPWASTE/Logo.jpg" style="height:116px; width:220px" /></span></td>
					</tr>
					<tr>
						<td style="width:40%">
						<p><span style="font-size:12px"><span style="font-family:Verdana,Geneva,sans-serif">Vat No. 4880131711 | Reg No. 1990/007309/07<br />
						PO BOX 682 Honeydew 2040</span><br />
						<span style="font-family:Verdana,Geneva,sans-serif">Tel No. +27 11 699 1000<br />
						Fax.086 504 9561<br />
						Email: orders@skipwaste.co.za<br />
						www.skipwaste.co.za</span></span></p>
						</td>
						<td style="text-align:center; width:30%">&nbsp;</td>
					</tr>
				</tbody>
			</table>

			<table border="0" cellpadding="1" cellspacing="0" style="width:100%">
				<tbody>
					<tr>
						<td colspan="6" style="background-color:#02075d; border-color:#cccccc; text-align:center; width:20%"><span style="color:#ffffff"><span style="font-size:14px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>DELIVERY NOTE&nbsp;</strong></span></span><br />
						<span style="font-size:12px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>{JobID}</strong></span></span></span></td>
					</tr>
					<tr>
						<td colspan="3" style="width:20%">&nbsp;</td>
						<td style="text-align:right; width:20%">&nbsp;</td>
						<td colspan="2" style="text-align:right; width:30%">&nbsp;</td>
					</tr>
					<tr>
						<td colspan="3" rowspan="1" style="width:20%"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>CUSTOMER:&nbsp;</strong>{Company}</span></span></td>
						<td colspan="3" rowspan="1" style="text-align:right; width:20%"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>DATE:&nbsp;</strong>{docdate}</span></span></td>
					</tr>
					<tr>
						<td colspan="3" rowspan="1" style="width:20%"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>SITE PHYSICAL ADDRESS:&nbsp;</strong>{Address}</span></span></td>
						<td colspan="3" rowspan="1" style="text-align:right; width:20%"><span style="font-size:10px"><strong><span style="font-family:Verdana,Geneva,sans-serif">FLEET NUMBER:&nbsp;</span></strong><span style="font-family:Verdana,Geneva,sans-serif">{Technician}</span></span></td>
					</tr>
					<tr>
						<td colspan="3" style="width:20%"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>SO NO:&nbsp;</strong>{JobCode}</span></span></td>
						<td colspan="3" style="text-align:right; width:20%"><span style="font-size:10px"><strong><span style="font-family:Verdana,Geneva,sans-serif">JOB STATUS:&nbsp;<span style="color:#02075d">{Status}</span></span></strong></span></td>
					</tr>
					<tr>
						<td rowspan="1" style="width:20%">&nbsp;</td>
						<td rowspan="1" style="width:20%">&nbsp;</td>
						<td colspan="2" style="width:20%">&nbsp;</td>
						<td colspan="2" style="width:30%">&nbsp;</td>
					</tr>
					<tr>
						<td colspan="6" style="text-align:center; width:20%"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>{trQuoteItem}</strong></span></span></td>
					</tr>
					<tr>
						<td colspan="6" style="width:20%">&nbsp;</td>
					</tr>

					</tr>
					<tr>
						<td colspan="6" style="text-align:center"><span style="font-size:10px"><span style="font-family:Verdana,Geneva,sans-serif"><strong>THE WASTE COMPANY OF THE FUTURE&nbsp;</strong></span></span></td>
					</tr>
							<tr>
						<td colspan="6" style="text-align:center">&nbsp;</td>
					</tr>
				</tbody>
			</table>

		<p>&nbsp;</p>
	','{JobID}',T.ProjectID)
	,'{Company}',ISNULL(E.Company,''))
	,'{docdate}',CONVERT(VARCHAR,ISNULL(P.DateCompleted,GETDATE()),111))
	,'{Address}',ISNULL(JA.Address1,'') + ' ' + ISNULL(JA.Address2,'') + ' ' + ISNULL(JA.City,'') + ' ' + ISNULL(JA.Code,''))
	,'{Technician}',ISNULL(S.Firstname,'') + ' ' + ISNULL(S.Surname,''))
	,'{JobCode}', ISNULL(P.JobCode,''))
	,'{Status}',ISNULL(L.Value,''))
	,'{trQuoteItem}','')
	,
	GETDATE(),
	1
FROM #Temp T
CROSS JOIN  (SELECT 'melody@skipwaste.co.za' AS email) EM
LEFT JOIN Projects P
	ON P.ProjectID = T.ProjectID
LEFT JOIN Entity E
	On E.EntityID = P.EntityID
LEFT JOIN Lookup L
	ON L.LookupID = P.ProjectStateID
LEFT JOIN JobAddress JA
	ON JA.ProjectID = P.ProjectID
LEFT JOIN JobTechnician JT
	On Jt.ProjectID = P.ProjectID and JT.IsTechnician='true'
LEFT JOIN Staff S
	On S.StaffID = JT.StaffID
GO