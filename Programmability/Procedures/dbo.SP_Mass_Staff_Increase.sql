SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_Mass_Staff_Increase] 
(@IncreasePerc FLOAT, @CapturingUserID INT, @StaffIDs VARCHAR(500),@Comment int)
AS

DECLARE @increaseid int
DECLARE @staffid int
DECLARE @newtfce decimal(18,2)
DECLARE @BusinessUnit varchar(2000)
DECLARE @ReportCategory	varchar(2000)

DECLARE @IsAnnual bit
set @IsAnnual = (select (CASE when SettingValue = 'FALSE' THEN 0 ELSE 1 END) from SystemSetting where SettingName = 'ANNUAL_TFCE_HISTORY')

DECLARE globaladjustment CURSOR

STATIC FOR

SELECT
  SP.StaffPayIncreaseID,
      SP.StaffID,
      SP.NewTFCE,
  RC.Value,
  BU.Value
FROM StaffPayIncrease SP
JOIN Staff s on SP.StaffID = s.StaffID
LEFT JOIN Lookup RC on s.ProjectReportCategoryID = RC.LookupID
LEFT JOIN Lookup BU on s.JobDepartment = BU.LookupID
where SP.ApprovedByUserID is null
AND charindex( ',' + (convert(varchar,SP.StaffID) + ','), ',' + @StaffIDs + ',',0) > 0
order by SP.StaffPayIncreaseID desc

OPEN globaladjustment

IF @@CURSOR_ROWS > 0
BEGIN
FETCH NEXT FROM globaladjustment INTO @increaseid,@staffid,@newtfce,@ReportCategory,@BusinessUnit
WHILE @@Fetch_status = 0
BEGIN

DECLARE @Percentile50 decimal(18,2)
DECLARE @TFCECompRatio decimal(18,2)
DECLARE @ProposedTFCE decimal(18,2)
set @Percentile50 = ISNULL((select top 1 Percentile50 from AccPayrollPercentile where ReportCategory = @ReportCategory AND BusinessUnit = @BusinessUnit AND Year = Year(GETDATE())), 0)

set @Percentile50 = ISNULL((CASE WHEN @IsAnnual = 1 THEN @Percentile50 ELSE (@Percentile50 / 12) END),0)
set @TFCECompRatio = (CASE WHEN @Percentile50 = 0 THEN 0 ELSE (@newtfce / @Percentile50) END)
set @ProposedTFCE = (ROUND(((@newtfce + ((@newtfce * @IncreasePerc)/100)) / 100),0) * 100)

update StaffPayIncrease
set NewTFCECompRatio = @TFCECompRatio, NewProposedTFCE = @ProposedTFCE,IncreasedPercentage = @IncreasePerc, CommentId = (CASE When @Comment is not null THEN @Comment ELSE CommentId END)
where StaffPayIncreaseID = @increaseid

FETCH NEXT FROM globaladjustment INTO @increaseid,@staffid,@newtfce,@ReportCategory,@BusinessUnit
END
END

CLOSE globaladjustment
DEALLOCATE globaladjustment
SET NOCOUNT OFF 
SELECT @@ROWCOUNT
GO