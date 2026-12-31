DELIMITER $$
CREATE PROCEDURE `Everyday_Range_check`(IN days date, IN loc nchar(4))
BEGIN

DECLARE timeFinished int DEFAULT 0;
DECLARE timeUTC datetime;
DECLARE rangeUpperValue decimal(6,2);
DECLARE rangeLowerValue decimal(6,2);
DECLARE sensorValue double;
DECLARE qcFlag int;
DECLARE iterator int DEFAULT 0;
DECLARE mIDValue int;
DECLARE DTid int;
DECLARE NOTE int DEFAULT 0;
DEClARE curTimeStamp
      CURSOR FOR
            SELECT DISTINCT Time_UTC 
            FROM testfawn.wx_latest 
            WHERE date(Time_UTC)  = days ORDER BY Time_UTC asc;
 
    DECLARE CONTINUE HANDLER
        FOR NOT FOUND SET timeFinished = 1;
        
--  SET days = date_format((SELECT days), '%Y-%m-%d');

SET DTid = (SELECT district from station where LocID = loc);
    OPEN curTimeStamp;
    
    getWXRows: LOOP
    
		FETCH curTimeStamp INTO timeUTC;
            IF timeFinished = 1 THEN
                LEAVE getWXRows;
            END IF;


			loop_mid:BEGIN
				DECLARE TIME_DONE INTEGER DEFAULT 0;
				DECLARE m_id_cur 
					cursor for 
					select Distinct M_ID from wx_measurement
                    where M_id =1
					order by M_ID asc;
            	DECLARE CONTINUE HANDLER FOR NOT FOUND SET TIME_DONE = 1;
				open m_id_cur;
					m_loop:LOOP
						FETCH m_id_cur into mIDValue;
						IF TIME_DONE = 1 THEN
							LEAVE m_loop;
						END IF;
                            
							SET sensorValue = (SELECT sensor_reading FROM wx_latest WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc limit 1);
							IF sensorValue IS NOT NULL AND sensorValue <> 9999 AND mIDValue <> 8 and mIDValue <> 9 and mIDValue <> 11 and mIDValue <> 12 and mIDValue <> 13 and mIDValue <> 14 and mIDValue <> 15 and mIDValue <> 16 and mIDValue <> 17 then

								SET rangeLowerValue =  (SELECT lower_value FROM fawn_ranges WHERE range_type = "Dynamic" and D_ID = DTid AND M_ID = mIDValue);
								SET rangeUpperValue = (SELECT upper_value FROM fawn_ranges WHERE range_type = "Dynamic" and D_ID = DTid AND M_ID = mIDValue);
								IF sensorValue <= rangeUpperValue AND sensorValue >= rangeLowerValue THEN
									SET note = 1;
								END IF;

-- 					-- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
								SET rangeLowerValue = (SELECT lower_value FROM fawn_ranges WHERE M_ID = mIDValue AND range_type = "Florida");
								SET rangeUpperValue = (SELECT upper_value FROM fawn_ranges WHERE M_ID = mIDValue And range_type = "Florida");

								IF note <> 1 AND sensorValue <= rangeUpperValue AND sensorValue >= rangeLowerValue THEN
									UPDATE wx_latest SET quality_flag = 1 WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
									UPDATE wx_latest SET Update_Time = now() WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
									SET note = 1;
								END IF;
					-- //////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////			

								SET rangeLowerValue = (SELECT lower_value FROM fawn_ranges WHERE M_ID = mIDValue AND range_type = "Global");
								SET rangeUpperValue = (SELECT upper_value FROM fawn_ranges WHERE M_ID = mIDValue AND range_type = "Global");

								
								If note <> 1 AND sensorValue <= rangeUpperValue AND sensorValue >= rangeLowerValue THEN
									UPDATE wx_latest SET quality_flag = 2 WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
									UPDATE wx_latest SET Update_Time = now() WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
								ELSEIF  sensorValue > rangeUpperValue OR sensorValue < rangeLowerValue THEN
									UPDATE wx_latest SET quality_flag = 3 WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
									UPDATE wx_latest SET Update_Time = now() WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = loc;
								END IF;
								SET note = 0;
							END IF;
					END LOOP m_loop;
				close m_id_cur;
			END loop_mid;
	END LOOP getWXRows;
CLOSE curTimeStamp;
END$$
DELIMITER ;
