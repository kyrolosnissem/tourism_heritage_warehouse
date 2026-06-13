-- Heritage source database seed data
-- Egyptian tourism OLTP tables for Debezium CDC

CREATE TABLE bookings (
  booking_id SERIAL PRIMARY KEY,
  site_id VARCHAR,
  visitor_name VARCHAR,
  booking_date TIMESTAMP,
  num_visitors INT,
  total_amount_egp FLOAT8,
  status VARCHAR CHECK (status IN ('CONFIRMED','CANCELLED','PENDING'))
);

INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_001', 'Nour Hassan', '2025-06-22 18:47:00', 6, 4777.91, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_002', 'Omar Mansour', '2025-08-28 16:38:00', 4, 898.76, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_003', 'Ahmed Rashad', '2025-12-01 11:28:00', 2, 3665.29, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_004', 'Karim Hassan', '2025-07-19 11:48:00', 2, 3581.26, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_005', 'Samir Ali', '2025-10-24 17:16:00', 1, 1042.83, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_006', 'Fatma Fathy', '2025-11-10 09:35:00', 4, 5640.54, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_007', 'Dina Zaki', '2025-08-07 19:04:00', 5, 11154.06, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_008', 'Fatma Zaki', '2025-08-28 09:24:00', 2, 3933.42, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_009', 'Karim Khalil', '2025-10-29 11:42:00', 6, 12660.96, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_010', 'Karim Fathy', '2025-07-27 16:46:00', 6, 10037.3, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_011', 'Mariam Ibrahim', '2026-03-24 19:35:00', 4, 4166.88, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_012', 'Mariam Zaki', '2025-08-26 08:51:00', 3, 6392.11, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_013', 'Samir Mahmoud', '2026-02-15 19:20:00', 3, 916.63, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_014', 'Hassan Zaki', '2025-12-21 10:16:00', 4, 4318.94, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_015', 'Youssef Farouk', '2026-02-24 14:57:00', 6, 8815.29, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_016', 'Tarek Saad', '2026-01-08 09:48:00', 2, 4987.43, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_017', 'Fatma Ali', '2025-12-03 17:04:00', 2, 3249.0, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_018', 'Tarek Mahmoud', '2026-02-08 08:43:00', 5, 12454.43, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_019', 'Nour Zaki', '2025-10-22 09:18:00', 5, 9572.81, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_020', 'Salma Ibrahim', '2025-09-12 16:48:00', 4, 630.51, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_021', 'Layla Rashad', '2026-03-24 16:38:00', 1, 2195.72, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_022', 'Hassan Ibrahim', '2026-01-27 08:38:00', 3, 5825.7, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_023', 'Samir Khalil', '2025-10-05 11:03:00', 1, 412.89, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_024', 'Mariam Mansour', '2025-06-05 20:34:00', 1, 351.29, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_025', 'Youssef Ibrahim', '2025-09-13 16:55:00', 6, 7601.48, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_026', 'Salma Farouk', '2026-05-01 12:25:00', 5, 9624.37, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_027', 'Heba Khalil', '2025-06-02 13:01:00', 5, 6054.96, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_028', 'Mariam Mansour', '2025-05-31 11:04:00', 2, 333.8, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_029', 'Fatma Saad', '2026-01-04 11:34:00', 1, 1358.27, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_030', 'Youssef Fathy', '2025-12-29 20:26:00', 5, 7520.49, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_031', 'Hassan Ali', '2025-11-27 15:55:00', 1, 1698.61, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_032', 'Fatma Zaki', '2025-11-23 19:21:00', 6, 14776.73, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_033', 'Nour Farouk', '2025-12-03 10:17:00', 2, 1193.98, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_034', 'Amr Farouk', '2026-02-06 09:03:00', 1, 1191.36, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_035', 'Ahmed Ali', '2025-08-18 14:57:00', 2, 1081.66, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_036', 'Fatma Ibrahim', '2025-12-19 12:27:00', 4, 620.26, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_037', 'Nadia Ibrahim', '2026-02-21 19:34:00', 2, 1694.53, 'PENDING');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_038', 'Fatma Fathy', '2026-01-13 16:10:00', 3, 853.02, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_039', 'Fatma Rashad', '2025-06-04 18:55:00', 1, 2150.65, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_040', 'Mariam Mahmoud', '2026-02-21 17:02:00', 1, 2362.75, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_041', 'Omar Mahmoud', '2025-09-11 11:42:00', 6, 9129.78, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_042', 'Samir Farouk', '2025-10-01 15:20:00', 3, 3240.29, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_043', 'Omar Hassan', '2025-06-21 09:34:00', 4, 6438.9, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_044', 'Hassan Rashad', '2025-06-05 11:23:00', 3, 1383.82, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_045', 'Dina Ibrahim', '2026-03-10 20:41:00', 4, 8437.2, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_046', 'Ahmed Zaki', '2025-07-08 12:07:00', 5, 4267.7, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_047', 'Nour Fathy', '2025-08-16 19:21:00', 5, 2576.51, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_048', 'Hassan Zaki', '2025-09-06 08:05:00', 6, 12926.07, 'CONFIRMED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_049', 'Salma Nasser', '2026-03-23 12:10:00', 1, 158.33, 'CANCELLED');
INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES ('SITE_050', 'Amr Rashad', '2025-06-08 19:57:00', 6, 6930.39, 'CONFIRMED');

CREATE TABLE events (
  event_id SERIAL PRIMARY KEY,
  site_id VARCHAR,
  event_name VARCHAR,
  event_date TIMESTAMP,
  capacity INT,
  ticket_price_egp NUMERIC,
  event_type VARCHAR
);

INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_001', 'Pharaoh Night Experience at Pyramids of Giza', '2025-09-28 18:00:00', 500, 318.89, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_004', 'Pharaoh Night Experience at Islamic Cairo', '2025-08-03 10:00:00', 350, 620.57, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_007', 'Nile Sunset Gala at Dahshur Pyramids', '2025-05-28 15:00:00', 120, 2450.82, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_010', 'Ancient Egypt Workshop at Karnak Temple Complex', '2025-06-10 13:00:00', 350, 3413.66, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_013', 'Pharaoh Night Experience at Temple of Hatshepsut', '2025-06-16 21:00:00', 120, 3108.67, 'Cultural Festival');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_016', 'Nile Sunset Gala at Medinet Habu', '2025-11-25 13:00:00', 350, 2847.38, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_019', 'Nile Sunset Gala at Philae Temple', '2025-08-07 10:00:00', 120, 2798.34, 'Cultural Festival');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_022', 'Temple Lights Festival at Unfinished Obelisk', '2025-07-30 14:00:00', 120, 858.59, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_025', 'Pharaoh Night Experience at Kom Ombo Temple', '2025-08-12 15:00:00', 120, 278.09, 'Night Tour');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_028', 'Nile Sunset Gala at Abydos', '2025-07-30 20:00:00', 80, 3390.73, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_031', 'Ancient Egypt Workshop at Wadi Natrun Monasteries', '2025-07-25 10:00:00', 350, 2442.41, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_034', 'Sunrise Heritage Tour at Catacombs of Kom el-Shoqafa', '2025-05-11 11:00:00', 200, 789.27, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_037', 'Ancient Egypt Workshop at Montazah Palace & Gardens', '2025-08-21 19:00:00', 350, 1340.77, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_040', 'Ancient Egypt Workshop at Hurghada', '2025-06-19 14:00:00', 80, 1471.14, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_043', 'Sunrise Heritage Tour at Marsa Alam', '2025-11-24 18:00:00', 800, 1638.99, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_046', 'UNESCO Heritage Day at Shalateen', '2025-10-20 13:00:00', 800, 3302.87, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_049', 'Nile Sunset Gala at Tiran Island', '2025-07-25 19:00:00', 350, 430.91, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_052', 'Nile Sunset Gala at Blue Hole', '2025-07-17 18:00:00', 800, 2998.45, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_055', 'Nile Sunset Gala at Mount Sinai', '2025-10-27 14:00:00', 800, 1547.7, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_058', 'Ancient Egypt Workshop at White Desert National Park', '2025-08-07 20:00:00', 120, 833.07, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_061', 'UNESCO Heritage Day at Dakhla Oasis', '2025-08-13 18:00:00', 120, 2231.2, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_064', 'Sunrise Heritage Tour at Rosetta', '2025-11-19 19:00:00', 200, 1146.82, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_067', 'Ancient Egypt Workshop at Fayoum Oasis', '2025-08-23 20:00:00', 800, 1263.42, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_002', 'Pharaoh Night Experience at Grand Egyptian Museum', '2025-06-14 20:00:00', 500, 1761.51, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_005', 'Sunrise Heritage Tour at Khan el Khalili Bazaar', '2025-10-07 15:00:00', 200, 1900.99, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_008', 'Sunrise Heritage Tour at Coptic Cairo', '2025-11-24 13:00:00', 120, 2420.23, 'Night Tour');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_011', 'Pharaoh Night Experience at Luxor Temple', '2025-10-05 11:00:00', 80, 352.51, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_014', 'Temple Lights Festival at Valley of the Queens', '2025-06-20 21:00:00', 350, 3124.25, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_017', 'UNESCO Heritage Day at Luxor Museum', '2025-06-08 20:00:00', 350, 1831.44, 'Night Tour');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_020', 'UNESCO Heritage Day at Abu Simbel Temples', '2025-11-17 16:00:00', 80, 3145.78, 'Cultural Festival');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_023', 'Pharaoh Night Experience at Nubian Museum', '2025-09-11 17:00:00', 120, 2853.56, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_026', 'Sunrise Heritage Tour at Temple of Edfu', '2025-08-26 12:00:00', 500, 1022.35, 'Cultural Festival');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_029', 'Temple Lights Festival at Tell el-Amarna', '2025-10-01 15:00:00', 800, 1952.74, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_032', 'Temple Lights Festival at Bibliotheca Alexandrina', '2025-08-19 18:00:00', 500, 2889.52, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_035', 'Temple Lights Festival at Pompey''s Pillar', '2025-08-25 14:00:00', 120, 2654.06, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_038', 'Pharaoh Night Experience at Roman Amphitheater', '2025-09-03 20:00:00', 800, 1115.13, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_041', 'Pharaoh Night Experience at El Gouna', '2025-07-14 13:00:00', 200, 1651.58, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_044', 'Nile Sunset Gala at Safaga', '2025-05-22 12:00:00', 200, 1255.04, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_047', 'Pharaoh Night Experience at Sharm El Sheikh', '2025-10-29 13:00:00', 120, 1464.02, 'Night Tour');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_050', 'Sunrise Heritage Tour at Naama Bay', '2025-08-29 16:00:00', 350, 1545.08, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_053', 'Sunrise Heritage Tour at Nuweiba', '2025-11-15 19:00:00', 120, 2948.54, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_056', 'UNESCO Heritage Day at St. Catherine''s Monastery', '2025-08-07 17:00:00', 80, 3027.22, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_059', 'Sunrise Heritage Tour at Bahariya Oasis', '2025-08-17 18:00:00', 200, 1185.42, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_062', 'UNESCO Heritage Day at El Alamein', '2025-06-27 17:00:00', 800, 2002.24, 'Heritage Walk');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_065', 'Pharaoh Night Experience at Port Said', '2025-08-09 15:00:00', 200, 1638.26, 'Cultural Festival');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_068', 'UNESCO Heritage Day at Wadi el-Hitan', '2025-06-13 17:00:00', 800, 2833.87, 'Exhibition Opening');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_003', 'Pharaoh Night Experience at Egyptian Museum Cairo', '2025-09-30 19:00:00', 500, 1962.61, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_006', 'UNESCO Heritage Day at Saqqara Necropolis', '2025-06-05 17:00:00', 80, 477.03, 'Sound & Light Show');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_009', 'Pharaoh Night Experience at Cairo Tower', '2025-06-25 17:00:00', 80, 1058.52, 'Archaeology Lecture');
INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES ('SITE_012', 'Nile Sunset Gala at Valley of the Kings', '2025-07-12 16:00:00', 200, 2712.06, 'Sound & Light Show');

CREATE TABLE reviews (
  review_id SERIAL PRIMARY KEY,
  site_id VARCHAR,
  rating INT CHECK (rating BETWEEN 1 AND 5),
  review_text VARCHAR,
  review_date TIMESTAMP,
  platform VARCHAR CHECK (platform IN ('Google','TripAdvisor','Booking.com'))
);

INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_001', 4, 'Crowded during peak hours but worth the early morning visit.', '2025-05-10 19:34:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_006', 2, 'One of the best cultural visits in Egypt highly recommended.', '2026-03-29 09:49:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_011', 5, 'Absolutely breathtaking heritage site with excellent guides.', '2025-09-04 11:53:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_016', 1, 'Well organized ticketing and informative displays throughout.', '2025-07-04 15:42:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_021', 3, 'Stunning architecture and rich history at every corner.', '2026-04-24 12:49:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_026', 4, 'Outstanding preservation efforts visible across the complex.', '2025-06-28 20:52:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_031', 3, 'Facilities could be improved but the experience was memorable.', '2026-02-21 08:59:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_036', 4, 'Guide was knowledgeable and passionate about local history.', '2025-08-10 09:37:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_041', 5, 'Stunning architecture and rich history at every corner.', '2026-04-22 20:19:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_046', 5, 'Outstanding preservation efforts visible across the complex.', '2026-02-14 20:02:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_051', 4, 'Guide was knowledgeable and passionate about local history.', '2025-11-06 09:32:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_056', 5, 'Absolutely breathtaking heritage site with excellent guides.', '2026-01-06 09:27:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_061', 5, 'Hot weather in summer plan your visit at sunrise.', '2025-07-18 14:11:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_066', 5, 'Facilities could be improved but the experience was memorable.', '2026-01-31 20:30:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_003', 4, 'Outstanding preservation efforts visible across the complex.', '2025-10-13 11:53:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_008', 5, 'Facilities could be improved but the experience was memorable.', '2025-09-02 20:29:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_013', 4, 'Guide was knowledgeable and passionate about local history.', '2025-05-15 15:54:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_018', 4, 'Hot weather in summer plan your visit at sunrise.', '2025-10-29 20:16:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_023', 4, 'Outstanding preservation efforts visible across the complex.', '2025-09-19 16:00:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_028', 4, 'Stunning architecture and rich history at every corner.', '2025-09-01 19:26:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_033', 4, 'Stunning architecture and rich history at every corner.', '2025-12-30 18:45:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_038', 4, 'Absolutely breathtaking heritage site with excellent guides.', '2025-09-28 11:25:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_043', 5, 'Facilities could be improved but the experience was memorable.', '2026-02-22 13:30:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_048', 4, 'One of the best cultural visits in Egypt highly recommended.', '2026-02-06 13:22:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_053', 5, 'Facilities could be improved but the experience was memorable.', '2025-09-06 11:07:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_058', 5, 'One of the best cultural visits in Egypt highly recommended.', '2026-01-30 20:44:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_063', 3, 'Stunning architecture and rich history at every corner.', '2026-01-03 12:46:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_068', 4, 'Perfect for families with engaging exhibits for children.', '2025-09-22 09:53:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_005', 3, 'Stunning architecture and rich history at every corner.', '2025-07-31 12:00:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_010', 5, 'Well organized ticketing and informative displays throughout.', '2025-05-24 08:35:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_015', 4, 'Well organized ticketing and informative displays throughout.', '2026-01-07 09:55:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_020', 1, 'Facilities could be improved but the experience was memorable.', '2026-01-01 15:21:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_025', 3, 'Absolutely breathtaking heritage site with excellent guides.', '2025-12-31 09:52:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_030', 2, 'Hot weather in summer plan your visit at sunrise.', '2026-02-20 18:43:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_035', 2, 'Well organized ticketing and informative displays throughout.', '2025-10-03 09:15:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_040', 3, 'Guide was knowledgeable and passionate about local history.', '2026-03-02 20:39:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_045', 3, 'Perfect for families with engaging exhibits for children.', '2025-12-17 15:19:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_050', 5, 'Guide was knowledgeable and passionate about local history.', '2026-02-16 17:03:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_055', 5, 'Crowded during peak hours but worth the early morning visit.', '2026-03-17 11:16:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_060', 5, 'Well organized ticketing and informative displays throughout.', '2025-07-28 16:04:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_065', 3, 'Guide was knowledgeable and passionate about local history.', '2026-04-18 17:30:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_002', 4, 'Stunning architecture and rich history at every corner.', '2026-04-27 12:44:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_007', 5, 'Crowded during peak hours but worth the early morning visit.', '2025-08-28 12:50:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_012', 5, 'Outstanding preservation efforts visible across the complex.', '2025-08-10 14:07:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_017', 4, 'Well organized ticketing and informative displays throughout.', '2025-07-12 09:03:00', 'TripAdvisor');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_022', 3, 'Facilities could be improved but the experience was memorable.', '2026-02-16 12:28:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_027', 3, 'Facilities could be improved but the experience was memorable.', '2025-11-23 12:32:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_032', 4, 'Hot weather in summer plan your visit at sunrise.', '2026-03-03 08:56:00', 'Google');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_037', 4, 'One of the best cultural visits in Egypt highly recommended.', '2025-09-06 08:05:00', 'Booking.com');
INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES ('SITE_042', 3, 'Outstanding preservation efforts visible across the complex.', '2025-05-11 20:43:00', 'Booking.com');

CREATE TABLE visitor_logs (
  log_id SERIAL PRIMARY KEY,
  site_id VARCHAR,
  visitor_id VARCHAR,
  visit_date TIMESTAMP,
  nationality VARCHAR,
  group_size INT
);

INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_001', 'VIS-46173157', '2025-07-29 15:33:00', 'Russian', 1);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_008', 'VIS-97444123', '2025-08-01 17:27:00', 'Italian', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_015', 'VIS-95199362', '2025-12-27 13:26:00', 'Italian', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_022', 'VIS-54735895', '2025-07-22 13:26:00', 'Chinese', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_029', 'VIS-76500726', '2026-02-06 08:29:00', 'American', 7);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_036', 'VIS-21819185', '2025-10-13 09:49:00', 'Chinese', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_043', 'VIS-64247457', '2026-04-02 16:29:00', 'Spanish', 1);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_050', 'VIS-65465150', '2026-01-21 13:39:00', 'Egyptian', 4);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_057', 'VIS-76906611', '2025-05-27 11:17:00', 'Saudi', 8);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_064', 'VIS-83715012', '2025-12-11 19:31:00', 'German', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_003', 'VIS-26297533', '2026-04-29 10:19:00', 'Egyptian', 4);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_010', 'VIS-83932360', '2025-06-17 11:53:00', 'Egyptian', 7);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_017', 'VIS-25228493', '2026-03-28 10:31:00', 'Italian', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_024', 'VIS-49172995', '2025-11-29 15:30:00', 'Spanish', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_031', 'VIS-42713008', '2025-11-13 11:58:00', 'Italian', 3);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_038', 'VIS-90447099', '2025-06-05 12:49:00', 'Spanish', 3);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_045', 'VIS-65692629', '2025-05-02 12:46:00', 'Chinese', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_052', 'VIS-50071487', '2025-07-16 15:34:00', 'Russian', 8);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_059', 'VIS-75007200', '2026-02-07 20:34:00', 'Chinese', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_066', 'VIS-60628276', '2025-08-05 19:15:00', 'Italian', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_005', 'VIS-86745380', '2025-11-27 08:20:00', 'Japanese', 4);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_012', 'VIS-73481797', '2025-11-14 18:50:00', 'Emirati', 7);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_019', 'VIS-97512508', '2025-05-19 10:32:00', 'German', 8);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_026', 'VIS-89212676', '2025-12-12 09:33:00', 'Chinese', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_033', 'VIS-71327848', '2025-11-26 18:09:00', 'Egyptian', 3);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_040', 'VIS-20043277', '2025-10-21 17:44:00', 'Italian', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_047', 'VIS-63349308', '2025-10-16 18:54:00', 'Saudi', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_054', 'VIS-81621574', '2026-03-17 19:56:00', 'Japanese', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_061', 'VIS-75491202', '2026-03-13 09:15:00', 'Spanish', 1);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_068', 'VIS-94712997', '2025-08-25 19:05:00', 'Saudi', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_007', 'VIS-68246664', '2025-12-14 10:44:00', 'British', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_014', 'VIS-50193656', '2025-10-14 20:03:00', 'Egyptian', 1);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_021', 'VIS-49375156', '2025-12-07 10:15:00', 'Chinese', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_028', 'VIS-81291936', '2025-07-27 10:05:00', 'Japanese', 3);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_035', 'VIS-91804602', '2026-01-10 17:09:00', 'Japanese', 4);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_042', 'VIS-41163805', '2025-12-22 12:42:00', 'Italian', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_049', 'VIS-11261301', '2026-04-12 16:10:00', 'Italian', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_056', 'VIS-19913576', '2026-02-25 12:40:00', 'Italian', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_063', 'VIS-66949781', '2025-12-20 12:12:00', 'Emirati', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_002', 'VIS-61632653', '2025-08-30 14:36:00', 'Italian', 2);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_009', 'VIS-58178682', '2026-04-24 12:01:00', 'Russian', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_016', 'VIS-98346110', '2025-05-05 17:55:00', 'Japanese', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_023', 'VIS-16582607', '2025-09-24 20:51:00', 'Russian', 8);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_030', 'VIS-40885967', '2025-08-21 18:12:00', 'Russian', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_037', 'VIS-93334601', '2026-03-18 09:57:00', 'American', 3);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_044', 'VIS-94216001', '2025-10-06 20:28:00', 'Saudi', 1);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_051', 'VIS-14478111', '2025-07-07 09:58:00', 'Russian', 6);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_058', 'VIS-49609054', '2025-07-29 11:08:00', 'Chinese', 7);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_065', 'VIS-82398083', '2025-07-24 12:58:00', 'Chinese', 5);
INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, group_size) VALUES ('SITE_004', 'VIS-74672520', '2025-06-28 15:04:00', 'American', 6);

-- Debezium CDC: logical replication publication and replica identity
ALTER TABLE bookings REPLICA IDENTITY FULL;
ALTER TABLE events REPLICA IDENTITY FULL;
ALTER TABLE reviews REPLICA IDENTITY FULL;
ALTER TABLE visitor_logs REPLICA IDENTITY FULL;

CREATE PUBLICATION heritage_pub FOR TABLE bookings, events, reviews, visitor_logs;
