SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[SP_GET_PROJECTOR_ITEMS_FOR_JOB]
(
@JobID int
)
AS
--Created by : BHAVESH DABHI
--Created date : 2021/04/22
--Modified by : 
--Last modified : 
--Comments: 
BEGIN

	select jim.IsotopeLinkID, s.StockID, st.StockCode + ' - ' +st.StockDescription as StockName, s.LineID,s.DocID,s.ToContainerID as InContainerID,
	s.ManufacturerID,s.EntityID,s.ProjectID,m.Company as ManufacturerName,e.Company as EntityName,p.ProjectName, s.Additional2 as PigtailNo,s.Additional3 as SourceType,s.Additional4 as SourceNo,
	s.Additional5 as PigtailType,s.Additional6,s.Additional7,s.Additional8 as CalibrationActivity,
	s.Additional9 as Location,s.Additional10 as Status,s.Additional11 as CalibrationDate,
	s.Additional12 as TodayDate,ISNULL(a.TodaysActivity,0) as TodaysActivity
	from Job_Isotope_Mapping jim
	JOIN AccMANUFACTURE_MATERIALS s on jim.LineID = s.LineID
	LEFT JOIN V_TodaysActivityCalc a on s.LineID = a.LineID
	LEFT JOIN AccStock st on s.StockID = st.StockID
	LEFT JOIN Entity m on s.ManufacturerID = m.EntityID
	LEFT JOIN Entity e on s.EntityID = e.EntityID
	LEFT JOIN Projects p on s.ProjectID = p.ProjectID
	where jim.JobID =@JobID
END
GO