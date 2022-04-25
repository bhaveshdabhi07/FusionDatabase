SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
-- *** SqlDbx Personal Edition ***
-- !!! Not licensed for commercial use beyound 90 days evaluation period !!!
-- For version limitations please check http://www.sqldbx.com/personal_edition.htm
-- Number of queries executed: 8180, number of rows retrieved: 13029641

CREATE PROCEDURE [dbo].[SP_API_RPT_Stats_Report_by_Month]
(
@UserID bigint,
@DateFrom datetime, 
@DateTo datetime, 
@FilterDivsionIDs varchar(8000) = '',
@FilterGLTypes varchar(8000) = '',
@FilterReportHeading varchar(8000) = '',
@FilterReportCatgoryIDs varchar(8000) ='', 
@FilterBusinessUnitIDs varchar(8000) = '', 
@FilterProject varchar(8000) = '', 
@FilterAsset varchar(8000) = '',
@FilterGLCodeFrom bigint =0,
@FilterGLCodeTo bigint = 0
)
AS
begin
--Created by		:	Abhishek Rajput
--Created date		:	2022/04/24 15:26
--Last modified by	:	
--Last modified		:	
	select * from AccStock

end
GO