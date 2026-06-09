SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Machine_Job_View]
(
    @Start      INT,
    @Length     INT,
    @SortBy     INT,
    @SortOrder  NVARCHAR(10),
    @MachineID  INT
)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH JobData AS
    (
        SELECT
            V.JobID,
            ISNULL(V.ProjectName,'') AS JobName,
            V.JobCode,
            V.JobStatusID,
            V.JobStatus,
            CAST(ISNULL(V.Description,'') AS VARCHAR(4000)) AS JobDescription,
            V.DueDate,
            V.JobManager,
            V.TechnicianIDS AS TechIDS,
            V.JobTechnicians AS Technicians,

            TechnicianWithImages =
            STUFF
            (
                (
                    SELECT ', ' + T.Technician
                    FROM
                    (
                        SELECT DISTINCT
                            S.FirstName + ' ' + S.Surname + '~' +
                            ISNULL(S.StaffPicture,'') AS Technician,
                            S.FirstName,
                            S.Surname
                        FROM JobTechnician JT
                        INNER JOIN Staff S
                            ON JT.StaffID = S.StaffID
                        WHERE JT.ProjectID = V.JobID
                          AND JT.IsTechnician = 1
                    ) T
                    ORDER BY T.FirstName, T.Surname
                    FOR XML PATH(''), TYPE
                ).value('.', 'nvarchar(MAX)')
            ,1,2,''),

            V.Company,
            V.Email,
            V.JobType,
            V.JobSubType,
            V.EntityContacts,
            V.DateCreated,
            V.CompletionNotes,
            V.DateStart,
            V.DateEnd,
            V.SupplierID,
            V.Supplier,
            V.AssetName,
            V.VehicleName,
            V.InvoiceEntity,
            V.ClientPO,
            V.EntityID,
            L.Value AS Division,
            CEM.DocID AS QuoteNo,
            ISNULL(CEM.Descr,'') AS QuoteDescription,
            JM.Value AS JobMachineStatus,
            ISNULL(JM.Colour,'#000000') AS JobMachineStatusColor
        FROM JobMachine JS
        INNER JOIN V_JOB_LIST V
            ON JS.JobID = V.JobID
        LEFT JOIN COST_ESTIMATE_MASTER CEM
            ON V.JobID = CEM.ProjectID
        LEFT JOIN Lookup L
            ON V.DivID = L.LookupID
        LEFT JOIN Lookup JM
            ON JS.JobMachineStatusID = JM.LookupID
        WHERE JS.MachineID = @MachineID
    ),
    OrderedData AS
    (
        SELECT
            ROW_NUMBER() OVER
            (
                ORDER BY

                CASE WHEN @SortOrder='ASC'  AND @SortBy=1  THEN JobID END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=1  THEN JobID END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=2  THEN JobCode END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=2  THEN JobCode END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=3  THEN Company END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=3  THEN Company END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=4  THEN JobStatus END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=4  THEN JobStatus END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=5  THEN JobDescription END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=5  THEN JobDescription END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=6  THEN JobType END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=6  THEN JobType END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=7  THEN JobManager END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=7  THEN JobManager END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=8  THEN Technicians END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=8  THEN Technicians END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=9  THEN DueDate END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=9  THEN DueDate END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=10 THEN EntityContacts END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=10 THEN EntityContacts END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=11 THEN DateCreated END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=11 THEN DateCreated END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=12 THEN CompletionNotes END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=12 THEN CompletionNotes END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=13 THEN DateStart END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=13 THEN DateStart END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=14 THEN JobSubType END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=14 THEN JobSubType END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=15 THEN JobName END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=15 THEN JobName END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=16 THEN Supplier END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=16 THEN Supplier END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=17 THEN AssetName END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=17 THEN AssetName END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=18 THEN VehicleName END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=18 THEN VehicleName END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=19 THEN InvoiceEntity END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=19 THEN InvoiceEntity END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=20 THEN ClientPO END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=20 THEN ClientPO END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=21 THEN Division END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=21 THEN Division END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=22 THEN QuoteNo END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=22 THEN QuoteNo END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=23 THEN QuoteDescription END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=23 THEN QuoteDescription END DESC,

                CASE WHEN @SortOrder='ASC'  AND @SortBy=24 THEN JobMachineStatus END ASC,
                CASE WHEN @SortOrder='DESC' AND @SortBy=24 THEN JobMachineStatus END DESC,

                JobID DESC
            ) AS RowNumber,
            *
        FROM JobData
    )
    SELECT *
    FROM OrderedData
    WHERE RowNumber > @Start
      AND RowNumber <= (@Start + @Length)
    ORDER BY RowNumber;
END
GO