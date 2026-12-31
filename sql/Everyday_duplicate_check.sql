DELIMITER $$
CREATE PROCEDURE `Everyday_duplicate_check`(IN last_time date, IN LocID nchar(4))
BEGIN
DECLARE timeFinished INT DEFAULT 0;
DECLARE mIDValue INT;
DECLARE timeUTC DATETIME;
DEClARE curTimeStamp
        CURSOR FOR
            SELECT DISTINCT Time_UTC 
            FROM small_wx
		    ORDER BY Time_UTC asc;
 
DECLARE CONTINUE HANDLER
        FOR NOT FOUND SET timeFinished = 1;
 

DROP TEMPORARY TABLE IF EXISTS small_wx;
CREATE TEMPORARY TABLE small_wx AS  
    (SELECT * FROM wx_latest 
    WHERE Loc_ID = locid 
    AND date(Time_UTC) = last_time);
 
    OPEN curTimeStamp;

    getWXRows: LOOP
		FETCH curTimeStamp INTO timeUTC;
		IF timeFinished = 1 THEN
			LEAVE getWXRows;
		END IF;
		loop_mid:BEGIN
			DECLARE M_DONE INTEGER DEFAULT 0;
			DECLARE m_id_cur 
				CURSOR FOR 
				SELECT DISTINCT M_ID FROM fawn_measurement
				WHERE M_ID < 24 and M_ID <> 7
				ORDER BY M_ID asc;
			DECLARE CONTINUE HANDLER FOR NOT FOUND SET M_DONE = 1;
				
			OPEN m_id_cur;
				get_m:loop
					FETCH m_id_cur into mIDValue;	
						IF M_DONE = 1 THEN
							LEAVE get_m;
						END IF;
						IF (SELECT COUNT(Time_UTC) FROM small_wx WHERE Time_UTC = timeUTC AND M_ID = mIDValue and Loc_ID = LocID) > 1 then
							 UPDATE wx_latest SET quality_flag = 5 WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = LocID;
							 UPDATE wx_latest SET Update_Time = now() WHERE M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = LocID;
--                              DELETE from wx_latest where M_ID = mIDValue AND Time_UTC = timeUTC AND Loc_ID = LocID limit 1;
						END IF;
				END LOOP get_m;
			CLOSE m_id_cur;
		END loop_mid;
	END LOOP getWXRows;
    CLOSE curTimeStamp;
END$$
DELIMITER ;
