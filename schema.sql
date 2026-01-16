create database healthcare_projects;
use healthcare_projects;

create table patients(
patient_id int primary key,
patient_name varchar(50),
gender varchar(1),
age int,
city varchar(20),
registration_date date
);

create table doctors(
doctor_id int primary key,
doctor_name varchar(50),
specialization varchar(50),
experience_years int
);

create table appointments(
appointment_id int primary key,
patient_id int,
doctor_id int,
appointment_date date,
appointment_status varchar(20),
foreign key (patient_id) references patients(patient_id),
foreign key (doctor_id) references doctors(doctor_id)
);

create table treatment(
treatment_id int primary key,
appointment_id int,
treatment_type varchar(50),
treatment_cost int,
foreign key (appointment_id) references appointments(appointment_id)
);

create table billing(
bill_id int primary key,
patient_id int,
bill_date date,
total_amount int,
payment_status varchar(20),
foreign key (patient_id) references patients(patient_id)
);
show tables;

insert into patients value(1,'arun','m',34,'chennai','2023-01-10');
insert into patients value(2,'divya','f',28,'bangalore','2023-02-12');
insert into patients value(3,'ramesh','m',45,'hyderabad','2023-01-15');

select * from patients;

insert into doctors value(101,'DR.kumar','cardiology',12);
insert into doctors value(102,'DR.meena','neurology',8);
insert into doctors value(103,'DR.john','orthopedics',10);

select * from doctors;

insert into appointments value(1001,1,101,'2023-04-01','completed');
insert into appointments value(1002, 2, 102, '2023-04-03', 'completed');
insert into appointments value(1003,3,103,'2023-04-05','completed');

select * from appointments;

set sql_safe_updates = 0;
update appointments set appointment_status = 'cancelled' where patient_id = 3;

insert into treatment values(501, 1001, 'ECG',3000);
insert into treatment values(502, 1002, 'MRI scan',8000);

select * from treatment;

insert into billing values(9001, 1, '2023-04-01', 3000, 'paid');
insert into billing values(9002, 2, '2023-04-03', 8000, 'pending');

select * from billing;

Patients with latest appointment status
select p.patient_name , a.appointment_status, a.appointment_date 
from patients p 
join appointments a on p.patient_id = a.patient_id ;

Doctors with zero appointments
select d.doctor_name, d.doctor_id 
from doctors d 
left join appointments a on a.doctor_id = d.doctor_id 
where a.appointment_id is null;

Total revenue only from completed appointments
select sum(t.treatment_cost) as total_revenue
from appointments a join treatment t on a.appointment_id = t.appointment_id
where a.appointment_status = 'completed';

Cancelled appointments %
SELECT 
    ROUND(
        SUM(CASE WHEN appointment_status = 'Cancelled' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
    2
    ) AS cancelled_percentage
FROM appointments;

Rank doctors by revenue (Window Function)
select d.doctor_name, sum(t.treatment_cost) as revenue, 
rank() over (order by sum(t.treatment_cost)desc) as revenue_rank
from doctors d join appointments a on d.doctor_id = a.doctor_id join treatment t on t.appointment_id = a.appointment_id
 where a.appointment_status = 'completed'
 group by d.doctor_name
 order by revenue desc;