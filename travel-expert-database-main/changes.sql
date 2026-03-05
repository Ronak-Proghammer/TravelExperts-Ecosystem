-- Create Users table
CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO users (id, username, password_hash, role, agentid, created_at)
VALUES 
    (gen_random_uuid(), 'janet.delton@travelexperts.com', '$2a$10$r7E8xxycFgtujPZtk1f.SexlZxyfs56XV3rZbyda0rNvtwJYuVeTm', 'MANAGER', 1, NOW()),
    (gen_random_uuid(), 'judy.lisle@travelexperts.com', '$2a$10$Ko.kdYz4.5T3acLYScrJmejLqRnUTXr53oFdsgT8C1LPCb3QOn3N6', 'AGENT', 2, NOW()),
    (gen_random_uuid(), 'dennis.reynolds@travelexperts.com', '$2a$10$D9bGLFpZdGBMgVKroY4xqe7bQA1l.M14vlJ9m9h0Rz/KZJk9VRrga', 'AGENT', 3, NOW()),
    (gen_random_uuid(), 'john.coville@travelexperts.com', '$2a$10$eYQ5dzDcT1h9xrCXaeLB3e24E7BGctY.raTNEmdGDlWLVt3gkX4da', 'AGENT', 4, NOW()),
    (gen_random_uuid(), 'fred@travelexperts.com', '$2a$10$LcUenAk/DvCEnsVKc.tjceJRMPtVh8vXJYCW0ljVkojI2RIjXOWHC', 'AGENT', 5, NOW()),
    (gen_random_uuid(), 'bruce.dixon@travelexperts.com', '$2a$10$mbZVlw2X39NoAL0lNQ3ZDuoSNjHFFEloAsN9Ollqv2KFPlQLsJR.m', 'AGENT', 6, NOW()),
    (gen_random_uuid(), 'beverly.jones@travelexperts.com', '$2a$10$mL7cIy/zjYqlrIxfgaCHaeMNyXeWALtoLmOeU/.SyZBy9/y9tH3OS', 'AGENT', 7, NOW()),
    (gen_random_uuid(), 'jane.merrill@travelexperts.com', '$2a$10$odcvVDOl8gFezAlAyHVbX.7PKDjNEM45MUu.AoClcQm/eyYtsMNQm', 'AGENT', 8, NOW()),
    (gen_random_uuid(), 'brian.peterson@travelexperts.com', '$2a$10$.iER2LCLFnTMTFTvrFtaR.dWeP1vjF8XaAjxHU/zsYtk72Qt7A2C2', 'AGENT', 9, NOW());

CREATE SEQUENCE suppliersid_seq START 1;

ALTER TABLE suppliers  
    ALTER COLUMN supplierid SET DEFAULT nextval('suppliersid_seq');

CREATE SEQUENCE supplierscontactid_seq START 1160;

ALTER TABLE suppliercontacts  
    ALTER COLUMN suppliercontactid SET DEFAULT nextval('supplierscontactid_seq');

CREATE OR REPLACE VIEW bookingdetailsview AS
SELECT 
    bd.bookingdetailid,
    bd.itineraryno,
    bd.tripstart,
    bd.tripend,
    bd.description,
    bd.destination,
    bd.baseprice,
    bd.agencycommission,
    bk.bookingid,
    bk.bookingno,
    bk.booking_status,
    bk.packageid,
    bk.travelercount,
    bk.triptypeid,
    cu.agentid AS agentid,
    bk.customerid AS customerid,
    cu.custfirstname AS firstname,
    cu.custlastname AS lastname,
    r.regionname AS region,
    c.classname AS class,
    f.feename AS fee,
    p.prodname AS product,
    s.supname AS supplier
FROM bookingdetails bd
JOIN bookings bk ON bd.bookingid = bk.bookingid
JOIN customers cu ON bk.customerid = cu.customerid 
JOIN regions r ON bd.regionid = r.regionid
JOIN classes c ON bd.classid = c.classid
JOIN fees f ON bd.feeid = f.feeid
JOIN products_suppliers ps ON bd.productsupplierid = ps.productsupplierid
JOIN products p ON ps.productid = p.productid
JOIN suppliers s ON ps.supplierid = s.supplierid;

-- Added ON DELETE SET NULL for Agents
ALTER TABLE customers 
    DROP CONSTRAINT customers_ibfk_1;

ALTER TABLE customers 
    ADD CONSTRAINT customers_ibfk_1 
    FOREIGN KEY (agentid) REFERENCES agents (agentid) 
    ON DELETE SET NULL;

-- Added ON DELETE SET NULL for Agencies
ALTER TABLE agents 
    DROP CONSTRAINT agents_ibfk_1;

ALTER TABLE agents 
    ADD CONSTRAINT agents_ibfk_1 
    FOREIGN KEY (agencyid) REFERENCES agencies (agencyid) 
    ON DELETE SET NULL;

-- Add photo_path to Agents
ALTER TABLE agents 
    ADD COLUMN photo_path VARCHAR(255);

-- Add photo_path to Customers
ALTER TABLE customers 
    ADD COLUMN photo_path VARCHAR(255);

-- Ratings Table
CREATE TABLE ratings (
    id SERIAL PRIMARY KEY,
    packageid INT NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    CONSTRAINT fk_package FOREIGN KEY (packageid) 
        REFERENCES packages(packageid) ON DELETE CASCADE
);

INSERT INTO ratings (packageid, rating, comments) VALUES
    (1, 5, 'Excellent package! Totally worth it.'),
    (1, 4, 'Great experience, but could be better.'),
    (2, 3, 'Average package, nothing special.'),
    (2, 5, 'Loved it! Highly recommend.'),
    (3, 2, 'Not satisfied, expected better service.'),
    (3, 4, 'Pretty good, but room for improvement.'),
    (4, 5, 'Amazing package, had a fantastic time!'),
    (4, 3, 'Decent package, but overpriced.'),
    (7, 1, 'Terrible experience, never booking again.'),
    (7, 2, 'Below average, expected more.'),
    (6, 5, 'Absolutely perfect, best package ever!'),
    (6, 4, 'Very good service and well-organized.');

ALTER TABLE packages 
    ADD COLUMN destination VARCHAR(100) DEFAULT 'Unknown';

UPDATE packages 
    SET destination = 'Paris, France' WHERE packageid = 1;

UPDATE packages 
    SET destination = 'Tokyo, Japan' WHERE packageid = 2;

UPDATE packages 
    SET destination = 'New York, USA' WHERE packageid = 3;

UPDATE packages 
    SET destination = 'Sydney, Australia' WHERE packageid = 4;

UPDATE packages 
    SET destination = 'Rome, Italy' WHERE packageid = 6;

UPDATE packages 
    SET destination = 'Cape Town, South Africa' WHERE packageid = 7;

ALTER TABLE packages 
    ALTER COLUMN destination SET NOT NULL;

ALTER TABLE public.packages 
    ALTER COLUMN pkgdesc TYPE VARCHAR(100) USING pkgdesc::VARCHAR(100);

-- Update Agents profile pictures
UPDATE agents 
    SET photo_path = 'agent_janet_delton_1_20250403_230000.jpg' WHERE agent_id = 1;

UPDATE agents 
    SET photo_path = 'agent_judy_lisle_2_20250403_230000.jpg' WHERE agent_id = 2;

UPDATE agents 
    SET photo_path = 'agent_dennis_reynolds_3_20250403_230000.jpg' WHERE agent_id = 3;

UPDATE agents 
    SET photo_path = 'agent_john_coville_4_20250403_230000.jpg' WHERE agent_id = 4;

UPDATE agents 
    SET photo_path = 'agent_fred_smith_5_20250403_230000.jpg' WHERE agent_id = 5;

UPDATE agents 
    SET photo_path = 'agent_bruce_dixon_6_20250403_230000.jpg' WHERE agent_id = 6;

UPDATE agents 
    SET photo_path = 'agent_beverly_jones_7_20250403_230000.jpg' WHERE agent_id = 7;

UPDATE agents 
    SET photo_path = 'agent_jane_merrill_8_20250403_230000.jpg' WHERE agent_id = 8;

UPDATE agents 
    SET photo_path = 'agent_brian_peterson_9_20250403_230000.jpg' WHERE agent_id = 9;

-- Add Wallets and Transactions tables
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id INT NOT NULL,
    balance DECIMAL(18, 2) NOT NULL DEFAULT 0.00,
    last_updated TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customerid)
);

CREATE TABLE transactions (
    transaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id UUID NOT NULL,
    transaction_type VARCHAR(255) NOT NULL,
    amount NUMERIC(18, 2) NOT NULL,
    description TEXT,
    transaction_date TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_wallet FOREIGN KEY (wallet_id) REFERENCES wallets(id)
);

-- Add customer_tiers table
CREATE TABLE customer_tiers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, 
    required_points INT DEFAULT 0,     
    discount_percentage DECIMAL(5,2) DEFAULT 0.0, 
    discount_limit DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO customer_tiers (name, required_points, discount_percentage, discount_limit) VALUES
    ('Starter', 0, 0.00, NULL),
    ('Bronze', 5000, 15.00, 10000.00),
    ('Platinum', 20000, 10.00, NULL);

ALTER TABLE customers 
    ADD COLUMN points INT DEFAULT 0;

ALTER TABLE customers 
    ADD COLUMN customer_tier_id INT REFERENCES customer_tiers(id);

ALTER TABLE bookings
    ADD COLUMN total_discount DECIMAL(10, 2) DEFAULT 0.00,
    ADD COLUMN points_earned INT DEFAULT 0,
    ADD COLUMN final_price DECIMAL(10, 2) DEFAULT 0.00;

-- Ratings View
CREATE VIEW ratingsview AS
SELECT 
    r.id,
    r.packageid,
    r.rating,
    r.comments,
    r.customerid,
    c.custfirstname,
    c.custlastname
FROM ratings r
JOIN customers c ON r.customerid = c.customerid;

ALTER TABLE ratings
    ADD COLUMN customerid INT;

ALTER TABLE ratings
    ADD CONSTRAINT fk_customer
    FOREIGN KEY (customerid) REFERENCES customers(customerid)
    ON DELETE CASCADE;

ALTER TABLE customers 
    ADD COLUMN is_agent BOOLEAN DEFAULT FALSE;

-- 2025-04-10 Adding reserved_datetime, booking_status and stripe reference
ALTER TABLE public.bookings
    ADD COLUMN reserved_datetime TIMESTAMP NULL,
    ADD COLUMN booking_status VARCHAR(20) DEFAULT 'PENDING'; 

ALTER TABLE public.transactions
    ADD COLUMN stripe_reference VARCHAR(255);

-- 2025-04-11 Drop not null constraint on transaction.wallet_id
ALTER TABLE public.transactions
    ALTER COLUMN wallet_id DROP NOT NULL;

-- 2025-04-11 Add photo_url and tag in packages
alter table public.packages 
	add column photo_url VARCHAR(255) default null,
	add column tags TEXT default null;

-- Auto-generated SQL script #202504112323
UPDATE public.packages
	SET tags='Adventure,Relaxation'
	WHERE packageid=1;
UPDATE public.packages
	SET tags='Cultural,Nature'
	WHERE packageid=2;
UPDATE public.packages
	SET tags='Cultural,Family,Relaxation'
	WHERE packageid=3;
UPDATE public.packages
	SET tags='Family,Relaxation'
	WHERE packageid=4;

-- 2025-04-13 Add package photo_url
-- Auto-generated SQL script #202504132058
UPDATE public.packages
	SET photo_url='https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/caribbean-package.jpg'
	WHERE packageid=1;
UPDATE public.packages
	SET photo_url='https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/polynesian-package.jpg'
	WHERE packageid=2;
UPDATE public.packages
	SET photo_url='https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/asian-package.jpg'
	WHERE packageid=3;
UPDATE public.packages
	SET photo_url='https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/europe-package.jpg'
	WHERE packageid=4;


-- 2025-04-15 Add 4 more packages
INSERT INTO packages (pkgname, pkgstartdate, pkgenddate, pkgdesc, pkgbaseprice, pkgagencycommission, destination, photo_url, tags)
VALUES
-- Package 5
('Safari Adventure', '2025-06-01', '2025-06-10', 'Explore the wild savannah and see the Big Five.', 3500.00, 300.00, 'Kenya, Africa',
'https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/safari-adventure.jpg', 'Adventure,Nature'),
 
-- Package 6
('Northern Lights Escape', '2025-12-05', '2025-12-12', 'Witness the Aurora Borealis in all its glory.', 4000.00, 350.00, 'Reykjavik, Iceland',
'https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/northern-lights-escape.jpg', 'Nature,Relaxation'),
 
-- Package 7
('Bali Beach Paradise', '2025-07-01', '2025-07-10', 'Relax on the stunning beaches of Bali.', 3200.00, 300.00, 'Bali, Indonesia',
'https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/bali-beach-paradise.jpg', 'Relaxation,Cultural'),
 
-- Package 8
('Canadian Rockies Tour', '2025-09-01', '2025-09-10', 'A scenic train ride through the Rocky Mountains.', 4500.00, 400.00, 'Banff, Canada',
'https://travelexpertswintergrp1.blob.core.windows.net/package-pictures/canadian-rockies-tour.jpg', 'Adventure,Nature');

-- 2025-04-15 Add travellername in booking
ALTER TABLE bookings
ADD COLUMN travellername TEXT;


-- 2025-04-15 change start and end date for packages

-- Caribbean New Year
UPDATE packages SET pkgstartdate = '2025-04-17', pkgenddate = '2025-04-24'
WHERE pkgname = 'Caribbean New Year';

-- Polynesian Paradise
UPDATE packages SET pkgstartdate = '2025-04-18', pkgenddate = '2025-04-25'
WHERE pkgname = 'Polynesian Paradise';

-- Asian Expedition
UPDATE packages SET pkgstartdate = '2025-04-19', pkgenddate = '2025-04-26'
WHERE pkgname = 'Asian Expedition';

-- European Vacation
UPDATE packages SET pkgstartdate = '2025-04-20', pkgenddate = '2025-04-27'
WHERE pkgname = 'European Vacation';

-- Safari Adventure
UPDATE packages SET pkgstartdate = '2025-04-17', pkgenddate = '2025-04-24'
WHERE pkgname = 'Safari Adventure';

-- Northern Lights Escape
UPDATE packages SET pkgstartdate = '2025-04-18', pkgenddate = '2025-04-25'
WHERE pkgname = 'Northern Lights Escape';

-- Bali Beach Paradise
UPDATE packages SET pkgstartdate = '2025-04-19', pkgenddate = '2025-04-26'
WHERE pkgname = 'Bali Beach Paradise';

-- Canadian Rockies Tour
UPDATE packages SET pkgstartdate = '2025-04-20', pkgenddate = '2025-04-27'
WHERE pkgname = 'Canadian Rockies Tour';


=====================================================Updated View==========
CREATE OR REPLACE VIEW bookingdetailsview AS
SELECT 
    bd.bookingdetailid,
    bd.itineraryno,
    bd.tripstart,
    bd.tripend,
    bd.description,
    bd.destination,
    bd.baseprice,
    bd.agencycommission,
    bk.bookingid,
    bk.bookingno,
    bk.booking_status,
    bk.packageid,
    bk.travelercount,
    bk.triptypeid,
    cu.agentid AS agentid,
    bk.customerid AS customerid,
    cu.custfirstname AS firstname,
    cu.custlastname AS lastname,
    r.regionname AS region,
    c.classname AS class,
    f.feename AS fee,
    p.prodname AS product,
    s.supname AS supplier,
    bk.travellername as travellername
FROM bookingdetails bd
JOIN bookings bk ON bd.bookingid = bk.bookingid
JOIN customers cu ON bk.customerid = cu.customerid 
JOIN regions r ON bd.regionid = r.regionid
JOIN classes c ON bd.classid = c.classid
JOIN fees f ON bd.feeid = f.feeid
JOIN products_suppliers ps ON bd.productsupplierid = ps.productsupplierid
JOIN products p ON ps.productid = p.productid
JOIN suppliers s ON ps.supplierid = s.supplierid;

-- 2025-04-15 Drop key constraint in user for role
ALTER TABLE users DROP CONSTRAINT users_role_check;
