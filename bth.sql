CREATE DATABASE cntt8_session7;
USE cntt8_session7;
CREATE TABLE Courses (
    course_id int PRIMARY KEY auto_increment,
    course_name VARCHAR(100) NOT NULL unique,
    duration VARCHAR(50),
    course_status ENUM('Hoạt động', 'Không hoạt động') DEFAULT 'Hoạt động'
);
CREATE TABLE Subjects (
    subject_id VARCHAR(4) PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL unique,
    credits INT NOT NULL,
    subject_status ENUM('Hoạt động', 'Không hoạt động') DEFAULT 'Hoạt động',
    course_id int,
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);
CREATE TABLE Students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    birth_year INT not null,
    gender ENUM('Nam', 'Nữ'),
    phone VARCHAR(15) unique,
    address VARCHAR(200),
    student_status ENUM('Đang học', 'Bảo lưu', 'Đình chỉ', 'Tốt nghiệp') DEFAULT 'Đang học'
);
CREATE TABLE Cccd (
    id int PRIMARY KEY auto_increment,
    cccd_number VARCHAR(15) UNIQUE NOT NULL,
    issue_date DATE,
    issue_place VARCHAR(100),
    student_id VARCHAR(5) UNIQUE,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);
CREATE TABLE registrations (
    regist_id int PRIMARY KEY auto_increment,
    subject_id VARCHAR(4),
    student_id VARCHAR(5),
    score DECIMAL(4,2),
    regist_date DATE default(current_date),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);
INSERT INTO Courses (course_name, duration, course_status) VALUES
('CNTT Cơ bản', '6 tháng', 'Hoạt động'),
('CNTT Nâng cao', '12 tháng', 'Hoạt động'),
('Quản trị mạng', '9 tháng', 'Không hoạt động'),
('Phát triển phần mềm', '12 tháng', 'Hoạt động'),
('Khoa học dữ liệu', '18 tháng', 'Hoạt động');
INSERT INTO Subjects (subject_id, subject_name, credits, subject_status, course_id) VALUES
('MH01', 'Toán A1', 2, 'Hoạt động', 1),
('MH02', 'Lập trình C', 3, 'Hoạt động', 1),
('MH03', 'Cơ sở dữ liệu', 3, 'Hoạt động', 2),
('MH04', 'Mạng máy tính', 3, 'Không hoạt động', 3),
('MH05', 'Python cơ bản', 2, 'Hoạt động', 5),
('MH06', 'CSDL', 3, 'Không hoạt động', null),
('MH07', 'Java', 2, 'Hoạt động', null);
INSERT INTO Students (student_id, full_name, birth_year, gender, phone, address, student_status) VALUES
('SV001', 'Nguyễn Văn A', 2002, 'Nam', '0912345678', 'Hà Nội', 'Đang học'),
('SV002', 'Trần Thị B', 2001, 'Nữ', '0912345679', 'Hải Phòng', 'Đang học'),
('SV003', 'Lê Văn C', 2000, 'Nam', '0912345680', 'Nam Định', 'Bảo lưu'),
('SV004', 'Phạm Thị D', 2002, 'Nữ', '0912345681', 'Hà Nội', 'Đình chỉ'),
('SV005', 'Hoàng Văn E', 1999, 'Nam', '0912345682', 'Thái Bình', 'Tốt nghiệp');
INSERT INTO Cccd (cccd_number, issue_date, issue_place, student_id) VALUES
('012345678901', '2020-01-01', 'Hà Nội', 'SV001'),
('012345678902', '2020-02-01', 'Hải Phòng', 'SV002'),
('012345678903', '2020-03-01', 'Nam Định', 'SV003'),
('012345678904', '2020-04-01', 'Hà Nội', 'SV004'),
('012345678905', '2020-05-01', 'Thái Bình', 'SV005');
INSERT INTO Registrations (subject_id, student_id, score, regist_date) VALUES
('MH01', 'SV001', 8, '2023-09-01'),
('MH02', 'SV001', 7.5, '2023-09-01'),
('MH03', 'SV002', 9, '2023-09-02'),
('MH04', 'SV003', 6.5, '2023-09-03'),
('MH05', 'SV005', 8, '2023-09-04');

-- a. Lấy thông tin các sinh viên gồm: mã sinh viên, tên sinh viên, số điện thoại, địa chỉ 
select student_id, full_name, phone, address from Students;
-- b. Lấy thông tin các môn học chưa thuộc khóa học gồm: mã khóa học, tên khóa học, số tín chỉ
select subject_id, subject_name, credits
from Subjects
where course_id IS NULL;
-- c. Lấy các mã khóa học đã có môn học
select distinct course_id
from Subjects
where course_id IS NOT NULL;
/* d. Lấy thông tin các đăng ký gồm: mã sinh viên, tên sinh viên, ngày đăng ký, 
 tên môn học đăng ký, điểm môn học, số căn cước công dân sắp xếp theo năm sinh giảm dần*/
select s.student_id, s.full_name, r.regist_date, sub.subject_name, r.score, c.cccd_number
from Registrations r inner join Students s on r.student_id = s.student_id
						inner join Subjects sub on r.subject_id = sub.subject_id
							inner join Cccd c on s.student_id = c.student_id
order by s.birth_year desc;

/* Tính tổng số lần đăng ký của từng môn học
Bảng liên quan: Registrations (chứa đăng ký), Subjects (để lấy tên môn học)
Hàm tính toán: COUNT
Nhóm theo: student_id
*/
select s.subject_name, count(*)
from Registrations r inner join Subjects s on r.subject_id = s.subject_id
group by s.subject_name;

/* Thống kê số môn học của từng khóa học
Bảng liên quan: Subjects (chứa môn học), Courses (khóa học)
Hàm tính toán: COUNT
Nhóm theo: course_id
*/
select c.course_id, c.course_name, count(s.subject_id)
from Courses c left join Subjects s on c.course_id = s.course_id
group by c.course_id;

/*Tính điểm trung bình của sinh viên
Bảng liên quan: Registrations (chứa điểm), Students
Hàm tính toán: AVG
Nhóm theo: student_id
*/
select s.student_id, s.full_name, avg(r.score)
from Students s inner join Registrations r on s.student_id = r.student_id
group by s.student_id;

/*Lấy thông tin các môn học có điểm trung bình > 5
Bảng liên quan: Registrations, Subjects, Courses
Hàm tính toán: AVG
Nhóm theo: subject_id
Điều kiện lọc: HAVING AVG > 5.
*/
select s.subject_name, c.course_name
from Subjects s inner join Courses c on s.course_id = c.course_id
					inner join Registrations r on s.subject_id = r.subject_id
group by s.subject_name
having avg(r.score) > 5;
/*
Lấy thông tin các đăng ký có điểm lớn nhất
Bảng liên quan: Registrations, Students, Subjects
Hàm tính toán: MAX (dùng trong subquery)
*/
select s.student_id, s.full_name, sub.subject_name, r.score
from Registrations r inner join Students s on r.student_id = s.student_id
						inner join Subjects sub on r.subject_id = sub.subject_id
where r.score = (
	select max(score) from Registrations
);
/*
Bảng liên quan: Registrations, Students, Subjects, Courses
Hàm tính toán: AVG để tìm môn học có điểm trung bình cao nhất
Truy vấn lồng: tìm subject_id có AVG lớn nhất, sau đó lấy sinh viên đăng ký môn đó
Tuổi: tính bằng 2026 - birth_year
*/
SELECT st.student_id, st.full_name, (2026 - st.birth_year) as age, sub.subject_name, c.course_name
from Students st inner join Registrations r on st.student_id = r.student_id
					inner join Subjects sub on r.subject_id = sub.subject_id
						inner join Courses c on sub.course_id = c.course_id
where sub.subject_id = (
    select subject_id
    from Registrations
    group by subject_id
    order by avg(score) desc
    limit 1
);
