#install.packages("duckdb")
#install.packages("DBI")
library(DBI)
con=dbConnect(duckdb::duckdb(),dbdir="/Users/ahazrat/Utep_Study/Intro to DS Collaboration/Project/DS6335_clinic_project.duckdb", read_only=TRUE)

#a
nam=dbListTables(con)
cat("The name of the tables are", nam[1], ",", nam[2],",", nam[3])

df1= dbReadTable(con,"appointments")
df2= dbReadTable(con,"clinics")
df3= dbReadTable(con,"patients")
cat(" The number of rows in table appointments is =", dim(df1)[1], ", in table clinics is =", dim(df2)[1], " , and in table patients is =", dim(df3)[1] )


#b
dbGetQuery(con, "
  SELECT status, COUNT(*) AS n
  FROM appointments
  GROUP BY status
  ORDER BY n DESC;
")

#c
dbGetQuery(con, "
  SELECT
    c.clinic_name,
    COUNT(*) AS eligible_appointments,
    SUM(CASE WHEN a.status = 'Missed' THEN 1 ELSE 0 END) AS n_missed,
    ROUND(SUM(CASE WHEN a.status = 'Missed' THEN 1 ELSE 0 END)::DOUBLE
          / NULLIF(COUNT(*), 0), 3) AS missed_rate
  FROM appointments AS a
  INNER JOIN clinics AS c
    ON a.clinic_id = c.clinic_id
  INNER JOIN patients AS p
    ON a.patient_id = p.patient_id
  WHERE a.status IN ('Completed', 'Missed')
  GROUP BY c.clinic_name
  ORDER BY missed_rate DESC;
")

dbGetQuery(con,"
           SELECT *
           FROM patients")
dbGetQuery(con,"
           SELECT *
           FROM appointments")
dbGetQuery(con,"
           SELECT *
           FROM clinics")

#d
dbGetQuery(con, "
      SELECT COUNT (*) AS zero_appointment_record
      FROM patients AS p
      LEFT JOIN appointments AS a
      ON a.patient_id=p.patient_id
      WHERE a.patient_id IS NULL
      
           ")

dbGetQuery(con, "
      SELECT p.patient_id
      FROM patients AS p
      LEFT JOIN appointments AS a
      ON a.patient_id=p.patient_id
      WHERE a.patient_id IS NULL
      ")
# in INNER JOIN, it keeps only rows that matches from both tables here the patient_id column is used to match. In LEFT JOIN,  it keeps all rows
# from patients and only the rows from appointments that matches with the rows of patients. Since we were intended to count the dis similarities
# we have to use LEFT JOIN, otherwise in INNER JOIN  these rows will be excluded. 

#e
dbGetQuery(con,"
          SELECT c.* 
          FROM clinics as c
          ANTI JOIN appointments as a
          ON c.clinic_id=a.clinic_id
           ")

dbGetQuery(con,"
          SELECT c.* 
          FROM appointments as a
          RIGHT JOIN clinics as c
          ON c.clinic_id = a.clinic_id
          WHERE a.clinic_id IS NULL
           ")
#f
dbGetQuery(con,"
      SELECT visit_type,
          COUNT (*) AS group_size,
          SUM(CASE WHEN status= 'Missed' THEN 1 ELSE 0 END) AS Missed_number,
          ROUND(AVG( CASE WHEN status= 'Missed' THEN 1.0 ELSE 0 END),3) AS Missed_rate
      FROM appointments
      WHERE status IN ('Completed', 'Missed')
      GROUP BY visit_type
      HAVING COUNT(*)>=100
      ORDER BY Missed_rate DESC
           ")
#g
dbGetQuery(con,"
SELECT COUNT (*) AS Row_count
           FROM clinics as c
           FULL OUTER JOIN appointments AS a
           ON a.clinic_id=c.clinic_id
           
           ")

dbGetQuery(con,"
SELECT c.*
           FROM clinics as c
           FULL OUTER JOIN appointments AS a
           ON a.clinic_id=c.clinic_id
           WHERE a.appointment_id IS NULL
           ")
#Full join keeps all rows from both sides and never drop any row. However, it filles with NULL where the is no match and counting them
# will give the same results.
 

#h
tm=dbGetQuery(con,"
    SELECT c.clinic_name, a.visit_type 
    FROM clinics as c
    CROSS JOIN (SELECT DISTINCT visit_type FROM appointments) as a
    ORDER BY c.clinic_name , a.visit_type  
           ")

dbGetQuery(con,"
    SELECT 
  COUNT (*) AS Row_number
    FROM clinics as c
    CROSS JOIN (SELECT DISTINCT visit_type FROM appointments) as a
      
           ")
dbDisconnect(con, SHUTDOWN=TRUE)
######################################################################
#C
######################################################################

con=dbConnect(duckdb::duckdb(),dbdir="/Users/ahazrat/Utep_Study/Intro to DS Collaboration/Project/DS6335_clinic_project_copy.duckdb", read_only=FALSE)

install.packages("RSQLite")
library(RSQLite)

dbExecute(con,"
      CREATE TABLE IF NOT EXISTS action_log( 
      log_id  INTEGER,
      note   VARCHAR DEFAULT 'Pending',
      priority INTEGER DEFAULT 1 )
          ")
dbListFields(con, "action_log")
# "log_id"   "note"     "priority"

#INSERT INTO

dbExecute(con,"
          INSERT INTO action_log(log_id,note,priority)
          VALUES
          (1,'FIRST', 10),
          (2,'SECOND', 11),
          (3,'THIRD', 12),
          (4,'FOURTH', 13)
          ")

dbGetQuery(con, "SELECT *, FROM action_log")
# log_id   note priority
# 1      1  FIRST       10
# 2      2 SECOND       11
# 3      3  THIRD       12
# 4      4 FOURTH       13


dbExecute(con,"
          INSERT INTO action_log(log_id) VALUES(5)")

dbGetQuery(con, "SELECT *, FROM action_log")
# log_id    note priority
# 1      1   FIRST       10
# 2      2  SECOND       11
# 3      3   THIRD       12
# 4      4  FOURTH       13
# 5      5 Pending        1

#UPDATE SET
dbExecute(con,"
          UPDATE action_log
          SET note ='FIFTH' 
          WHERE log_id =  5")
dbGetQuery(con, "SELECT *, FROM action_log")

# log_id   note priority
# 1      1  FIRST       10
# 2      2 SECOND       11
# 3      3  THIRD       12
# 4      4 FOURTH       13
# 5      5  FIFTH        1


#DELETE FROM WHERE
dbExecute(con,"
          DELETE FROM action_log
          WHERE log_id =  5")


dbGetQuery(con, "SELECT *, FROM action_log")

# log_id   note priority
# 1      1  FIRST       10
# 2      2 SECOND       11
# 3      3  THIRD       12
# 4      4 FOURTH       13


#ALTER TABLE ADD COLUMN
dbExecute(con,"
          ALTER TABLE action_log
          ADD COLUMN status INTEGER DEFAULT 0
          ")


# ALTER TABLE DROP COLUMN
dbExecute(con,"
          ALTER TABLE action_log
          DROP COLUMN status")

# ALTER TABLE rename COLUMN
dbExecute(con,"
          ALTER TABLE action_log
          RENAME COLUMN note TO reminder")
dbExecute(con," DROP TABLE IF EXISTS action_log")

dbDisconnect(con)
