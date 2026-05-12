create database StudentManagement;
use StudentManagement;

create table students (
	student_id VARCHAR(5) PRIMARY KEY,
	full_name VARCHAR(50) NOT NULL,
	total_debt DECIMAL(10,2) DEFAULT 0
);

create table subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
	subject_name VARCHAR(50) NOT NULL,
	credits INT CHECK (credits > 0)
);

create table grades ( 
	student_id VARCHAR(5),
	subject_id VARCHAR(5),
	score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
	PRIMARY KEY (student_id, subject_id),
	FOREIGN KEY (student_id) references students (student_id),
	FOREIGN KEY (subject_id) references subjects (subject_id)
);

create table grade_log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
	student_id VARCHAR(5),
	old_score DECIMAL(4,2),
	new_score DECIMAL(4,2),
	change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (student_id) references students (student_id)
);

-- 1
DELIMITER //

create trigger tg_check_score
BEFORE INSERT on grades
for each row
begin
	if new.score < 0 then
		set new.score = 0;
	elseif new.score > 0 then
		set new.score = 10;
	end if;
end//

DELIMITER ;

-- 2
start transaction;
	insert into students(student_id, full_name)
	values('SV02', 'Ha Bich Ngoc');
    
	update students
	set total_debt = 5000000
	where student_id = 'SV02';
commit;

-- 3
DELIMITER //

create trigger tg_log_grade_update
AFTER UPDATE on grades
for each row
begin
	if old.score <> new.score then
		insert into grade_log (student_id, old_score, new_score, change_date)
		values (old.student_id, old.score, new.score, now());
    end if;
end//

DELIMITER ;

-- 4
DELIMITER //

create procedure sp_pay_tuition(
	in st_id varchar(5),
    in debt int
)

begin
	start transaction;
	
	if student_id = st_id then
		set total_debt = total_debt - debt;
	elseif total_debt < 0 then
		ROLLBACK;
	else 
		COMMIT;
	end if;
end//

DELIMITER ;

call sp_pay_tuition ('SV01', 2000000);

-- 5
DELIMITER //

create trigger tg_prevent_pass_update
BEFORE UPDATE on grades
for each row
begin
	if OLD.score >= 4.0 then
		SIGNAL SQLSTATE '45000' 
        set message_text = 'Lỗi: không thể sửa điểm đã qua môn';
	end if;
end//

DELIMITER ;