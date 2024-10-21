SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_GET_PROJECTOR_ITEM_BY_ID]
(
@LineID bigint
)
AS
--Created by : BHAVESH DABHI
--Created date : 2021/02/02
--Modified by : Mubin Saiyed
--Last modified : 19/02/2021
--Comments: add EntityID Fieldname for ManufacturerID
BEGIN

	select s.StockID, st.StockCode + ' - ' +st.StockDescription as StockName, s.LineID,s.DocID,s.ToContainerID as InContainerID,cnt.Value InContainerName,
	s.ManufacturerID,s.EntityID,s.ProjectID,m.Company as ManufacturerName,e.Company as EntityName,p.ProjectName, s.Additional2 as PigtailNo,s.Additional3 as SourceType,s.Additional4 as SourceNo,
	s.Additional5 as PigtailType,pt.Value PigtailTypeName,s.Additional6,s.Additional7,s.Additional8 as CalibrationActivity,
	s.Additional9 as Location,lt.Value LocatinName,s.Additional10 as Status,sa.Value StatusName,s.Additional11 as CalibrationDate,
	s.Additional12 as TodayDate,ISNULL(a.TodaysActivity,0) as TodaysActivity
	from  AccMANUFACTURE_MATERIALS s 
	LEFT JOIN V_TodaysActivityCalc a on s.LineID = a.LineID
	LEFT JOIN AccStock st on s.StockID = st.StockID
	LEFT JOIN Entity m on s.ManufacturerID = m.EntityID
	LEFT JOIN Entity e on s.EntityID = e.EntityID
	LEFT JOIN Projects p on s.ProjectID = p.ProjectID
	LEFT JOIN Lookup pt on s.Additional5 = pt.LookupID
	LEFT JOIN LinkLookup cnt on s.ToContainerID = cnt.LinkLookupID
	LEFT JOIN Lookup sa on s.Additional10 = sa.LookupID
	LEFT JOIN Lookup lt on s.Additional9 = lt.LookupID
	where s.LineID =@LineID
END
GO