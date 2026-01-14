SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS passenger;
DROP TABLE IF EXISTS reservation;
DROP TABLE IF EXISTS in_a_reservation;
DROP TABLE IF EXISTS has_ticket;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS flight;
DROP TABLE IF EXISTS weekly_schedule;
DROP TABLE IF EXISTS day;
DROP TABLE IF EXISTS year;
DROP TABLE IF EXISTS destination;
DROP TABLE IF EXISTS route;
DROP PROCEDURE IF EXISTS addYear;
DROP PROCEDURE IF EXISTS addDay;
DROP PROCEDURE IF EXISTS addRoute;
DROP PROCEDURE IF EXISTS addDestination;
DROP PROCEDURE IF EXISTS addFlight;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE passenger(
	name VARCHAR(30),
	passport_number integer PRIMARY KEY,
	ticket_number integer
);

CREATE TABLE reservation(
	reservation_number integer PRIMARY KEY NOT NULL auto_increment,
	flight_number integer,
    email VARCHAR(30),
    contact_passport_number integer,
    phone_number BIGINT
);

CREATE TABLE in_a_reservation(
	reservation_number integer,
    passport_number integer,
    PRIMARY KEY(reservation_number, passport_number)
);

CREATE TABLE has_ticket(
	reservation_number integer,
    passport_number integer,
    ticket_number integer,
    PRIMARY KEY(reservation_number, passport_number)
);

CREATE TABLE booking(
	reservation_number integer PRIMARY KEY,
    creditcard_number BIGINT,
	creditcard_name VARCHAR(30),
    paid_price DOUBLE
);

CREATE TABLE flight(
	flight_number integer PRIMARY KEY NOT NULL auto_increment,
    schedule_id integer,
	week integer
);

CREATE TABLE day(
	year_id integer,
	day_id VARCHAR(10),
    weekdayfactor double,
    PRIMARY KEY (day_id, year_id)
);

CREATE TABLE year(
	year_id integer PRIMARY KEY,
    profitfactor double
);

CREATE TABLE route(
	route_id integer PRIMARY KEY NOT NULL auto_increment,
    departure_code varchar(3),
    arrival_code varchar(3),
    year_id integer,
    route_price double
);

CREATE TABLE destination(
	airport_code VARCHAR(3) PRIMARY KEY,
    country VARCHAR(30),
    airport_name VARCHAR(30)
);

CREATE TABLE weekly_schedule(
	schedule_id integer PRIMARY KEY NOT NULL auto_increment,
    day_id varchar(10),
    route_id integer,
    year_id integer,
    departure_time TIME
);

ALTER TABLE reservation add constraint fk_reservation_flight_number
	FOREIGN KEY(flight_number) REFERENCES flight(flight_number);
    
ALTER TABLE in_a_reservation 
	add constraint fk_in_a_reservation_reservation 
		FOREIGN KEY(reservation_number) REFERENCES reservation(reservation_number),
	add constraint fk_in_a_reservation_passport 
		foreign key(passport_number) references passenger(passport_number);
ALTER TABLE has_ticket 
	add constraint fk_has_ticket_reservation
		foreign key(reservation_number) references reservation(reservation_number),
	add constraint fk_has_ticket_passport
		foreign key(passport_number) references passenger(passport_number);
ALTER TABLE booking 
	add constraint fk_booking_reservation
		foreign key(reservation_number) references reservation(reservation_number);
ALTER TABLE flight
	add constraint fk_flight_weekly_schedule
		foreign key(schedule_id) REFERENCES weekly_schedule(schedule_id);
ALTER TABLE weekly_schedule
	add constraint fk_weekly_schedule_day
		foreign key(day_id, year_id) references day(day_id, year_id),
	add constraint fk_weekly_schedule_route
		foreign key(route_id) references route(route_id);
ALTER TABLE day
	add constraint fk_day_year
    foreign key(year_id) references year(year_id);
ALTER TABLE route
	add constraint fk_route_arrival
		foreign key(arrival_code) references destination(airport_code),
	add constraint fk_route_departure
		foreign key(departure_code) references destination(airport_code),
	add constraint fk_route_year
		foreign key(year_id) references year(year_id);

DELIMITER //
CREATE PROCEDURE addYear (IN year_id integer, IN profitfactor double)
	BEGIN
		INSERT INTO year VALUES (year_id, profitfactor);
     END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE addDay (IN year_id integer, IN day_id VARCHAR(10), IN weekdayfactor double)
	BEGIN
		INSERT INTO day VALUES (year_id, day_id, weekdayfactor);
     END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE addDestination (IN airport_code VARCHAR(3), IN country VARCHAR(30), IN airport_name VARCHAR(30))
    BEGIN
        INSERT INTO destination VALUES (airport_code, country, airport_name);
     END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE addRoute (IN departure_code varchar(3), IN arrival_code varchar(3), IN year_id integer, IN route_price double)
    BEGIN
        INSERT INTO route(departure_code, arrival_code, year_id, route_price) VALUES (departure_code, arrival_code, year_id, route_price); #REMOVED ROUTE ID
     END//
DELIMITER ;

DELIMITER //
CREATE PROCEDURE addFlight (IN departure_code varchar(3), IN arrival_code varchar(3),IN year_id integer,IN day_id VARCHAR(10),IN departure_time TIME)
    BEGIN
		DECLARE c_schedule_id INT;
        DECLARE c_route_id INT;
        DECLARE max_weeks INT DEFAULT 52;
        DECLARE counter_weeks INT DEFAULT 1;
        
        SELECT route_id INTO c_route_id FROM route WHERE route.departure_code = departure_code AND route.arrival_code = arrival_code AND route.year_id = year_id;
        insert into weekly_schedule(route_id, day_id, year_id, departure_time) VALUES (c_route_id, day_id, year_id, departure_time);
        SELECT schedule_id INTO c_schedule_id FROM weekly_schedule WHERE departure_time = weekly_schedule.departure_time AND
        day_id = weekly_schedule.day_id AND year_id = weekly_schedule.year_id;
        while counter_weeks <= max_weeks DO
			insert into flight(schedule_id, week) values (c_schedule_id, counter_weeks);
            SET counter_weeks = counter_weeks + 1;
		END WHILE;
     END//
DELIMITER ;
/*TASK 4*/
DROP FUNCTION IF EXISTS calculateFreeSeats;
DELIMITER //

CREATE FUNCTION calculateFreeSeats(flight_number INT) RETURNS INT
BEGIN
    DECLARE paid_seats INT;
	DECLARE free_seats INT;
	DECLARE c_reservation_number INT;
    SELECT COUNT(ticket_number) into paid_seats FROM reservation JOIN has_ticket ON reservation.flight_number = flight_number 
		AND has_ticket.reservation_number = reservation.reservation_number;
    SET free_seats = 40 - paid_seats;
    RETURN free_seats;
END //

DELIMITER ;
drop table if exists debug;
CREATE TABLE debug(
	schedule_id INT PRIMARY KEY,
	route_price DOUBLE,
    weekday_factor DOUBLE,
    profit_factor DOUBLE,
    calculated_price DOUBLE
);
DROP FUNCTION IF EXISTS calculatePrice;
DELIMITER //
CREATE FUNCTION calculatePrice(c_flightnumber INT) RETURNS double
BEGIN
	DECLARE c_route_price DOUBLE;
    DECLARE c_weekday_factor DOUBLE;
    DECLARE c_profit_factor DOUBLE;
    DECLARE c_calculated_price double;
    DECLARE c_schedule_id integer;
    DECLARE booked_passengers INT;

    SELECT schedule_id INTO c_schedule_id FROM flight WHERE flight.flight_number = c_flightnumber;
    SELECT weekdayfactor INTO c_weekday_factor FROM weekly_schedule, day WHERE weekly_schedule.day_id = day.day_id 
		AND weekly_schedule.schedule_id = c_schedule_id AND weekly_schedule.year_id = day.year_id;
    SELECT route_price INTO c_route_price FROM weekly_schedule, route WHERE weekly_schedule.schedule_id = c_schedule_id 
		AND weekly_schedule.route_id = route.route_id AND weekly_schedule.year_id = route.year_id;
	SELECT profitfactor into c_profit_factor FROM weekly_schedule, day, year WHERE weekly_schedule.schedule_id = c_schedule_id
		AND weekly_schedule.day_id = day.day_id AND weekly_schedule.year_id = day.year_id AND year.year_id = day.year_id;
        
	SET booked_passengers = 40 - calculateFreeSeats(c_flightnumber);
    set c_calculated_price = (c_route_price * c_weekday_factor * ((booked_passengers+1)/40) * c_profit_factor);
    return ROUND(c_calculated_price,3);
END //
DELIMITER ;

/*TASK 5*/
DROP TRIGGER IF EXISTS generateTicket;
DELIMITER //
CREATE TRIGGER generateTicket
	AFTER INSERT ON booking
		FOR EACH ROW
		BEGIN
        DECLARE c_reservation_number INT;
        SET c_reservation_number = new.reservation_number;
        insert into has_ticket (SELECT c_reservation_number, passport_number, floor(rand()*1000000000) FROM in_a_reservation WHERE c_reservation_number = in_a_reservation.reservation_number);
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS addReservation;
/*TASK 6*/
DELIMITER //
CREATE PROCEDURE addReservation (IN departure_code varchar(3), IN arrival_code varchar(3),IN year_id integer, 
IN week integer, IN day_id VARCHAR(10), IN departure_time TIME, IN number_of_passengers integer, OUT output_reservation_number integer)
    BEGIN
		DECLARE free_seats INT;
        DECLARE c_route_id INT;
        DECLARE c_schedule_id INT;
        DECLARE c_flight_id INT;
        DECLARE c_year_id INT;
        
        SELECT route_id INTO c_route_id FROM route WHERE arrival_code = route.arrival_code AND departure_code = route.departure_code
			AND route.year_id = year_id;
        SELECT schedule_id INTO c_schedule_id FROM weekly_schedule WHERE c_route_id = weekly_schedule.route_id AND
			departure_time = weekly_schedule.departure_time AND day_id = weekly_schedule.day_id AND weekly_schedule.year_id = year_id;
		SELECT flight_number INTO c_flight_id FROM flight WHERE c_schedule_id = flight.schedule_id AND week = flight.week;
        SELECT calculateFreeSeats(c_flight_id) into free_seats;
		IF free_seats < number_of_passengers THEN
			SELECT "There are not enough seats available on the flight anymore, deleting reservation";
		ELSEIF c_route_id IS NULL OR c_schedule_id IS NULL or c_flight_id IS NULL THEN
			SELECT "There exist no flight for the given route, date and time.";
		ELSE
			insert INTO reservation(flight_number) values (c_flight_id);
			SELECT last_insert_id() into output_reservation_number;
		end if;
     END//
DELIMITER ;
DROP PROCEDURE IF EXISTS addPassenger;
DELIMITER //
CREATE PROCEDURE addPassenger (IN reservation_number INT, IN passport_number INT, IN name VARCHAR(30))
    BEGIN
		DECLARE flag int DEFAULT 1;
        DECLARE c_flight_number INT;
        DECLARE free_seats INT;
        DECLARE amount_in_reservation INT;
        SELECT COUNT(*) into amount_in_reservation FROM in_a_reservation WHERE reservation_number = in_a_reservation.reservation_number;
		SELECT flight_number into c_flight_number FROM reservation WHERE reservation.reservation_number = reservation_number;
		set free_seats = calculateFreeSeats(c_flight_number);
		IF EXISTS (SELECT reservation_number FROM in_a_reservation WHERE in_a_reservation.passport_number = passport_number
			AND in_a_reservation.reservation_number = reservation_number) THEN
			SET FLAG = 0;
			SELECT "Already added to a reservation.";
		ELSEIF NOT EXISTS (SELECT reservation_number FROM reservation WHERE reservation.reservation_number = reservation_number) THEN
			SET FLAG = 0;
			SELECT "The given reservation number does not exist";
		ELSEIF EXISTS (SELECT reservation_number FROM booking WHERE booking.reservation_number = reservation_number) THEN
			SET FLAG = 0;
			SELECT "The booking has already been payed and no futher passengers can be added. FOOL OF A TOOK";
		ELSEIF free_seats <= 0 OR amount_in_reservation > free_seats THEN
			SET FLAG = 0;
			SELECT "There are not enough seats available on the flight anymore.";
		END IF;
        IF flag = 1 THEN
			IF NOT EXISTS (SELECT passport_number FROM passenger WHERE passenger.passport_number = passport_number) THEN
				insert into passenger(name, passport_number) values(name, passport_number); #Add passenger if it doesnt exist.
			END IF;
			insert into in_a_reservation(reservation_number, passport_number) values(reservation_number, passport_number); #Then add passenger to reservation
        END IF;
     END//
DELIMITER ;
DROP PROCEDURE IF EXISTS addContact;
DELIMITER //
CREATE PROCEDURE addContact(IN reservation_number INT, IN passport_number INT, IN email VARCHAR(30), IN phone_number BIGINT)
    BEGIN
		IF NOT EXISTS (SELECT passport_number FROM in_a_reservation WHERE reservation_number = in_a_reservation.reservation_number) THEN
			SELECT "The given reservation number does not exist.";
		ELSEIF NOT EXISTS (SELECT reservation_number FROM in_a_reservation WHERE passport_number = in_a_reservation.passport_number) THEN
			SELECT "The person is not a passenger of the reservation.";
        ELSE
			UPDATE reservation SET reservation.email = email, reservation.phone_number = phone_number, reservation.contact_passport_number = passport_number
				WHERE reservation.reservation_number = reservation_number;
		END IF;
     END//
DELIMITER ;
DROP PROCEDURE IF EXISTS addPayment;
DELIMITER //
CREATE PROCEDURE addPayment(IN reservation_number INT, IN cardholder_name VARCHAR(30), IN credit_card_number BIGINT)
    BEGIN
		DECLARE c_flight_number INT;
        declare c_email VARCHAR(30);
        DECLARE free_seats INT;
        DECLARE number_of_passengers INT;
        DECLARE calculated_price DOUBLE;
        SELECT flight_number into c_flight_number FROM reservation WHERE reservation_number = reservation.reservation_number;
        SELECT email into c_email FROM reservation WHERE reservation.reservation_number = reservation_number;
        SELECT COUNT(*) into number_of_passengers FROM in_a_reservation WHERE reservation_number = in_a_reservation.reservation_number;
        SELECT calculateFreeSeats(c_flight_number) into free_seats;
        SELECT SLEEP(5);
		IF NOT EXISTS(SELECT reservation_number FROM reservation WHERE reservation.reservation_number = reservation_number) THEN
			SELECT "The given reservation number does not exist.";
        ELSEIF c_email is NULL then
			SELECT "The reservation has no contact yet.";
		ELSEIF free_seats < number_of_passengers then
			SELECT "There are not enough seats available on the flight anymore, deleting reservation";
            DELETE FROM has_ticket WHERE reservation_number = has_ticket.reservation_number;
			DELETE FROM in_a_reservation WHERE reservation_number = in_a_reservation.reservation_number;
			DELETE FROM reservation WHERE reservation_number = reservation.reservation_number;
            #However passengers still exist in the passenger table.
        ELSE
			SELECT flight_number INTO c_flight_number FROM reservation WHERE reservation.reservation_number = reservation_number;
            SET calculated_price = calculatePrice(c_flight_number);
            insert into booking(reservation_number, creditcard_number, creditcard_name, paid_price) 
            values(reservation_number, credit_card_number, cardholder_name, calculated_price);
        END IF;
     END//
DELIMITER ;

DROP VIEW IF EXISTS allFlights;
/* Question 7 */
CREATE VIEW allFlights AS
SELECT departure.country as departure_city_name, arrival.country as destination_city_name, weekly_schedule.departure_time as departure_time, 
weekly_schedule.day_id as departure_day, flight.week as departure_week, weekly_schedule.year_id as departure_year, calculateFreeSeats(flight.flight_number) 
as nr_of_free_seats, calculatePrice(flight.flight_number) as current_price_per_seat
	FROM flight, weekly_schedule, route, destination as departure, destination as arrival 
		WHERE route.route_id = weekly_schedule.route_id AND weekly_schedule.schedule_id = flight.schedule_id
		AND departure.airport_code = route.departure_code AND arrival.airport_code = route.arrival_code
GROUP BY departure_city_name, destination_city_name, departure_time, departure_day,departure_week, departure_year, nr_of_free_seats, current_price_per_seat;
