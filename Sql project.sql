create database healthcare;
use healthcare;
select*from healthcare.patients;
-- Find total number of patients.
select count(patient_name) from healthcare.patients;
-- Gender-wise patient count.
select count(patient_name), gender from healthcare.patients group by gender;
-- City-wise patient distribution.
select count(patient_name),city from healthcare.patients group by city;
-- Patients registered month-wise.
select MONTH(registration_date) as Month,count(patient_name) from healthcare.patients group by Month(registration_date);
-- Patients registered after a specific date.
select patient_name from healthcare.patients where registration_date>'2022-11-25';
-- Age-wise patient grouping (20–30, 31–40, etc.).
select
	case
		when age between 20 and 30 then '20-30'
		when age between 31 and 40 then '31-40'
		when age>40 then 'Above 40'
		else 'Below 20'
	end as age_group,
	count(*) as patient_count 
from healthcare.patients
group by age_group
order by age_group;
-- Average age of patients.
select avg(age)from healthcare.patients;
-- Senior citizens count (age > 60).
select count(patient_name) from healthcare.patients where age>60;
-- Patients from Chennai who registered after 2023.
select * from healthcare.patients where city='chennai' and registration_date >2023;
-- Top 5 cities with highest patients.
select city, count(patient_id) as total_patients from healthcare.patients group by city order by total_patients desc limit 5;

select*from healthcare.doctors;
-- Total number of doctors.
select count(doctor_name) from healthcare.doctors;
-- Specialization-wise doctor count.
select count(doctor_name),specialization from healthcare.doctors group by specialization;
-- Average experience by specialization.
select avg(experience_years),specialization from healthcare.doctors group by specialization;
-- Doctors with experience greater than 10 years.
select count(doctor_name) from healthcare.doctors where experience_years>10;
-- List doctors with their specialization.
-- Most experienced doctor.
select * from healthcare.doctors order by experience_years desc limit 1;
-- Least experienced doctor.
select*from healthcare.doctors order by experience_years asc limit 1;
-- Doctors without any appointments.
select d.doctor_id,d.doctor_name from healthcare.doctors d JOIN healthcare.appointments a on d.doctor_id=a.doctor_id WHERE a.appointment_id=0;
-- Doctor count per experience range.
select count(doctor_name) from healthcare.doctors group by experience_years;
-- Top 3 most experienced doctors.
select * from healthcare.doctors order by experience_years desc limit 3;

select*from healthcare.appointments;
-- Total number of appointments.
select count(appointment_id)from healthcare.appointments;
-- Doctor-wise appointment count.
select doctor_name, count(appointment_id)as appointment_count from healthcare.doctors d join healthcare.appointments a on d.doctor_id=a.doctor_id group by d.doctor_name;
-- Patient-wise visit count.
select patient_name, count(visit_date) as visit_count from healthcare.patients p join healthcare.appointments a on p.patient_id=a.patient_id group by patient_name;
-- Month-wise appointment trend.
select month(visit_date)as month,count(appointment_id) from healthcare.appointments group by month;
-- Disease-wise appointment count.
select count(appointment_id),disease from healthcare.appointments group by disease;
-- Most frequently treated disease.
select max(disease) from healthcare.appointments;
-- Patients with more than 3 visits.
select patient_id,count(*) as visit_count from healthcare.appointments group by patient_id having count(*)>=1;
-- Doctors who treated more than 50 patients.
select d.doctor_id, count(patient_id) as patient_count from healthcare.doctors d
join healthcare.appointments a on d.doctor_id=a.doctor_id group by d.doctor_id,d.doctor_name having count(a.patient_id)>20;
-- Patients who visited in the last 6 months.
SELECT *FROM healthcare.patients p JOIN healthcare.appointments a ON p.patient_id = a.patient_id WHERE visit_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH);
-- First and last visit date per patient
SELECT p.patient_id,p.patient_name,MIN(visit_date) AS first_visit,MAX(visit_date) AS last_visit
FROM healthcare.patients p JOIN healthcare.appointments a ON p.patient_id = a.patient_id GROUP BY patient_id,patient_name;


select*from healthcare.billing;
-- Total hospital revenue.
select sum(bill_amount) from healthcare.billing;
-- Average bill amount.
select avg(bill_amount) from healthcare.billing;
-- Payment mode-wise revenue.
select sum(bill_amount),payment_mode from healthcare.billing group by payment_mode;
-- Payment mode-wise transaction count.
select count(bill_id),payment_mode from healthcare.billing group by payment_mode;
-- Highest and lowest bill amount.
select max(bill_amount)from healthcare.billing;
select min(bill_amount)from healthcare.billing;
-- Day-wise revenue.
select day(payment_date) as day, sum(bill_amount) from healthcare.billing group by day(payment_date);
-- Month-wise revenue trend.
select month(payment_date)as month, sum(bill_amount) from healthcare.billing group by month(payment_date);
-- Appointments with bill amount > average bill.
select * from healthcare.billing where bill_amount>(select avg(bill_amount)from healthcare.billing);
-- Patients with total bill > 50,000.
SELECT p.patient_id,p.patient_name,SUM(b.bill_amount) AS total_bill FROM healthcare.patients p
JOIN healthcare.appointments a ON p.patient_id = a.patient_id
JOIN healthcare.billing b ON a.appointment_id = b.appointment_id
GROUP BY p.patient_id, p.patient_name HAVING SUM(b.bill_amount) > 1400;
-- Top 10 highest bills.
select *from healthcare.billing order by bill_amount desc limit 10;

-- City-wise revenue.
select city, sum(bill_amount) as revenue from healthcare.patients p 
join healthcare.appointments a on p.patient_id=a.patient_id
join healthcare.billing b on b.appointment_id=a.appointment_id group by city;
-- Doctor-wise revenue.
select doctor_name, sum(bill_amount) as revenue from healthcare.doctors d
join healthcare.appointments a on d.doctor_id=a.doctor_id
join healthcare.billing b on a.appointment_id=b.appointment_id group by doctor_name;
-- Specialization-wise revenue.
select specialization, sum(bill_amount) as revenue from healthcare.doctors d
join healthcare.appointments a on d.doctor_id=a.doctor_id
join healthcare.billing b on a.appointment_id=b.appointment_id group by specialization;
-- Patient-wise total spending.
select patient_name, sum(bill_amount) as total_spending from healthcare.patients p
join healthcare.appointments a on p.patient_id=a.patient_id
join healthcare.billing b on a.appointment_id=b.appointment_id group by patient_name;
-- Top 3 doctors by revenue.
select doctor_name, sum(bill_amount) as revenue from healthcare.doctors d
join healthcare.appointments a on d.doctor_id=a.doctor_id
join healthcare.billing b on a.appointment_id=b.appointment_id group by doctor_name order by revenue desc limit 3;
-- Repeat patients vs new patients.
select
    case
		when appointment_id=1 then "New_Patient"
		else "Repeat_Patient"
    end as patient_type,
    count(distinct p.patient_id) as total_patient 
from healthcare.patients p
join healthcare.appointments a
on p.patient_id=a.patient_id
group by patient_type;

-- Patients consulting multiple doctors.
SELECT p.patient_id,p.patient_name,COUNT(DISTINCT a.doctor_id) AS doctor_count
FROM healthcare.patients p JOIN healthcare.appointments a ON p.patient_id = a.patient_id
GROUP BY p.patient_id, p.patient_name HAVING COUNT(DISTINCT a.doctor_id) > 1;
-- Disease-wise revenue.
select disease,sum(bill_amount) as revenue from healthcare.billing b
join healthcare.appointments a on a.appointment_id=b.appointment_id group by disease order by revenue;
-- Doctor performance based on revenue.
select
	doctor_name, 
	case
		when sum(bill_amount) between 30000 and 40000 then 'A'
        when sum(bill_amount) between 20000 and 29000 then 'B'
        when sum(bill_amount) between 10000 and 19000 then 'C'
        else 'D'
	end as doctor_performance
from healthcare.doctors d
join healthcare.appointments a on d.doctor_id=a.doctor_id
join healthcare.billing b on a.appointment_id=b.appointment_id 
group by doctor_name;
-- High-value patients identification.
SELECT p.patient_id,p.patient_name
FROM healthcare.patients p
JOIN healthcare.appointments a ON p.patient_id = a.patient_id
JOIN healthcare.billing b ON a.appointment_id = b.appointment_id
GROUP BY p.patient_id, p.patient_name HAVING SUM(b.bill_amount) > 500;



