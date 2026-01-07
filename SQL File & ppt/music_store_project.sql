create database music;
drop database music;
use music;
-- 1. Genre and MediaType

CREATE TABLE Genre (
	genre_id INT PRIMARY KEY,
	name VARCHAR(120)
);

CREATE TABLE MediaType (
	media_type_id INT PRIMARY KEY,
	name VARCHAR(120)
);

-- 2. Employee
CREATE TABLE Employee (
	employee_id INT PRIMARY KEY,
	last_name VARCHAR(120),
	first_name VARCHAR(120),
	title VARCHAR(120),
	reports_to INT,
  levels VARCHAR(255),
	birthdate DATE,
	hire_date DATE,
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100)
);

-- 3. Customer
CREATE TABLE Customer (
	customer_id INT PRIMARY KEY,
	first_name VARCHAR(120),
	last_name VARCHAR(120),
	company VARCHAR(120),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	country VARCHAR(100),
	postal_code VARCHAR(20),
	phone VARCHAR(50),
	fax VARCHAR(50),
	email VARCHAR(100),
	support_rep_id INT,
	FOREIGN KEY (support_rep_id) REFERENCES Employee(employee_id)
);

-- 4. Artist
CREATE TABLE Artist (
	artist_id INT PRIMARY KEY,
	name VARCHAR(120)
);

-- 5. Album
CREATE TABLE Album (
	album_id INT PRIMARY KEY,
	title VARCHAR(160),
	artist_id INT,
	FOREIGN KEY (artist_id) REFERENCES Artist(artist_id)
);

-- 6. Track
CREATE TABLE Track (
	track_id INT PRIMARY KEY,
	name VARCHAR(200),
	album_id INT,
	media_type_id INT,
	genre_id INT,
	composer VARCHAR(220),
	milliseconds INT,
	bytes INT,
	unit_price DECIMAL(10,2),
	FOREIGN KEY (album_id) REFERENCES Album(album_id),
	FOREIGN KEY (media_type_id) REFERENCES MediaType(media_type_id),
	FOREIGN KEY (genre_id) REFERENCES Genre(genre_id)
);

-- 7. Invoice
CREATE TABLE Invoice (
	invoice_id INT PRIMARY KEY,
	customer_id INT,
	invoice_date DATE,
	billing_address VARCHAR(255),
	billing_city VARCHAR(100),
	billing_state VARCHAR(100),
	billing_country VARCHAR(100),
	billing_postal_code VARCHAR(20),
	total DECIMAL(10,2),
	FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

-- 8. InvoiceLine
CREATE TABLE InvoiceLine (
	invoice_line_id INT PRIMARY KEY,
	invoice_id INT,
	track_id INT,
	unit_price DECIMAL(10,2),
	quantity INT,
	FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);

-- 9. Playlist
CREATE TABLE Playlist (
 	playlist_id INT PRIMARY KEY,
	name VARCHAR(255)
);

-- 10. PlaylistTrack
CREATE TABLE PlaylistTrack (
	playlist_id INT,
	track_id INT,
	PRIMARY KEY (playlist_id, track_id),
	FOREIGN KEY (playlist_id) REFERENCES Playlist(playlist_id),
	FOREIGN KEY (track_id) REFERENCES Track(track_id)
);
insert into Employee(employee_id,last_name,first_name,title,levels,birthdate,hire_date,address,city,state,country,postal_code,phone,fax,email) 
values(9,'Madan','Mohan','Senior General Manager','L7','1961-01-26','2016-01-14','1008 Vrinda Ave MT','Edmonton','AB','Canada','T5K 2N1','+1 (780) 428-9482','+1 (780) 428-3457','madan.mohan@chinookcorp.com');
﻿

select count(*) from music.Employee;

SHOW VARIABLES LIKE 'secure_file_priv';

-- Use the following SQL command to import track.csv:
LOAD DATA INFILE  "C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/track.csv"
INTO TABLE  track
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(track_id, name, album_id, media_type_id, genre_id, composer, milliseconds, bytes, unit_price);




-- Show everything from all tables
SELECT * FROM Genre;
SELECT * FROM MediaType;
SELECT * FROM Employee;
SELECT * FROM Customer;
SELECT * FROM Artist;
SELECT * FROM Album;
SELECT * FROM Track;
SELECT * FROM Invoice;
SELECT * FROM InvoiceLine;
SELECT * FROM Playlist;
SELECT * FROM PlaylistTrack;

select * from Employee;
-- 1. Who is the senior most employee based on job title? 
select  first_name, last_name, title
from  employee
where title = 'Senior General Manager';

-- 2. Which countries have the most Invoices?
select * from invoice;

select billing_country, COUNT(*) AS total_invoices
from invoice
group by billing_country
order by total_invoices DESC;


-- 3. What are the top 3 values of total invoice?
select * from invoice;

select  total,billing_country
from invoice
order by total DESC
limit  3;

-- 4. Which city has the best customers? - We would like to throw a promotional Music Festival in the city we made the most money. Write a query that returns one city that has the highest sum of invoice totals. Return both the city name & sum of all invoice totals
select * from invoice;

select billing_city, SUM(total) AS total_amount
from invoice
group by billing_city
order by total_amount DESC
limit 1;


select * from Employee;
select * from invoice;
-- 5. Who is the best customer? - The customer who has spent the most money will be declared the best customer. Write a query that returns the person who has spent the most money

select c.customer_id, c.first_name, c.last_name, SUM(i.total) AS total_spent
from  customer c
join invoice i ON c.customer_id = i.customer_id
group by c.customer_id, c.first_name, c.last_name
order by total_spent DESC
LIMIT 1;

-- 6. Write a query to return the email, first name, last name, & Genre of all Rock Music listeners. Return your list ordered alphabetically by email starting with A
select distinct c.email, c.first_name, c.last_name, g.name AS genre
from  customer c
join invoice i ON c.customer_id = i.customer_id
join invoiceline il ON i.invoice_id = il.invoice_id
join track t ON il.track_id = t.track_id
join genre g ON t.genre_id = g.genre_id
where  g.name = 'Rock'
ORDER BY c.email ASC;


-- 7. Let's invite the artists who have written the most rock music in our dataset. Write a query that returns the Artist name and total track count of the top 10 rock bands 

-- Find artists with the most Rock songs
select ar.name as artist_name, COUNT(t.track_id) as total_tracks
from  artist ar
join album al ON ar.artist_id = al.artist_id
join track t ON al.album_id = t.album_id
join genre g ON t.genre_id = g.genre_id
where g.name = 'Rock'
group by ar.name
order by total_tracks DESC
limit 10;

-- 8. Return all the track names that have a song length longer than the average song length.- Return the Name and Milliseconds for each track. Order by the song length, with the longest songs listed first
select * from track;

select `name`, milliseconds
from track
where  milliseconds > (select avg(milliseconds) from track)
order by milliseconds desc;

-- 9. Find how much amount is spent by each customer on artists? Write a query to return customer name, artist name and total spent 
select  c.first_name, c.last_name, ar.name AS artist_name,SUM(il.unit_price * il.quantity) AS total_spent
from customer c
join invoice i on c.customer_id = i.customer_id
join invoiceline il on i.invoice_id = il.invoice_id
join track t on il.track_id = t.track_id
join album al on t.album_id = al.album_id
join artist ar on al.artist_id = ar.artist_id
group by  c.first_name, c.last_name, ar.name
order by total_spent DESC;

-- 10. We want to find out the most popular music Genre for each country. We determine the most popular genre as the genre with the highest amount of purchases. Write a query that returns each country along with the top Genre. For countries where the maximum number of purchases is shared, return all Genres
WITH genre_sales AS (
    SELECT c.country, g.name AS genre_name, COUNT(il.quantity) AS purchases
    FROM customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    JOIN invoiceline il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN genre g ON t.genre_id = g.genre_id
    GROUP BY c.country, g.name
) ,ranked_genre AS (
    SELECT country, genre_name, purchases,
           RANK() OVER (PARTITION BY country ORDER BY purchases DESC) AS rnk
    FROM genre_sales
)
SELECT country, genre_name, purchases
FROM ranked_genre
WHERE rnk = 1;
-- 11. Write a query that determines the customer that has spent the most on music for each country. Write a query that returns the country along with the top customer and how much they spent. For countries where the top amount spent is shared, provide all customers who spent this amount

-- Find top customer per country based on invoice total
WITH customer_spending AS (
    SELECT c.country, c.customer_id,
           c.first_name || ' ' || c.last_name AS customer_name,
           SUM(i.total) AS total_spent
    FROM Customer c
    JOIN Invoice i ON c.customer_id = i.customer_id
    GROUP BY c.country, c.customer_id, customer_name
),
ranked_customers AS (
    SELECT country, customer_id, customer_name, total_spent,
           RANK() OVER (PARTITION BY country ORDER BY total_spent DESC) AS rnk
    FROM customer_spending
)
SELECT country, customer_name, total_spent
FROM ranked_customers
WHERE rnk = 1;
