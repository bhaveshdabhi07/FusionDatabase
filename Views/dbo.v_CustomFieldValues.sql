SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE VIEW [dbo].[v_CustomFieldValues]
AS
SELECT DISTINCT
	CFV.CustomFieldID
	,CF.FieldName
	,CF.FieldType
	,CF.ControlType
	,CF.ListItems
	,CF.DefaultVal
	,CF.FieldDescription
	,CFV.CustomForm AS CustomFormID
	,CFF.FormName
	,CFV.CustomFieldValueID
	,CFV.EntityID
	,CFV.Value
	,CFV.isText
	,CFV.isList
	,CFV.[isDate]
	,CFV.isQF
FROM CustomFieldValues CFV
LEFT JOIN CustomFieldForms CFF ON CFF.FormID = CFV.CustomForm
LEFT JOIN CustomFields CF ON CF.CustomFieldID = CFV.CustomFieldID
GO