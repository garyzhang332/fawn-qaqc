DELIMITER $$
CREATE PROCEDURE `Everyday_Missing_check`(IN last_time date, IN Loc nchar(4))
BEGIN
DECLARE timeFinihsed INT DEFAULT 0;
DECLARE days date;
DECLARE t_UTC datetime;
DECLARE MONTH_DONE INTEGER DEFAULT 0;
DECLARE proceedTime datetime;
DECLARE next_time_idea datetime;
DECLARE incrementer INT DEFAULT 1;
DECLARE mIDValue INT;
DECLARE missing datetime;
DECLARE DTid INT;
DECLARE missing_num int;


 # loop all M_ID in one timestamp;

DECLARE M_DONE INTEGER DEFAULT 0;
DECLARE m_id_cur 
	CURSOR FOR 
	SELECT DISTINCT M_ID FROM fawn_measurement
	WHERE M_ID  <> 7 and M_ID < 24
	ORDER BY M_ID asc;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET M_DONE = 1;

SET DTid = (SELECT district from testfawn.station where LocID = Loc);
 
DROP TEMPORARY TABLE IF EXISTS small_wx;
CREATE TEMPORARY TABLE small_wx AS  
    (SELECT * FROM wx_latest 
    WHERE date(time_utc) = last_time
    and loc_id = loc);


DROP TEMPORARY TABLE IF EXISTS full_time;
CREATE TEMPORARY TABLE full_time AS  
    (SELECT DISTINCT UTC 
	FROM wx
	where date(UTC) = last_time
	ORDER BY UTC asc);

		
OPEN m_id_cur;
	get_m_loop: loop 
		FETCH m_id_cur into mIDValue;
			IF M_DONE = 1 THEN
				LEAVE get_m_loop;
			END IF;
			
			DROP TEMPORARY TABLE IF EXISTS missing_time;
			CREATE TEMPORARY TABLE missing_time AS 
			(SELECT distinct UTC from full_time 
			where UTC NOT IN 
				(SELECT distinct time_utc 
				from small_wx
				where m_id = mIDValue));
                
			SET missing_num = (SELECT COUNT(1) FROM missing_time);
			IF (missing_num <> 0 AND missing_num < 16) THEN 				# Only process interval small than 4 hours.
				loop_missing:BEGIN
					DECLARE missing_DONE INTEGER DEFAULT 0;
					DECLARE missing_cur 
						CURSOR FOR 
						SELECT DISTINCT UTC FROM missing_time
						where UTC is not null
						ORDER BY UTC asc;
						DECLARE CONTINUE HANDLER FOR NOT FOUND SET missing_DONE = 1;
						
						OPEN missing_cur;
							get_missing:loop
								FETCH missing_cur into missing;
									IF missing_DONE = 1 THEN
										LEAVE get_missing;
									END IF;
									IF (missing IS NOT NULL) THEN
										IF ((SELECT (SELECT measurement_nm from wx_measurement where M_ID = mIDValue) from wx where UTC = missing and ID = Loc) IS NOT NULL) THEN
											INSERT INTO testfawn.wx_latest (Loc_ID, district, Time_UTC, M_ID, sensor_reading, quality_flag, Update_Time) SELECT
												Loc, DTid, missing, mIDValue, 9999, 4, now();	
										END IF;
									END IF;
							END LOOP get_missing;
						CLOSE missing_cur;
				END loop_missing;
			END IF;
		SET missing_num = 0;
        DROP TEMPORARY TABLE missing_time;
	END LOOP get_m_loop;
CLOSE m_id_cur;

END$$
DELIMITER ;
