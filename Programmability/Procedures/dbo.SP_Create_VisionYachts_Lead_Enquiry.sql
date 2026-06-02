SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[SP_Create_VisionYachts_Lead_Enquiry]
(
    @Company VARCHAR(100),
    @FirstName VARCHAR(100),
    @Surname VARCHAR(100),
    @Email VARCHAR(100),
    @Tel VARCHAR(100),
    @ProductTypes VARCHAR(100),
    @Notes VARCHAR(500),
    @IsAllDiv INT,
    @Converted INT,
    @InActive INT,
    @Subject VARCHAR(200),
    @LeadStatusValue VARCHAR(50),
    @LeadFromValue VARCHAR(50),
    @Address1 VARCHAR(100),
    @Address2 VARCHAR(100),
    @Area VARCHAR(100),
    @Province VARCHAR(100),
    @Code VARCHAR(100),
    @Country VARCHAR(100)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @Date DATETIME2 = SYSDATETIME(),
        @DivisionID INT,
        @LeadStatusID INT,
        @LeadFromID INT,
        @EntityID INT = 0,
        @EntityContactID INT = 0,
        @LeadID INT = 0,
        @JohanUserID INT = 119,
        @EmailTemplateID INT = 1382;

    -------------------------------------------------------------------------
    -- Lookup Values
    -------------------------------------------------------------------------
    SELECT TOP 1
        @DivisionID = LookupID
    FROM Lookup
    WHERE Class = 'divisions'
        AND (@IsAllDiv = IsAllDiv OR @IsAllDiv IS NULL)
    ORDER BY CASE WHEN IsAllDiv = @IsAllDiv THEN 0 ELSE 1 END;

    SELECT @LeadStatusID = LookupID
    FROM Lookup
    WHERE Value = @LeadStatusValue
      AND Class = 'Leadstatus';

    SELECT @LeadFromID = LookupID
    FROM Lookup
    WHERE Value = @LeadFromValue
      AND Class = 'LeadFrom';

    IF ISNULL(@DivisionID,0) = 0
       OR ISNULL(@LeadStatusID,0) = 0
       OR ISNULL(@LeadFromID,0) = 0
    BEGIN
        SELECT -1 AS LeadID;
        RETURN;
    END

    -------------------------------------------------------------------------
    -- Find Existing Entity
    -------------------------------------------------------------------------
    SELECT TOP 1 @EntityID = EntityID
    FROM
    (
        SELECT EntityID, 1 AS Priority
        FROM Entity
        WHERE Company = @Company

        UNION ALL

        SELECT EntityID, 2
        FROM EntityContact
        WHERE Email = @Email

        UNION ALL

        SELECT EntityID, 3
        FROM Entity
        WHERE Switchboard = @Tel

        UNION ALL

        SELECT EntityID, 4
        FROM EntityContact
        WHERE Phone1 = @Tel
           OR Cell = @Tel
    ) X
    ORDER BY Priority;

    BEGIN TRY
        BEGIN TRANSACTION;

        ---------------------------------------------------------------------
        -- Create Entity
        ---------------------------------------------------------------------
        IF @EntityID = 0
        BEGIN
            INSERT INTO Entity
            (
                Company,
                InActive,
                DateAdded,
                DateModified
            )
            VALUES
            (
                @Company,
                @InActive,
                @Date,
                @Date
            );

            SET @EntityID = SCOPE_IDENTITY();
        END

        ---------------------------------------------------------------------
        -- Entity Contact
        ---------------------------------------------------------------------
        SELECT TOP 1
            @EntityContactID = EntityContactID
        FROM EntityContact
        WHERE EntityID = @EntityID
          AND FirstName = @FirstName
          AND Surname = @Surname;

        IF @EntityContactID IS NULL
        BEGIN
            INSERT INTO EntityContact
            (
                EntityID,
                FirstName,
                Surname,
                Phone1,
                Email,
                InActive,
                DateAdded,
                DateModified
            )
            VALUES
            (
                @EntityID,
                @FirstName,
                @Surname,
                @Tel,
                @Email,
                @InActive,
                @Date,
                @Date
            );

            SET @EntityContactID = SCOPE_IDENTITY();
        END
        ELSE
        BEGIN
            UPDATE EntityContact
            SET Phone1 = @Tel,
                Email = @Email,
                DateModified = @Date
            WHERE EntityContactID = @EntityContactID;
        END

        ---------------------------------------------------------------------
        -- Lead
        ---------------------------------------------------------------------
        INSERT INTO LeadDetails
        (
            EntityID,
            EntityContactID,
            DivisionID,
            Converted,
            DateCreated,
            LeadFromID,
            StatusID,
            ProductTypes
        )
        VALUES
        (
            @EntityID,
            @EntityContactID,
            @DivisionID,
            @Converted,
            @Date,
            @LeadFromID,
            @LeadStatusID,
            @ProductTypes
        );

        SET @LeadID = SCOPE_IDENTITY();

        INSERT INTO LeadStatusLog
        (
            EntityID,
            StatusID,
            LeadID,
            [Date],
            UserID
        )
        VALUES
        (
            @EntityID,
            @LeadStatusID,
            @LeadID,
            @Date,
            @JohanUserID
        );

        ---------------------------------------------------------------------
        -- Notes
        ---------------------------------------------------------------------
        INSERT INTO Notes
        (
            EntityID,
            EntityContactID,
            DivID,
            Date,
            Subject,
            Description,
            LeadID
        )
        VALUES
        (
            @EntityID,
            @EntityContactID,
            @DivisionID,
            @Date,
            @Subject,
            @Notes,
            @LeadID
        );

        ---------------------------------------------------------------------
        -- Division Links (Avoid Duplicates)
        ---------------------------------------------------------------------
        IF NOT EXISTS
        (
            SELECT 1
            FROM EntityDivision
            WHERE EntityID = @EntityID
              AND DivisionID = @DivisionID
        )
        BEGIN
            INSERT INTO EntityDivision(EntityID, DivisionID)
            VALUES (@EntityID, @DivisionID);
        END

        IF NOT EXISTS
        (
            SELECT 1
            FROM EntityContactDivision
            WHERE EntityContactID = @EntityContactID
              AND DivisionID = @DivisionID
        )
        BEGIN
            INSERT INTO EntityContactDivision(EntityContactID, DivisionID)
            VALUES (@EntityContactID, @DivisionID);
        END

        ---------------------------------------------------------------------
        -- Address
        ---------------------------------------------------------------------
        IF CONCAT(
            ISNULL(@Address1,''),
            ISNULL(@Address2,''),
            ISNULL(@Area,''),
            ISNULL(@Province,''),
            ISNULL(@Code,''),
            ISNULL(@Country,'')
        ) <> ''
        BEGIN
            INSERT INTO EntityAddress
            (
                AddressType,
                EntityID,
                Address1,
                Address2,
                City,
                Region,
                Code,
                Country
            )
            VALUES
            (
                'Physical',
                @EntityID,
                @Address1,
                @Address2,
                @Area,
                @Province,
                @Code,
                @Country
            );
        END

        ---------------------------------------------------------------------
        -- Email Logic
        ---------------------------------------------------------------------
        -- Keep your existing email template section here.
        -- No functional change required.

        COMMIT TRANSACTION;

        SELECT @LeadID AS LeadID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            -1 AS LeadID,
            ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END
GO