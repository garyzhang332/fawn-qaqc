DELIMITER $$
CREATE PROCEDURE `Everyday_consistency_check`(in days date, in locid nchar(4))
BEGIN
-- declare all needed parameters in here
DECLARE time_done INTEGER DEFAULT 0;
-- DECLARE ruleid  INTEGER DEFAULT 0;
DECLARE conditions_cur  varchar(2047);
DECLARE m_id_cur  int(11);
DECLARE flag_cur  int(11);
DECLARE flag_condition  int(11);
DECLARE time_cur  datetime;
DECLARE m_1, m_2, m_3, m_4, m_5, m_6, m_7, m_8, m_9, m_10, m_11, m_12, m_13, m_14, m_15, m_16, m_17, m_18, m_19, m_20, m_21, m_22, m_23 DOUBLE DEFAULT 0; 

DECLARE time_day 
	cursor FOR
		Select distinct Time_UTC 
        from testfawn.wx_latest
        WHERE date(Time_UTC) = days order by Time_UTC asc;

DECLARE CONTINUE HANDLER FOR NOT FOUND SET time_done = 1;   
OPEN time_day;
	time_loop:LOOP
	Fetch time_day into time_cur;   
		IF time_done = 1 THEN
			LEAVE time_loop;
		END IF;
		SET m_1 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 1 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_2 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 2 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
        SET m_3 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 3 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_4 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 4 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_5 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 5 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_6 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 6 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_7 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 7 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_8 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 8 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_9 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 9 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_10 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 10 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_11 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 11 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_12 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 12 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_13 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 13 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_14 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 14 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_15 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 15 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_16 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 16 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_17 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 17 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_18 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 18 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
		SET m_19 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 19 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_20 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 20 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);
        SET m_21 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 21 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  SET m_22 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 22 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  
		SET m_23 = (SELECT sensor_reading FROM testfawn.wx_latest WHERE M_ID = 23 AND Time_UTC = time_cur AND Loc_ID = locid limit 1);  
        drop temporary table if exists `parameters`; 
		CREATE TEMPORARY TABLE parameters SELECT m_1, m_2, m_3, m_4, m_5, m_6, m_7, m_8, m_9, m_10, m_11, m_12, m_13, m_14, m_15, m_16, m_17, m_18, m_19, m_20, m_21, m_22, m_23, @a AS time, @b AS m_id;
		ALTER TABLE parameters
		ADD flag int;
		loop_condition_block: BEGIN
 			DECLARE condition_done INTEGER DEFAULT 0;
 			DECLARE conCur
				CURSOR FOR 
					SELECT distinct conditions, m_id, flag 
					FROM testfawn.consisitency_rules;
                    
				DECLARE CONTINUE HANDLER FOR NOT FOUND SET condition_done = 1;
            
 			OPEN conCur;
				con_loop:LOOP
					FETCH conCur into conditions_cur, m_id_cur, flag_cur;
						IF condition_done = 1 THEN
							LEAVE con_loop;
						END IF;
						 SET @temp:= CONCAT('UPDATE parameters SET flag = ', flag_cur,' WHERE ', conditions_cur);
						 PREPARE temp_exe FROM @temp;
						 EXECUTE temp_exe;
						 DEALLOCATE PREPARE temp_exe;
						 SET flag_condition = (SELECT flag from parameters);
						 IF (flag_condition is not null) THEN
							SET @cond:= CONCAT('UPDATE testfawn.wx_latest SET quality_flag = ', flag_cur, ' WHERE Time_UTC =  ', quote(time_cur), ' AND M_ID= ', m_id_cur, ' AND loc_ID = ', locid, ' AND quality_flag not in (1,2,3,4,5)');
							PREPARE cond_exe FROM @cond;
							EXECUTE cond_exe;
							DEALLOCATE PREPARE cond_exe;
							SET @up_time:= CONCAT('UPDATE testfawn.wx_latest SET Update_Time = ',quote(now()), ' WHERE Time_UTC =  ', quote(time_cur), ' AND M_ID= ', m_id_cur, ' AND loc_ID = ', locid, ' AND quality_flag not in (1,2,3,4,5)');
							PREPARE time_exe FROM @up_time;
							EXECUTE time_exe;
                            DEALLOCATE PREPARE time_exe;
						 END IF;
						UPDATE parameters SET flag = NULL;
				END LOOP con_loop;
 			close conCur;
		END loop_condition_block;
	END LOOP time_loop;
close time_day;
END$$
DELIMITER ;
