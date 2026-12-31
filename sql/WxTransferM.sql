DELIMITER $$
CREATE PROCEDURE `WxTransferM`(IN last_time date, IN loc nchar(4))
BEGIN
DECLARE done INTEGER DEFAULT 0;
DECLARE measurement_name nchar(30);
DECLARE D_id int;


 DEClARE curMeasurement
        CURSOR FOR
            SELECT measurement_nm
            FROM testfawn.wx_measurement
            where M_ID <> 24;
    
        DECLARE CONTINUE HANDLER
        FOR NOT FOUND SET done = 1;

SET D_id = (SELECT district from testfawn.station where LocID = loc);
 
     OPEN curMeasurement;

 
    getMRows: LOOP
		FETCH curMeasurement INTO measurement_name;
        IF done = 1 THEN
                LEAVE getMRows;
            END IF;
        
        set @M_ID:= (select M_ID FROM testfawn.wx_measurement where Measurement_nm=measurement_name); 
            
			SET @insert_table:=CONCAT('insert into testfawn.wx_latest(Loc_ID, district, Time_UTC, M_ID, sensor_reading, quality_flag) SELECT
				ID,
                ',D_id,',
				UTC,
				',@M_ID,',
				',measurement_name,',
                0
			FROM testfawn.wx 
			where date(UTC) = ',quote(last_time),' and ID=',loc,' and isnull(',measurement_name,')=0;');
 			PREPARE inser from @insert_table;
			EXECUTE inser;
 			DEALLOCATE PREPARE inser;

    END LOOP getMRows;
    CLOSE curMeasurement;
    
END$$
DELIMITER ;
