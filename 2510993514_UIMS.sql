drop database uims;
create database if not exists UIMS;
use UIMS;

create table DEPARTMENT (
 Department_ID int auto_increment primary key,
 Department_Name varchar(100) not null unique,
 Office_Email varchar(100) not null,
 Location varchar(100)
);

create table COMPANY (
 Company_ID int auto_increment primary key,
 Company_Name varchar(100) not null,
 Industry varchar(60),
 Website varchar(150)
);

create table STUDENT (
 Student_ID int auto_increment primary key,
 First_Name varchar(50) not null,
 Last_Name varchar(50) not null,
 Email varchar(100) not null unique,
 Date_of_Birth date not null,
 CGPA decimal(4,2),
 Department_ID int not null,
 constraint chk_student_cgpa check (CGPA is null or CGPA between 0 and 10),
 constraint fk_student_department foreign key (Department_ID)
 references DEPARTMENT(Department_ID)
 on delete restrict on update cascade
);

create table INTERNSHIP (
 Internship_ID int auto_increment primary key,
 Title varchar(100) not null,
 Start_Date date not null,
 Stipend decimal(10,2),
 Status varchar(10) not null default 'Open',
 Company_ID int not null,
 constraint chk_internship_status
 check (Status in ('Open','Closed','Completed')),
 constraint chk_internship_stipend
 check (Stipend is null or Stipend >= 0),
 constraint fk_internship_company foreign key (Company_ID)
 references COMPANY(Company_ID)
 on delete restrict on update cascade
);

create table MENTOR (
 Mentor_ID int auto_increment primary key,
 Mentor_Name varchar(100) not null,
 Email varchar(100) not null unique,
 Designation varchar(100) not null,
 Company_ID int not null,
 constraint fk_mentor_company foreign key (Company_ID)
 references COMPANY(Company_ID)
 on delete restrict on update cascade
);

create table APPLICATION (
 Application_ID int auto_increment primary key,
 Application_Date date not null,
 Resume_Link varchar(255),
 Status varchar(12) not null default 'Submitted',
 Student_ID int not null,
 Internship_ID int not null,
 constraint chk_application_status check
 (Status in ('Submitted','Shortlisted','Rejected','Withdrawn','Selected')),
 constraint uq_application_student_internship
 unique (Student_ID, Internship_ID),
 constraint fk_application_student foreign key (Student_ID)
 references STUDENT(Student_ID)
 on delete restrict on update cascade,
 constraint fk_application_internship foreign key (Internship_ID)
 references INTERNSHIP(Internship_ID)
 on delete restrict on update cascade
);

create table INTERVIEW (
 Interview_ID int auto_increment primary key,
 Round int not null,
 Interview_Date date not null,
 Result varchar(10) not null default 'Pending',
 Application_ID int not null,
 constraint chk_interview_round check (Round >= 1),
 constraint chk_interview_result check
 (Result in ('Pending','Passed','Failed')),
 constraint uq_interview_application_round unique (Application_ID, Round),
 constraint fk_interview_application foreign key (Application_ID)
 references APPLICATION(Application_ID)
 on delete cascade on update cascade
);

create table OFFER (
 Offer_ID int auto_increment primary key,
 Offer_Date date not null,
 Joining_Date date,
 Status varchar(10) not null default 'Offered',
 Application_ID int not null unique,
 Mentor_ID int,
 constraint chk_offer_status check
 (Status in ('Offered','Accepted','Rejected','Expired')),
 constraint chk_offer_joining_date check
 (Joining_Date is null or Joining_Date >= Offer_Date),
 constraint chk_offer_mentor_status check
 (Mentor_ID is null or Status = 'Accepted'),
 constraint uq_offer_id_mentor unique (Offer_ID, Mentor_ID),
 constraint fk_offer_application foreign key (Application_ID)
 references APPLICATION(Application_ID)
 on delete restrict on update cascade,
 constraint fk_offer_mentor foreign key (Mentor_ID)
 references MENTOR(Mentor_ID)
 on delete restrict on update restrict
);

create table REPORT (
 Report_ID int auto_increment primary key,
 Report_Type varchar(8) not null,
 Submission_Date date not null,
 Status varchar(20) not null default 'Submitted',
 Offer_ID int not null,
 constraint chk_report_type check (Report_Type in ('Mid-term','Final')),
 constraint uq_report_offer_type unique (Offer_ID, Report_Type),
 constraint fk_report_offer foreign key (Offer_ID)
 references OFFER(Offer_ID)
 on delete restrict on update cascade
);

create table EVALUATION (
 Evaluation_ID int auto_increment primary key,
 Evaluation_Date date not null,
 Score decimal(5,2) not null,
 Comments varchar(500),
 Offer_ID int not null unique,
 Mentor_ID int not null,
 constraint chk_evaluation_score check (Score between 0 and 100),
 constraint fk_evaluation_offer foreign key (Offer_ID)
 references OFFER(Offer_ID)
 on delete restrict on update cascade,
 constraint fk_evaluation_mentor foreign key (Mentor_ID)
 references MENTOR(Mentor_ID)
 on delete restrict on update cascade,
 constraint fk_evaluation_supervising_mentor
 foreign key (Offer_ID, Mentor_ID)
 references OFFER(Offer_ID, Mentor_ID)
 on delete restrict on update cascade
);


insert into DEPARTMENT
(Department_ID, Department_Name, Office_Email, Location) values
(1, 'Computer Science', 'cse@university.edu', 'Block A'),
(2, 'Management', 'management@university.edu', 'Block B');

insert into COMPANY
(Company_ID, Company_Name, Industry, Website) values
(101, 'TechNova Solutions', 'Information Technology', 'https://technova.example'),
(102, 'DataBridge Labs', 'Analytics', 'https://databridge.example');

insert into STUDENT
(Student_ID, First_Name, Last_Name, Email, Date_of_Birth, CGPA, Department_ID) values
(2001, 'Aarav', 'Sharma', 'aarav@university.edu', '2005-04-12', 8.60, 1),
(2002, 'Meera', 'Kaur', 'meera@university.edu', '2004-11-02', 9.10, 1);

insert into INTERNSHIP
(Internship_ID, Title, Start_Date, Stipend, Status, Company_ID) values
(3001, 'Software Developer Intern', '2026-06-01', 15000.00, 'Completed', 101),
(3002, 'Data Analyst Intern', '2027-01-10', 12000.00, 'Open', 102);

insert into MENTOR
(Mentor_ID, Mentor_Name, Email, Designation, Company_ID) values
(4001, 'Riya Mehta', 'riya@technova.example', 'Senior Developer', 101),
(4002, 'Kabir Sethi', 'kabir@databridge.example', 'Data Scientist', 102);

insert into APPLICATION
(Application_ID, Application_Date, Resume_Link, Status, Student_ID, Internship_ID) values
(5001, '2026-02-10', 'https://files.example/aarav-cv.pdf', 'Selected', 2001, 3001),
(5002, '2026-11-01', null, 'Submitted', 2002, 3002);

insert into INTERVIEW
(Interview_ID, Round, Interview_Date, Result, Application_ID) values
(6001, 1, '2026-02-15', 'Passed', 5001),
(6002, 2, '2026-02-20', 'Passed', 5001);

insert into OFFER
(Offer_ID, Offer_Date, Joining_Date, Status, Application_ID, Mentor_ID) values
(7001, '2026-02-22', '2026-06-01', 'Accepted', 5001, 4001);

insert into REPORT
(Report_ID, Report_Type, Submission_Date, Status, Offer_ID) values
(8001, 'Mid-term', '2026-07-15', 'Submitted', 7001),
(8002, 'Final', '2026-09-01', 'Submitted', 7001);

insert into EVALUATION
(Evaluation_ID, Evaluation_Date, Score, Comments, Offer_ID, Mentor_ID) values
(9001, '2026-09-05', 92.50, 'Strong technical performance.', 7001, 4001);

-- Triggers 
delimiter //

create trigger trg_offer_selected_application
before insert on OFFER
for each row
begin
 declare app_status varchar(12);
 select Status into app_status
 from APPLICATION where Application_ID = new.Application_ID;
 if app_status <> 'Selected' then
 signal sqlstate '45000'
 set message_text = 'Offer requires a Selected application';
 end if;
end//

create trigger trg_report_accepted_offer
before insert on REPORT
for each row
begin
 declare offer_status varchar(10);
 select Status into offer_status
 from OFFER where Offer_ID = new.Offer_ID;
 if offer_status <> 'Accepted' then
 signal sqlstate '45000'
 set message_text = 'Report requires an Accepted offer';
 end if;
end//

create trigger trg_evaluation_final_report
before insert on EVALUATION
for each row
begin
 declare final_date date;
 select Submission_Date into final_date
 from REPORT
 where Offer_ID = new.Offer_ID and Report_Type = 'Final';
 if final_date is null then
 signal sqlstate '45000'
 set message_text = 'Evaluation requires a Final Report';
 end if;
 if new.Evaluation_Date < final_date then
 signal sqlstate '45000'
 set message_text = 'Evaluation date cannot precede Final Report';
 end if;
end//

delimiter ;


show tables;

-- Table definitions and constraints
describe STUDENT;
describe APPLICATION;
show create table APPLICATION;
show create table OFFER;
show create table EVALUATION;

-- Records in every table
select * from DEPARTMENT;
select * from COMPANY;
select * from STUDENT;
select * from INTERNSHIP;
select * from MENTOR;
select * from APPLICATION;
select * from INTERVIEW;
select * from OFFER;
select * from REPORT;
select * from EVALUATION;

-- Application + student + internship + company
select a.Application_ID, s.First_Name, s.Last_Name,
 i.Title as Internship_Title, c.Company_Name,
 a.Application_Date, a.Status
from APPLICATION a
join STUDENT s on a.Student_ID = s.Student_ID
join INTERNSHIP i on a.Internship_ID = i.Internship_ID
join COMPANY c on i.Company_ID = c.Company_ID;

-- Full placement chain
select s.Student_ID, s.First_Name, s.Last_Name,
 c.Company_Name, i.Title, o.Offer_ID, o.Status as Offer_Status,
 m.Mentor_Name, r.Report_Type, r.Submission_Date,
 e.Score, e.Evaluation_Date
from STUDENT s
join APPLICATION a on a.Student_ID = s.Student_ID
join INTERNSHIP i on a.Internship_ID = i.Internship_ID
join COMPANY c on i.Company_ID = c.Company_ID
join OFFER o on o.Application_ID = a.Application_ID
left join MENTOR m on o.Mentor_ID = m.Mentor_ID
left join REPORT r on r.Offer_ID = o.Offer_ID
left join EVALUATION e on e.Offer_ID = o.Offer_ID
order by s.Student_ID, r.Submission_Date;

-- Interview rounds per application
select a.Application_ID, iv.Round, iv.Interview_Date, iv.Result
from APPLICATION a
join INTERVIEW iv on iv.Application_ID = a.Application_ID
order by a.Application_ID, iv.Round;

--  Derived age 
select Student_ID, First_Name, Last_Name,
 TIMESTAMPDIFF(year, Date_of_Birth, CURDATE()) as Age
from STUDENT;

-- At most one evaluation per offer
select Offer_ID, COUNT(*) as Evaluation_Count
from EVALUATION
group by Offer_ID;



-- Test 1: duplicate application (UNIQUE violation, D1)
 insert into APPLICATION (Application_Date, Status, Student_ID, Internship_ID)
values ('2026-11-02', 'Submitted', 2001, 3001);

-- Test 2: invalid CGPA (CHECK violation)
insert into STUDENT (First_Name, Last_Name, Email, Date_of_Birth, CGPA, Department_ID)
values ('Test', 'User', 'test@university.edu', '2005-01-01', 12.00, 1);

-- Test 3: non-existing department (FOREIGN KEY violation)
-- insert into STUDENT (First_Name, Last_Name, Email, Date_of_Birth, CGPA, Department_ID)
-- values ('Test', 'User2', 'test2@university.edu', '2005-01-01', 7.50, 9999);

-- Test 4: duplicate interview round (UNIQUE violation, D2)
insert into INTERVIEW (Round, Interview_Date, Result, Application_ID)
values (1, '2026-02-25', 'Pending', 5001);

-- Test 5: trigger - offer for a non-Selected application (application 5002 is Submitted)
insert into OFFER (Offer_Date, Status, Application_ID)
values ('2026-11-10', 'Offered', 5002);


use UIMS;
-- Audit table
create table if not exists APPLICATION_AUDIT (
 Audit_ID int auto_increment primary key,
 Application_ID int not null,
 Old_Status varchar(12),
 New_Status varchar(12),
 Changed_By varchar(100),
 Changed_At datetime default CURRENT_TIMESTAMP
);



drop procedure if exists sp_apply_for_internship;

delimiter //
create procedure sp_apply_for_internship(
 in p_student_id int,
 in p_internship_id int,
 in p_resume varchar(255),
 out p_message varchar(100))
begin
 declare v_status varchar(10);

 declare exit handler for 1062
 begin rollback; set p_message = 'Error: student already applied to this internship'; end;
 declare exit handler for 1452
 begin rollback; set p_message = 'Error: invalid student or internship ID'; end;
 declare exit handler for sqlexception
 begin rollback; set p_message = 'Error: unexpected database error'; end;

 start transaction;
 select Status into v_status from INTERNSHIP where Internship_ID = p_internship_id;

 if v_status is null then
  rollback;
  set p_message = 'Error: internship not found';
 elseif v_status <> 'Open' then
  rollback;
  set p_message = CONCAT('Error: internship is ', v_status, ', applications not allowed');
 else
  insert into APPLICATION (Application_Date, Resume_Link, Status, Student_ID, Internship_ID)
  values (CURDATE(), p_resume, 'Submitted', p_student_id, p_internship_id);
  commit;
  set p_message = 'Success: application submitted';
 end if;
end//
delimiter ;


drop procedure if exists sp_issue_offer;

delimiter //
create procedure sp_issue_offer(
 in p_application_id int,
 in p_joining_date date,
 out p_offer_id int,
 out p_message varchar(100))
begin
 declare v_app_status varchar(12);
 declare v_existing int default 0;

 declare exit handler for 3819
 begin rollback; set p_offer_id = null; set p_message = 'Error: joining date cannot be before offer date'; end;
 declare exit handler for sqlexception
 begin rollback; set p_offer_id = null; set p_message = 'Error: offer could not be issued'; end;

 set p_offer_id = null;
 start transaction;
 select Status into v_app_status from APPLICATION where Application_ID = p_application_id;
 select COUNT(*) into v_existing from OFFER where Application_ID = p_application_id;

 if v_app_status is null then
  rollback;
  set p_message = 'Error: application not found';
 elseif v_app_status in ('Rejected','Withdrawn') then
  rollback;
  set p_message = CONCAT('Error: application is ', v_app_status);
 elseif v_existing > 0 then
  rollback;
  set p_message = 'Error: offer already exists for this application';
 else
  update APPLICATION set Status = 'Selected' where Application_ID = p_application_id;
  insert into OFFER (Offer_Date, Joining_Date, Status, Application_ID)
  values (CURDATE(), p_joining_date, 'Offered', p_application_id);
  set p_offer_id = LAST_INSERT_ID();
  commit;
  set p_message = 'Success: offer issued';
 end if;
end//
delimiter ;



-- CURSORS


drop procedure if exists sp_close_expired_internships;

delimiter //
create procedure sp_close_expired_internships(out p_closed_count int)
begin
 declare v_id int;
 declare v_done int default 0;
 declare v_count int default 0;

 declare cur_expired cursor for
  select Internship_ID from INTERNSHIP
  where Status = 'Open' and Start_Date < CURDATE();
 declare continue handler for not found set v_done = 1;
 declare exit handler for sqlexception
 begin rollback; set p_closed_count = -1; end;

 start transaction;
 open cur_expired;
 read_loop: loop
  fetch cur_expired into v_id;
  if v_done = 1 then
   leave read_loop;
  end if;
  update INTERNSHIP set Status = 'Closed' where Internship_ID = v_id;
  set v_count = v_count + 1;
 end loop;
 close cur_expired;
 commit;
 set p_closed_count = v_count;
end//
delimiter ;



drop procedure if exists sp_offer_progress_report;

delimiter //
create procedure sp_offer_progress_report()
begin
 declare v_done int default 0;
 declare v_offer int;
 declare v_student varchar(101);
 declare v_company varchar(100);
 declare v_score decimal(5,2);
 declare v_reports int;
 declare v_progress varchar(40);

 declare cur_offers cursor for
  select o.Offer_ID,
         CONCAT(s.First_Name, ' ', s.Last_Name),
         c.Company_Name,
         e.Score,
         (select COUNT(*) from REPORT r where r.Offer_ID = o.Offer_ID)
  from OFFER o
  join APPLICATION a on a.Application_ID = o.Application_ID
  join STUDENT s on s.Student_ID = a.Student_ID
  join INTERNSHIP i on i.Internship_ID = a.Internship_ID
  join COMPANY c on c.Company_ID = i.Company_ID
  left join EVALUATION e on e.Offer_ID = o.Offer_ID
  where o.Status = 'Accepted';
 declare continue handler for not found set v_done = 1;
 declare exit handler for sqlexception
 begin select 'Error: report could not be generated' as Message; end;

 drop temporary table if exists tmp_progress;
 create temporary table tmp_progress (
  Offer_ID int, Student varchar(101), Company varchar(100),
  Reports_Submitted int, Score decimal(5,2),
  Grade varchar(20), Progress varchar(40));

 open cur_offers;
 read_loop: loop
  fetch cur_offers into v_offer, v_student, v_company, v_score, v_reports;
  if v_done = 1 then
   leave read_loop;
  end if;

  if v_score is not null then
   set v_progress = 'Evaluated';
  elseif v_reports >= 2 then
   set v_progress = 'Reports done - awaiting evaluation';
  elseif v_reports = 1 then
   set v_progress = 'Mid-term submitted';
  else
   set v_progress = 'Not started';
  end if;

  insert into tmp_progress
  values (v_offer, v_student, v_company, v_reports, v_score,
          fn_grade_category(v_score), v_progress);
 end loop;
 close cur_offers;

 select * from tmp_progress order by Offer_ID;
end//
delimiter ;


-- FUNCTIONS


drop function if exists fn_grade_category;

delimiter //
create function fn_grade_category(p_score decimal(5,2))
returns varchar(20)
deterministic
begin
 if p_score is null then
  return 'Not Evaluated';
 elseif p_score < 0 or p_score > 100 then
  return 'Invalid Score';
 elseif p_score >= 85 then
  return 'Distinction';
 elseif p_score >= 70 then
  return 'Good';
 elseif p_score >= 50 then
  return 'Pass';
 else
  return 'Fail';
 end if;
end//
delimiter ;



drop function if exists fn_application_count;

delimiter //
create function fn_application_count(p_internship_id int)
returns int
reads sql data
begin
 declare v_exists int default 0;
 declare v_count int default 0;
 declare exit handler for sqlexception return -1;

 select COUNT(*) into v_exists from INTERNSHIP
 where Internship_ID = p_internship_id;
 if v_exists = 0 then
  return -1;
 end if;

 select COUNT(*) into v_count from APPLICATION
 where Internship_ID = p_internship_id;
 return v_count;
end//
delimiter ;


-- TRIGGERS

drop trigger if exists trg_application_status_audit;

delimiter //
create trigger trg_application_status_audit
after update on APPLICATION
for each row
begin
 if old.Status <> new.Status then
  insert into APPLICATION_AUDIT (Application_ID, Old_Status, New_Status, Changed_By)
  values (old.Application_ID, old.Status, new.Status, CURRENT_USER());
 end if;
end//
delimiter ;


drop trigger if exists trg_interview_validation;

delimiter //
create trigger trg_interview_validation
before insert on INTERVIEW
for each row
begin
 declare v_status varchar(12);
 declare v_app_date date;
 declare v_prev varchar(10);

 select Status, Application_Date into v_status, v_app_date
 from APPLICATION where Application_ID = new.Application_ID;

 if v_status in ('Rejected','Withdrawn') then
  signal sqlstate '45000'
  set message_text = 'Interview not allowed: application is Rejected or Withdrawn';
 end if;

 if new.Interview_Date < v_app_date then
  signal sqlstate '45000'
  set message_text = 'Interview date cannot be before the application date';
 end if;

 if new.Round > 1 then
  select Result into v_prev from INTERVIEW
  where Application_ID = new.Application_ID and Round = new.Round - 1;
  if v_prev is null or v_prev <> 'Passed' then
   signal sqlstate '45000'
   set message_text = 'Previous interview round must be Passed first';
  end if;
 end if;
end//
delimiter ;

use UIMS;


-- 1. FUNCTIONS
select fn_grade_category(92.5) as Grade_92_5, fn_grade_category(60) as Grade_60, fn_grade_category(null) as Grade_NULL, fn_grade_category(150) as Grade_150;
select Evaluation_ID, Score, fn_grade_category(Score) as Grade from EVALUATION;
select Internship_ID, Title, fn_application_count(Internship_ID) as Applications from INTERNSHIP;
select fn_application_count(9999) as Missing_Internship;

-- 2. TRIGGER 1 (audit)
update APPLICATION set Status = 'Shortlisted' where Application_ID = 5002;
select * from APPLICATION_AUDIT;

-- 3. TRIGGER 2 (valid insert)
insert into INTERVIEW (Round, Interview_Date, Result, Application_ID) values (1, '2026-11-15', 'Passed', 5002);
select * from INTERVIEW where Application_ID = 5002;
insert into INTERVIEW (Round, Interview_Date, Result, Application_ID)
values (2, '2026-10-01', 'Pending', 5002);                   -- date before application
insert into INTERVIEW (Round, Interview_Date, Result, Application_ID)
values (3, '2026-11-20', 'Pending', 5002);

-- 4. PROCEDURE 1 (apply for internship)
call sp_apply_for_internship(2001, 3002, 'https://files.example/aarav-cv.pdf', @msg1);
select @msg1 as Result_Success;
call sp_apply_for_internship(2001, 3002, null, @msg2);
select @msg2 as Result_Duplicate;
call sp_apply_for_internship(2001, 3001, null, @msg3);
select @msg3 as Result_Not_Open;
call sp_apply_for_internship(9999, 3002, null, @msg4);
select @msg4 as Result_Invalid_Student;
select * from APPLICATION;

-- 5. PROCEDURE 2 (issue offer)
call sp_issue_offer(5002, '2027-01-10', @offer1, @omsg1);
select @offer1 as Offer_ID, @omsg1 as Result_Success;
call sp_issue_offer(5002, '2027-01-10', @offer2, @omsg2);
select @offer2 as Offer_ID, @omsg2 as Result_Already_Exists;
call sp_issue_offer(9999, '2027-01-10', @offer3, @omsg3);
select @offer3 as Offer_ID, @omsg3 as Result_Not_Found;
select * from OFFER;
select * from APPLICATION_AUDIT;

-- 6. CURSOR 1 (close expired internships)
insert into INTERNSHIP (Internship_ID, Title, Start_Date, Stipend, Status, Company_ID) values
(3003, 'Cloud Intern', '2026-10-01', 10000.00, 'Open', 101),
(3004, 'BI Intern', '2026-11-15', 11000.00, 'Open', 102);
select Internship_ID, Title, Start_Date, Status from INTERNSHIP;
call sp_close_expired_internships(@closed);
select @closed as Internships_Closed;
select Internship_ID, Title, Start_Date, Status from INTERNSHIP;

-- 7. CURSOR 2 (progress report)
call sp_offer_progress_report();