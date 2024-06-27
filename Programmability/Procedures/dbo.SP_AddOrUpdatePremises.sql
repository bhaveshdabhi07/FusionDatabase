SET QUOTED_IDENTIFIER, ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[SP_AddOrUpdatePremises]
(
    @ID INT,
    @FriendlyName VARCHAR(500),
    @GeoLocation GEOGRAPHY,
    @UnitNumber VARCHAR(500),
    @FloorNumber VARCHAR(500),
    @MultiDwellingUnitID INT,
    @PoleID INT,
    @BlockID INT,
    @AggregationID INT,
    @FiberHoodID INT,
    @CityID INT,
    @ProvinceID INT,
    @CountryID INT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @ID > 0
    BEGIN
        -- Update the existing row
        UPDATE [dbo].[AddPremises]
        SET 
            [FriendlyName] = @FriendlyName,
            [GeoLocation] = @GeoLocation,
            [UnitNumber] = @UnitNumber,
            [FloorNumber] = @FloorNumber,
            [MultiDwellingUnitID] = NULLIF(@MultiDwellingUnitID, 0),
            [PoleID] = NULLIF(@PoleID, 0),
            [BlockID] = NULLIF(@BlockID, 0),
            [AggregationID] = NULLIF(@AggregationID, 0),
            [FiberHoodID] = NULLIF(@FiberHoodID, 0),
            [CityID] = NULLIF(@CityID, 0),
            [ProvinceID] = NULLIF(@ProvinceID, 0),
            [CountryID] = NULLIF(@CountryID, 0)
        WHERE [ID] = @ID;
    END
    ELSE
    BEGIN
        -- Insert a new row
        INSERT INTO [dbo].[AddPremises] 
        (
            [FriendlyName],
            [GeoLocation],
            [UnitNumber],
            [FloorNumber],
            [MultiDwellingUnitID],
            [PoleID],
            [BlockID],
            [AggregationID],
            [FiberHoodID],
            [CityID],
            [ProvinceID],
            [CountryID]
        )
        VALUES
        (
            @FriendlyName,
            @GeoLocation,
            @UnitNumber,
            @FloorNumber,
            NULLIF(@MultiDwellingUnitID, 0),
            NULLIF(@PoleID, 0),
            NULLIF(@BlockID, 0),
            NULLIF(@AggregationID, 0),
            NULLIF(@FiberHoodID, 0),
            NULLIF(@CityID, 0),
            NULLIF(@ProvinceID, 0),
            NULLIF(@CountryID, 0)
        );
    END
END
GO