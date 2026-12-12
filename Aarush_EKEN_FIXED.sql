-- EKEN DBMS | MySQL 8.0.16+ | Run once in a new schema
CREATE DATABASE IF NOT EXISTS eken_db_fixed;
USE eken_db_fixed;
CREATE TABLE categories (category_id VARCHAR(40) PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, description TEXT, image_path VARCHAR(255));
CREATE TABLE sellers (seller_id VARCHAR(40) PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(80), state VARCHAR(80), bio TEXT, specialty TEXT, established_year INT, rating DECIMAL(2,1), review_count INT, avatar VARCHAR(255), cover_image VARCHAR(255), phone VARCHAR(30), email VARCHAR(150), featured_piece VARCHAR(150));
CREATE TABLE customers (customer_id INT AUTO_INCREMENT PRIMARY KEY, full_name VARCHAR(100) NOT NULL, email VARCHAR(150) NOT NULL UNIQUE, phone VARCHAR(30), password_hash VARCHAR(255), created_at DATETIME DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE products (product_id VARCHAR(20) PRIMARY KEY, title VARCHAR(150) NOT NULL, slug VARCHAR(150) NOT NULL UNIQUE, description TEXT, price DECIMAL(12,2) NOT NULL CHECK(price>0), original_price DECIMAL(12,2), category_id VARCHAR(40) NOT NULL, seller_id VARCHAR(40) NOT NULL, width_cm DECIMAL(8,2), height_cm DECIMAL(8,2), depth_cm DECIMAL(8,2), lead_time VARCHAR(40), in_stock BOOLEAN NOT NULL, featured BOOLEAN NOT NULL, popularity INT, room_type VARCHAR(80), CONSTRAINT chk_original_price CHECK (original_price >= price), FOREIGN KEY(category_id) REFERENCES categories(category_id), FOREIGN KEY(seller_id) REFERENCES sellers(seller_id));
CREATE TABLE product_images (product_id VARCHAR(20), image_no INT, image_path VARCHAR(255) NOT NULL, PRIMARY KEY(product_id,image_no), FOREIGN KEY(product_id) REFERENCES products(product_id));
CREATE TABLE materials (material_id INT PRIMARY KEY, material_name VARCHAR(255) NOT NULL UNIQUE);
CREATE TABLE product_materials (product_id VARCHAR(20), material_id INT, PRIMARY KEY(product_id,material_id), FOREIGN KEY(product_id) REFERENCES products(product_id), FOREIGN KEY(material_id) REFERENCES materials(material_id));
CREATE TABLE cart (customer_id INT, product_id VARCHAR(20), quantity INT NOT NULL CHECK(quantity>0), PRIMARY KEY(customer_id,product_id), FOREIGN KEY(customer_id) REFERENCES customers(customer_id), FOREIGN KEY(product_id) REFERENCES products(product_id));
CREATE TABLE wishlist (customer_id INT, product_id VARCHAR(20), added_at DATETIME DEFAULT CURRENT_TIMESTAMP, PRIMARY KEY(customer_id,product_id), FOREIGN KEY(customer_id) REFERENCES customers(customer_id), FOREIGN KEY(product_id) REFERENCES products(product_id));
CREATE TABLE orders (order_id INT AUTO_INCREMENT PRIMARY KEY, order_code VARCHAR(30) NOT NULL, customer_id INT NOT NULL, status VARCHAR(40) NOT NULL, delivery_city VARCHAR(100), created_at DATETIME DEFAULT CURRENT_TIMESTAMP, UNIQUE(customer_id,order_code), FOREIGN KEY(customer_id) REFERENCES customers(customer_id));
CREATE TABLE order_items (order_id INT, product_id VARCHAR(20), quantity INT NOT NULL CHECK(quantity>0), unit_price DECIMAL(12,2) NOT NULL CHECK(unit_price>0), PRIMARY KEY(order_id,product_id), FOREIGN KEY(order_id) REFERENCES orders(order_id), FOREIGN KEY(product_id) REFERENCES products(product_id));
CREATE TABLE reviews (review_id VARCHAR(20) PRIMARY KEY, product_id VARCHAR(20) NOT NULL, customer_name VARCHAR(100) NOT NULL, location VARCHAR(100), rating INT NOT NULL CHECK(rating BETWEEN 1 AND 5), review_text TEXT, purchase_date VARCHAR(30), created_at DATETIME, FOREIGN KEY(product_id) REFERENCES products(product_id));
-- Catalogue seed data from frontend; prices converted from paise to rupees.
INSERT INTO categories VALUES
('living-room','Living Room','Sculptural seating, coffee tables, and architectural cabinetry designed for gathering and repose.','/assets/real/main page image.jpeg'),
('dining','Dining & Feasting','Heirloom solid wood dining tables and ergonomic hand-caned seating crafted for lifelong communal moments.','/assets/real/Furniture Lifestyle Scene - Dining Area.png'),
('bedroom','Bedroom Sanctuary','Platform beds, tactile dressers, and bedside companions in teak, oak, and woven rush.','/assets/real/Furniture Lifestyle Scene - Bedroom.png'),
('workspace','Atelier & Workspace','Minimalist writing bureaus, credenzas, and focused task surfaces built for unhurried creativity.','/assets/real/gemini2/p40.jpg'),
('decor','Lighting & Accents','Hand-cast brass lamps, sculpted stoneware vessels, and raw linen textiles.','/assets/real/Furniture Close-up - Wood Grain Detail.png');
INSERT INTO sellers VALUES
('atelier-taru','Taru Craft Atelier','Jodhpur','Rajasthan','Dedicated to preserving 300-year-old Marwari wood joinery and natural plant-based lacquer finishes. Each piece is hand-hewn by generational ustads using reclaimed teak and sheesham.','Hand-carved reclaimed wood, brass inlay, and traditional mortise-and-tenon construction.',1988,4.9,42,'/assets/real/studio core images/studio(1).jpeg','/assets/real/eken-brand-spotlight.png','+91 291 264 8890','curator@taruatelier.in','Eken Narmada Accent Chair'),
('veedhi-woodcraft','Veedhi Studio','Fort Kochi','Kerala','Rooted in Malabar coast maritime heritage, Veedhi crafts minimalist modernist furniture utilizing sustainable plantation teak and hand-woven natural river cane.','Steam-bent teakwood curves and traditional Thazha hand-caning.',2004,4.8,38,'/assets/real/studio core images/studio(2).jpeg','/assets/real/studio core images/studio(2).jpeg','+91 484 221 4450','namaskaram@veedhistudio.com','Eken Kaveri Armchair'),
('shilp-bengal','Shilp Karigar Guild','Santiniketan','West Bengal','A cooperative of master sculptors and turners inspired by the Bauhaus-Tagore artistic dialogue, transforming native sal and mahogany into poetic, organic home objects.','Organic sculpted forms, vegetable oil buffing, and brass joint detailing.',1996,4.9,56,'/assets/real/studio core images/studio(3).jpeg','/assets/real/studio core images/studio(3).jpeg','+91 346 325 1120','studio@shilpguild.org','Eken Indus 8-Seater Dining Table'),
('deccan-joinery','Deccan Heritage Joinery','Secunderabad','Telangana','Synthesizing Nizami architectural symmetry with brutalist modernist silhouettes. Known for monolithic console tables and stone-embedded coffee tables.','Bidri-inspired metal inlays and black basalt and granite composite tops.',2011,4.7,29,'/assets/real/studio core images/studio(4).jpeg','/assets/real/studio core images/studio(4).jpeg','+91 40 2770 9821','inquiries@deccanjoinery.in','Eken Maru Dining Set (Magnesium Hybrid)'),
('sahyadri-design','Sahyadri Studio Lab','Pune','Maharashtra','A contemporary design practice exploring the balance between industrial precision and tactile warmth. We work with salvaged timbers from demolished heritage wadas.','Wada timber restoration, clean geometric silhouettes, and ergonomic study desks.',2017,4.8,31,'/assets/real/studio core images/studio(5).jpeg','/assets/real/studio core images/studio(5).jpeg','+91 20 2567 4390','hello@sahyadristudio.com','Eken Kaveri Executive Swivel Lounge Chair');
INSERT INTO products VALUES
('prod-01','Eken Narmada Sideboard','eken-narmada-sideboard','Minimalist credenza in solid Sheesham wood with an amber walnut finish. Features four doors with hand-carved vertical ribbed fluting and inlaid aged brass strips, supported by a tapered wooden leg chassis with cross-bracing.',62000.0,68000.0,'living-room','atelier-taru',163,86,46,'4-5 weeks',1,1,89,'Living Room'),
('prod-02','Eken Betwa Accent Stool','eken-betwa-accent-stool','Cylindrical drum stool with a smooth solid mango wood top disc, a main body wrapped in natural handwoven rattan cane lattice, and a base ring detailed with vertical fluted carving.',14500.0,16500.0,'decor','veedhi-woodcraft',100,75,50,'5-6 weeks',1,0,90,'Accents & Decor'),
('prod-03','Eken Ken Two-Seater Sofa','eken-ken-two-seater-sofa','Mid-century Scandinavian sofa with an exposed light teak mango wood frame, natural woven rattan cane side arm panels, and deep forest green linen seat and back cushions.',54000.0,62000.0,'living-room','shilp-bengal',158,79,81,'3-4 weeks',1,0,91,'Living Room'),
('prod-04','Eken Indus Lounge Chair','eken-indus-lounge-chair','Low-slung lounge chair built from sculpted natural teak, featuring natural saddle leather support straps and removable cushions upholstered in terracotta and beige geometric block-print textile.',38000.0,44000.0,'living-room','deccan-joinery',76,74,86,'4-5 weeks',1,0,92,'Living Room'),
('prod-05','Eken Narmada Accent Chair','eken-narmada-accent-chair','Club armchair featuring an exposed amber walnut mango wood frame, natural woven rattan cane side arm inserts, and olive green velvet cushioning.',32000.0,36500.0,'living-room','sahyadri-design',74,81,79,'5-6 weeks',1,1,93,'Living Room'),
('prod-06','Eken Kaveri Armchair','eken-kaveri-armchair','Barrel-back armchair in matte natural teak with a continuous curved backrest enclosing a natural woven rattan cane panel, with a sand-beige linen seat pad.',28000.0,32000.0,'living-room','atelier-taru',66,76,66,'3-4 weeks',1,0,94,'Living Room'),
('prod-07','Eken Godavari Oval Coffee Table','eken-godavari-oval-coffee-table','Oval center table in solid Sheesham wood with an amber walnut finish, featuring an inset top of honed Jaisalmer yellow sandstone and vertical fluted wooden legs.',34000.0,39500.0,'living-room','veedhi-woodcraft',122,46,71,'4-5 weeks',1,0,95,'Living Room'),
('prod-08','Eken Malabar Armchair (Magnesium Hybrid)','eken-malabar-armchair-magnesium-hybrid','High-back armchair combining dark walnut Sheesham wood armrests with hand-carved arch reliefs, a satin charcoal magnesium alloy cantilever chassis, and olive green leather cushions.',72000.0,82000.0,'living-room','shilp-bengal',79,97,86,'5-6 weeks',1,1,96,'Living Room'),
('prod-09','Eken Godavari Lounge Chair (Magnesium Hybrid)','eken-godavari-lounge-chair-magnesium-hybrid','Sculptural teak shell supported by a curved champagne-gold magnesium alloy base chassis, featuring rattan cane side web and indigo raw silk cushions with gold/terracotta block prints.',85000.0,98000.0,'living-room','deccan-joinery',81,81,89,'3-4 weeks',1,0,97,'Living Room'),
('prod-10','Eken Narmada 4-Seater Grand Sofa','eken-narmada-4-seater-grand-sofa','102-inch grand sofa constructed on a satin charcoal magnesium alloy base chassis, with an Amber Walnut Sheesham wood top rail, hand-carved jaali apron, rattan cane arms, and forest green velvet upholstery.',98000.0,118000.0,'living-room','sahyadri-design',259,81,91,'4-5 weeks',1,1,88,'Living Room'),
('prod-11','Eken Kaveri Executive Swivel Lounge Chair','eken-kaveri-executive-swivel-lounge-chair','Executive swivel chair featuring a dark walnut teak shell, a splayed 4-star champagne-gold magnesium alloy base, and channel-tufted muted terracotta leather cushions.',67999.0,79000.0,'workspace','atelier-taru',84,99,89,'5-6 weeks',1,0,89,'Study & Workspace'),
('prod-12','Eken Kaveri Daybed','eken-kaveri-daybed','Sculpted Sheesham wood daybed frame in amber walnut finish, featuring full-length rattan cane side arm panels and a mattress upholstered in textured forest green linen.',57999.0,68000.0,'living-room','veedhi-woodcraft',193,71,86,'3-4 weeks',1,0,90,'Living Room'),
('prod-13','Eken Royal Amber Leather Lounge Chair','eken-royal-amber-leather-lounge-chair','Single-person lounge chair crafted from amber walnut teak wood, featuring debossed geometric cognac tan leather cushions supported by a champagne magnesium alloy chassis.',72000.0,84000.0,'living-room','shilp-bengal',81,84,86,'4-5 weeks',1,0,91,'Living Room'),
('prod-14','Eken Indus Low Lounge Table & Magnesium Chair Set','eken-indus-low-lounge-table-magnesium-chair-set','Low lounge coffee table set featuring an oval teak table with white Banswara marble inset, paired with two low cantilever chairs combining dark walnut shells, satin charcoal magnesium bases, and debossed cognac leather cushions.',79999.0,94000.0,'living-room','deccan-joinery',112,41,66,'5-6 weeks',1,0,92,'Living Room'),
('prod-15','Eken Kaveri 4-Seater Dining Bench','eken-kaveri-4-seater-dining-bench','68-inch modern bench in solid Teak wood with an amber walnut finish, supported by a satin champagne-gold magnesium alloy leg chassis, with a carved jaali wooden apron and forest green velvet cushion.',39999.0,48000.0,'living-room','sahyadri-design',173,48,46,'3-4 weeks',1,0,93,'Living Room'),
('prod-16','Eken Indus Low-Slung Lounge Chair (Magnesium Hybrid)','eken-indus-low-slung-lounge-chair-magnesium-hybrid','Low-slung lounge chair with a dark walnut Sheesham wood shell on a curved satin charcoal magnesium alloy cantilever base, with woven cane side panels and muted terracotta leather cushions.',64500.0,76000.0,'living-room','atelier-taru',79,76,86,'4-5 weeks',1,0,94,'Living Room'),
('prod-17','Eken Gomati Dining Chair','eken-gomati-dining-chair','Dining chair crafted from dark walnut Sheesham wood with an arched rear leg structure and a wrapped backrest in burnt terracotta linen.',16500.0,19000.0,'dining','veedhi-woodcraft',56,81,56,'5-6 weeks',1,0,95,'Dining & Feasting'),
('prod-18','Eken Krishna Bar Cabinet','eken-krishna-bar-cabinet','Dark walnut Sheesham bar armoire set on an aged brass leg frame, featuring etched geometric jaali doors with inlaid brass wire patterns.',68000.0,78000.0,'dining','shilp-bengal',91,137,46,'3-4 weeks',1,0,96,'Dining & Feasting'),
('prod-19','Eken Indus 8-Seater Dining Table','eken-indus-8-seater-dining-table','84-inch rectangular dining table crafted from long-grain natural Indian Teak wood, featuring hand-carved arch aprons running under all sides.',78000.0,89000.0,'dining','deccan-joinery',213,76,102,'4-5 weeks',1,1,97,'Dining & Feasting'),
('prod-20','Eken Krishna Dining Chairs (Pair)','eken-krishna-dining-chairs-pair','Pair of natural teak dining chairs with square woven rattan cane backrests and padded seats in dark forest green and gold block-printed cotton.',36000.0,42000.0,'dining','sahyadri-design',51,86,53,'5-6 weeks',1,0,88,'Dining & Feasting'),
('prod-21','Eken Maru Dining Set (Magnesium Hybrid)','eken-maru-dining-set-magnesium-hybrid','48-inch round dark walnut mango wood table with a champagne magnesium alloy leg chassis, paired with 4 cane-back chairs with olive velvet seats.',125000.0,142000.0,'dining','atelier-taru',51,81,53,'3-4 weeks',1,0,89,'Dining & Feasting'),
('prod-22','Eken Coromandel 6-Seater Dining Table','eken-coromandel-6-seater-dining-table','72-inch rectangular dining table featuring an inset top of honed white Banswara marble, surrounded by a warm oak rim and a champagne magnesium alloy apron.',88000.0,98000.0,'dining','veedhi-woodcraft',183,76,91,'4-5 weeks',1,0,90,'Dining & Feasting'),
('prod-23','Eken Yamuna Dining Set','eken-yamuna-dining-set','Polished teak table with a champagne-gold magnesium alloy apron and leg chassis, surrounded by 6 chairs with champagne magnesium legs, cane backs, and rust raw silk pads.',145000.0,165000.0,'dining','shilp-bengal',183,76,91,'5-6 weeks',1,0,91,'Dining & Feasting'),
('prod-24','Eken Betwa 8-Seater Grand Dining Set','eken-betwa-8-seater-grand-dining-set','96-inch rectangular teak dining table with white Banswara marble inset and champagne magnesium foot ferrules, paired with 8 cane-back chairs with indigo raw silk seats.',158000.0,185000.0,'dining','deccan-joinery',244,76,107,'3-4 weeks',1,1,92,'Dining & Feasting'),
('prod-25','Eken Compact Bistro Set (2-Person)','eken-compact-bistro-set-2-person','2-person dinette featuring a 32-inch round teak pedestal table and two matching chairs with handwoven natural rattan cane backrests and sand-beige linen cushions.',37500.0,45000.0,'dining','sahyadri-design',48,81,51,'4-5 weeks',1,0,93,'Dining & Feasting'),
('prod-26','Eken Small Apartment Dinette (2-Person)','eken-small-apartment-dinette-2-person','Square dark walnut Sheesham wood table paired with two forest green velvet dining chairs featuring vertical channel tufting and tapered brass legs.',34999.0,42000.0,'dining','atelier-taru',86,76,86,'5-6 weeks',1,0,94,'Dining & Feasting'),
('prod-27','Eken Sculptural Molded Teak Set (2-Person)','eken-sculptural-molded-teak-set-2-person','Round teak pedestal table paired with two ergonomic molded teak plywood chairs with backrest cutouts, terracotta seat cushions, and slim brass legs.',39999.0,48000.0,'dining','veedhi-woodcraft',53,79,53,'3-4 weeks',1,0,95,'Dining & Feasting'),
('prod-28','Eken Indus Dining Chair (Dabu Print)','eken-indus-dining-chair-dabu-print','Straight-on elevation dining chair built with a curved teak frame, cushioned seat and backrest upholstered in traditional indigo Dabu geometric block-printed cotton canvas.',18999.0,22500.0,'dining','shilp-bengal',53,84,56,'4-5 weeks',1,0,96,'Dining & Feasting'),
('prod-29','Eken Nook 2-Person Leather & Magnesium Dining Set','eken-nook-2-person-leather-magnesium-dining-set','36-inch round Mango wood table with a champagne-gold magnesium pillar base, paired with 2 teak chairs with rattan cane backs and terracotta leather cushions.',56999.0,68000.0,'dining','deccan-joinery',51,81,53,'5-6 weeks',1,0,97,'Dining & Feasting'),
('prod-30','Eken Gomati 6-Person Grand Dining Set','eken-gomati-6-person-grand-dining-set','72-inch rectangular solid teak table with a champagne-gold magnesium apron, surrounded by 6 matching teak chairs with natural cane backs and indigo raw silk seat pads.',126000.0,148000.0,'dining','sahyadri-design',183,76,91,'3-4 weeks',1,0,88,'Dining & Feasting'),
('prod-31','Eken Son Chest of Drawers','eken-son-chest-of-drawers','Vertical 6-drawer chest in dark walnut Sheesham wood, featuring exposed finger box joinery corners and recessed circular aged brass pulls.',42000.0,48000.0,'bedroom','atelier-taru',86,132,46,'4-5 weeks',1,1,89,'Bedroom Sanctuary'),
('prod-32','Eken Son Upholstered Storage Bed','eken-son-upholstered-storage-bed','King platform bed in dark walnut Sheesham wood with integrated side storage drawers, featuring a sand beige linen headboard with vertical stepwell channel quilting.',75000.0,86000.0,'bedroom','veedhi-woodcraft',198,137,213,'5-6 weeks',1,0,90,'Bedroom Sanctuary'),
('prod-33','Eken Narmada Canopy Bed','eken-narmada-canopy-bed','Four-poster king canopy bed in amber walnut Sheesham wood, detailed with hand-carved post finials and a soft neutral beige linen headboard.',82000.0,94000.0,'bedroom','shilp-bengal',198,208,213,'3-4 weeks',1,0,91,'Bedroom Sanctuary'),
('prod-34','Eken Sabarmati Nightstand Pair','eken-sabarmati-nightstand-pair','Pair of nightstands in amber walnut Sheesham wood, featuring an upper open cubby and a single drawer front inset with hand-carved jaali lattice.',22000.0,26000.0,'bedroom','deccan-joinery',51,61,46,'4-5 weeks',1,0,92,'Bedroom Sanctuary'),
('prod-35','Eken Konkan Modern Poster Bed (Magnesium Hybrid)','eken-konkan-modern-poster-bed-magnesium-hybrid','King bed constructed from amber walnut teak posts connected by satin champagne magnesium alloy canopy joints, with a large natural rattan cane headboard.',98000.0,112000.0,'bedroom','sahyadri-design',198,203,213,'5-6 weeks',1,0,93,'Bedroom Sanctuary'),
('prod-36','Eken Brahmaputra King Bed (Magnesium Hybrid)','eken-brahmaputra-king-bed-magnesium-hybrid','Dark matte magnesium alloy canopy frame with a high forest green velvet headboard, topped by a Sheesham wood accent bar with carved jaali details.',135000.0,155000.0,'bedroom','atelier-taru',203,213,218,'3-4 weeks',1,1,94,'Bedroom Sanctuary'),
('prod-37','Eken Godavari Bedside Table','eken-godavari-bedside-table','Amber walnut Sheesham wood nightstand featuring a smooth solid wood top surface and a single drawer facade inset with intricate hand-carved geometric jaali work and a teardrop aged brass pull handle.',20499.0,24500.0,'bedroom','veedhi-woodcraft',56,61,46,'4-5 weeks',1,0,95,'Bedroom Sanctuary'),
('prod-38','Eken Narmada Single Bed','eken-narmada-single-bed','Single platform bed built from amber walnut Sheesham wood with champagne magnesium corner brackets and a rattan cane headboard panel bordered by an ivory linen cushion.',43999.0,52000.0,'bedroom','shilp-bengal',107,122,198,'5-6 weeks',1,0,96,'Bedroom Sanctuary'),
('prod-39','Eken Krishna Entryway Console Table','eken-krishna-entryway-console-table','60-inch natural teak wood console featuring twin drawers with carved sunburst block motifs, an inset top of honed Jaisalmer yellow sandstone, and fluted legs.',48000.0,54000.0,'decor','deccan-joinery',152,81,41,'3-4 weeks',1,0,97,'Accents & Decor'),
('prod-40','Eken Godavari Writing Desk','eken-godavari-writing-desk','Executive desk in natural Indian Teak featuring an inset deep forest green leather writing surface, brass pull knobs, and a central drawer front hand-carved with a jaali lattice pattern.',46000.0,52000.0,'workspace','sahyadri-design',137,76,66,'4-5 weeks',1,0,88,'Study & Workspace');
INSERT INTO product_images VALUES
('prod-01',1,'/assets/real/gemini2/p5.png'),
('prod-01',2,'/assets/real/gemini2/p5(2).png'),
('prod-02',1,'/assets/real/gemini2/p8.png'),
('prod-02',2,'/assets/real/gemini2/p8(2).png'),
('prod-03',1,'/assets/real/gemini2/p25.png'),
('prod-03',2,'/assets/real/gemini2/p25(2).png'),
('prod-04',1,'/assets/real/gemini2/p31.jpg'),
('prod-04',2,'/assets/real/gemini2/p31(2).jpg'),
('prod-05',1,'/assets/real/gemini2/p14.png'),
('prod-05',2,'/assets/real/gemini2/p14(2).png'),
('prod-06',1,'/assets/real/gemini2/p16.png'),
('prod-06',2,'/assets/real/gemini2/p16(2).png'),
('prod-07',1,'/assets/real/gemini2/p17.png'),
('prod-07',2,'/assets/real/gemini2/p1.png'),
('prod-08',1,'/assets/real/gemini2/hero p20.png'),
('prod-08',2,'/assets/real/gemini2/hero p20(2).png'),
('prod-09',1,'/assets/real/gemini2/p24 hero.png'),
('prod-09',2,'/assets/real/gemini2/p24(2) hero.png'),
('prod-10',1,'/assets/real/gemini2/p25.png'),
('prod-10',2,'/assets/real/gemini2/p25(2).png'),
('prod-11',1,'/assets/real/gemini2/p26.png'),
('prod-11',2,'/assets/real/gemini2/p26(2).png'),
('prod-12',1,'/assets/real/gemini2/p32 hero.jpg'),
('prod-12',2,'/assets/real/gemini2/p32(2) hero.jpg'),
('prod-13',1,'/assets/real/gemini2/p33(hero).jpg'),
('prod-13',2,'/assets/real/gemini2/p33(2).jpg'),
('prod-14',1,'/assets/real/gemini2/p37 (1).jpg'),
('prod-14',2,'/assets/real/gemini2/p17.png'),
('prod-15',1,'/assets/real/gemini2/p40.jpg'),
('prod-15',2,'/assets/real/gemini2/p40(2).jpg'),
('prod-16',1,'/assets/real/gemini2/p41(hero).jpg'),
('prod-16',2,'/assets/real/gemini2/p41(2).jpg'),
('prod-17',1,'/assets/real/gemini2/p7.png'),
('prod-17',2,'/assets/real/gemini2/p7(2).png'),
('prod-18',1,'/assets/real/gemini2/p2.png'),
('prod-18',2,'/assets/real/gemini2/p2(2).png'),
('prod-19',1,'/assets/real/gemini2/p4.png'),
('prod-19',2,'/assets/real/gemini2/p4(2).png'),
('prod-20',1,'/assets/real/gemini2/p10.png'),
('prod-20',2,'/assets/real/gemini2/p10(2).png'),
('prod-21',1,'/assets/real/gemini2/p18.png'),
('prod-21',2,'/assets/real/gemini2/p18(2).png'),
('prod-22',1,'/assets/real/gemini2/p21.png'),
('prod-22',2,'/assets/real/gemini2/p21(2).png'),
('prod-23',1,'/assets/real/gemini2/p23 hero.png'),
('prod-23',2,'/assets/real/gemini2/p23(2).png'),
('prod-24',1,'/assets/real/gemini2/p27(1) hero.png'),
('prod-24',2,'/assets/real/gemini2/p27.png'),
('prod-25',1,'/assets/real/gemini2/p28(hero).png'),
('prod-25',2,'/assets/real/gemini2/p28(2).png'),
('prod-26',1,'/assets/real/gemini2/p29(hero).png'),
('prod-26',2,'/assets/real/gemini2/p29 (2).png'),
('prod-27',1,'/assets/real/gemini2/p30(hero).png'),
('prod-27',2,'/assets/real/gemini2/p34.jpg'),
('prod-28',1,'/assets/real/gemini2/p39.jpg'),
('prod-28',2,'/assets/real/gemini2/p39(2).jpg'),
('prod-29',1,'/assets/real/gemini2/p34.jpg'),
('prod-29',2,'/assets/real/gemini2/p34(2).jpg'),
('prod-30',1,'/assets/real/gemini2/best hero 35.jpg'),
('prod-30',2,'/assets/real/gemini2/p27.png'),
('prod-31',1,'/assets/real/gemini2/p9.png'),
('prod-31',2,'/assets/real/gemini2/p9(2).png'),
('prod-32',1,'/assets/real/gemini2/p12.png'),
('prod-32',2,'/assets/real/gemini2/p12(2).png'),
('prod-33',1,'/assets/real/gemini2/p3.png'),
('prod-33',2,'/assets/real/gemini2/p3(2).png'),
('prod-34',1,'/assets/real/gemini2/p3(2).png'),
('prod-34',2,'/assets/real/gemini2/p3.png'),
('prod-35',1,'/assets/real/gemini2/p19.png'),
('prod-35',2,'/assets/real/gemini2/p19(2).png'),
('prod-36',1,'/assets/real/gemini2/p22.png'),
('prod-36',2,'/assets/real/gemini2/p22(2).png'),
('prod-37',1,'/assets/real/gemini2/p8.png'),
('prod-37',2,'/assets/real/gemini2/p8(2).png'),
('prod-38',1,'/assets/real/gemini2/p36.jpg'),
('prod-38',2,'/assets/real/gemini2/p19(2).png'),
('prod-39',1,'/assets/real/gemini2/p15.png'),
('prod-39',2,'/assets/real/gemini2/p15(2).png'),
('prod-40',1,'/assets/real/gemini2/p6.png'),
('prod-40',2,'/assets/real/gemini2/p6(2).png');
INSERT INTO materials VALUES
(1,'Aged Brass Base Frame'),
(2,'Aged Brass Hardware'),
(3,'Aged Brass Inlays'),
(4,'Banswara Marble'),
(5,'Beige Linen'),
(6,'Brass Knobs'),
(7,'Brass Legs'),
(8,'Brass Pull Tabs'),
(9,'Brass Pulls'),
(10,'Brass Wire Inlays'),
(11,'Burnt Terracotta Linen'),
(12,'Carved Sheesham Wood'),
(13,'Champagne Gold Magnesium Alloy'),
(14,'Champagne Gold Magnesium Alloy Base'),
(15,'Champagne Magnesium Alloy'),
(16,'Champagne Magnesium Alloy Base'),
(17,'Champagne-Gold Magnesium Alloy'),
(18,'Charcoal Magnesium Alloy'),
(19,'Cognac Leather'),
(20,'Cognac Tan Full-Grain Leather'),
(21,'Dark Matte Magnesium Alloy'),
(22,'Dark Walnut Sheesham Wood'),
(23,'Deep Forest Green Velvet'),
(24,'Forest Green Leather Inset'),
(25,'Forest Green Linen'),
(26,'Forest Green Velvet'),
(27,'Forest Green/Gold Block-Printed Cotton'),
(28,'High-Density Foam'),
(29,'Honed Jaisalmer Sandstone'),
(30,'Honed Jaisalmer Sandstone Top'),
(31,'Honed White Banswara Marble'),
(32,'Indigo Block-Printed Raw Silk'),
(33,'Indigo Dabu Block-Printed Cotton Canvas'),
(34,'Indigo Raw Silk'),
(35,'Ivory Linen'),
(36,'Magnesium Ferrules'),
(37,'Mango Wood (Dark Walnut finish)'),
(38,'Molded Teak Plywood'),
(39,'Muted Terracotta Leather'),
(40,'Natural Rattan Cane'),
(41,'Natural Teak Wood'),
(42,'Olive Green Leather'),
(43,'Olive Green Velvet'),
(44,'Olive Velvet'),
(45,'Rattan Cane'),
(46,'Rust Raw Silk'),
(47,'Saddle Leather Straps'),
(48,'Sand Beige Quilted Linen'),
(49,'Sand-Beige Linen'),
(50,'Satin Champagne Magnesium Alloy'),
(51,'Satin Champagne Magnesium Alloy Brackets'),
(52,'Satin Charcoal Magnesium Alloy'),
(53,'Solid Indian Teak Wood'),
(54,'Solid Indian Teak Wood (Natural finish)'),
(55,'Solid Mango Wood'),
(56,'Solid Mango Wood (Amber Walnut finish)'),
(57,'Solid Mango Wood (Light Teak finish)'),
(58,'Solid Mango Wood (Natural Amber finish)'),
(59,'Solid Natural Teak Wood'),
(60,'Solid Sheesham Wood'),
(61,'Solid Sheesham Wood (Amber Walnut finish)'),
(62,'Solid Sheesham Wood (Dark Walnut finish)'),
(63,'Solid Teak Pedestal'),
(64,'Solid Teak Wood'),
(65,'Solid Teak Wood (Dark Walnut finish)'),
(66,'Tapered Brass Legs'),
(67,'Teak & Walnut Wood'),
(68,'Teak Wood'),
(69,'Teak Wood (Amber Walnut finish)'),
(70,'Terracotta Fabric'),
(71,'Terracotta Leather'),
(72,'Terracotta/Beige Block-Print Fabric'),
(73,'Warm Oak Wood'),
(74,'White Banswara Marble'),
(75,'Woven Rattan Cane');
INSERT INTO product_materials VALUES
('prod-01',61),
('prod-01',3),
('prod-02',58),
('prod-02',40),
('prod-03',57),
('prod-03',45),
('prod-03',25),
('prod-04',53),
('prod-04',47),
('prod-04',72),
('prod-05',56),
('prod-05',40),
('prod-05',43),
('prod-06',64),
('prod-06',40),
('prod-06',49),
('prod-07',61),
('prod-07',30),
('prod-08',22),
('prod-08',52),
('prod-08',42),
('prod-09',64),
('prod-09',14),
('prod-09',32),
('prod-09',45),
('prod-10',18),
('prod-10',60),
('prod-10',45),
('prod-10',26),
('prod-11',65),
('prod-11',14),
('prod-11',39),
('prod-12',60),
('prod-12',40),
('prod-12',25),
('prod-13',64),
('prod-13',16),
('prod-13',20),
('prod-14',67),
('prod-14',4),
('prod-14',18),
('prod-14',19),
('prod-15',64),
('prod-15',50),
('prod-15',23),
('prod-16',60),
('prod-16',18),
('prod-16',40),
('prod-16',71),
('prod-17',22),
('prod-17',11),
('prod-18',60),
('prod-18',10),
('prod-18',1),
('prod-19',54),
('prod-20',41),
('prod-20',75),
('prod-20',27),
('prod-21',37),
('prod-21',13),
('prod-21',45),
('prod-21',44),
('prod-22',31),
('prod-22',73),
('prod-22',15),
('prod-23',64),
('prod-23',13),
('prod-23',45),
('prod-23',46),
('prod-24',69),
('prod-24',74),
('prod-24',36),
('prod-24',45),
('prod-24',34),
('prod-25',64),
('prod-25',40),
('prod-25',49),
('prod-26',62),
('prod-26',26),
('prod-26',66),
('prod-27',38),
('prod-27',63),
('prod-27',70),
('prod-27',7),
('prod-28',64),
('prod-28',33),
('prod-28',28),
('prod-29',55),
('prod-29',68),
('prod-29',15),
('prod-29',45),
('prod-29',71),
('prod-30',64),
('prod-30',17),
('prod-30',40),
('prod-30',34),
('prod-31',62),
('prod-31',2),
('prod-32',22),
('prod-32',48),
('prod-32',9),
('prod-33',61),
('prod-33',5),
('prod-34',61),
('prod-34',8),
('prod-35',68),
('prod-35',51),
('prod-35',45),
('prod-36',21),
('prod-36',26),
('prod-36',12),
('prod-37',61),
('prod-37',2),
('prod-38',60),
('prod-38',50),
('prod-38',40),
('prod-38',35),
('prod-39',59),
('prod-39',29),
('prod-39',2),
('prod-40',53),
('prod-40',24),
('prod-40',6);
INSERT INTO customers(full_name,email) VALUES ('Aditya Sharma','aditya@example.com'),('Aditya Sharma','patron@example.com'),('Demo Customer','demo@example.com');
INSERT INTO orders VALUES
(1,'EKEN-8924',1,'WHITE-GLOVE DISPATCHED','Koramangala, Bengaluru','2026-10-18 10:30:00'),
(2,'EKEN-8419',1,'DELIVERED','Koramangala, Bengaluru','2026-09-04 14:15:00'),
(3,'EKEN-8924',2,'WHITE-GLOVE DISPATCHED','Koramangala, Bengaluru','2026-10-18 10:30:00');
INSERT INTO order_items VALUES
(1,'prod-05',1,32000.0),
(2,'prod-19',1,78000.0),
(3,'prod-05',1,32000.0);
INSERT INTO reviews VALUES
('rev-01','prod-10','Ananya Deshmukh','Koramangala, Bengaluru',5,'The Narmada grand sofa has completely anchored our living room. The carved jaali apron brings an understated temple-carving warmth that guests constantly notice. The forest green velvet has held up exceptionally well through eight months of everyday family use.','February 2026','2026-02-14 09:30:00'),
('rev-02','prod-19','Kavita & Rajesh Iyer','Bandra West, Mumbai',5,'We spent months searching for a solid teak dining table that would accommodate festive family dinners without feeling imposing. The architectural arch aprons on the Indus table give it a graceful lightness, and the natural oil finish feels wonderfully tactile.','November 2025','2025-11-20 14:15:00'),
('rev-03','prod-33','Dr. Vikramaditya Singhania','Civil Lines, Jaipur',5,'The Sheesham wood in the Narmada canopy bed is seasoned to perfection—there is zero creaking or shifting. The hand-carved finials at the post tops are executed with the precision of museum-grade restoration work. An heirloom piece in the truest sense.','December 2025','2025-12-08 11:45:00'),
('rev-04','prod-05','Zoya Merchant','Colaba, Mumbai',5,'The Narmada accent chair strikes an elusive balance between low-slung club proportions and handwoven cane armrests. The muted olive green velvet cushion provides deep, supportive comfort for evening reading by our sea-facing balcony.','January 2026','2026-01-18 16:20:00'),
('rev-05','prod-07','Devika & Samar Banerjee','Alipore, Kolkata',5,'The honed Jaisalmer yellow sandstone top on the Godavari coffee table is stunning. The stone has a subtle matte warmth that does not ring cold like polished granite, and the fluted wooden legs provide architectural gravitas to our central seating area.','March 2026','2026-03-05 12:00:00'),
('rev-06','prod-40','Arjun Somani','Prabhadevi, Mumbai',5,'Working from the Godavari writing desk has made daily studio work an unhurried joy. The inset forest green leather writing surface and hand-carved jaali central drawer remind me of heritage architecture every morning. The proportions are ergonomically spot-on.','April 2026','2026-04-12 10:10:00'),
('rev-07','prod-39','Pooja & Rohan Mehra','Golf Links, New Delhi',5,'The Krishna console table greets everyone entering our home. The sunburst carving on the twin drawer faces is remarkably crisp, and the side brass pulls have acquired a pleasant natural patina over the last five months. White-glove assembly was seamless.','May 2026','2026-05-22 17:35:00'),
('rev-08','prod-34','Nandini Pillai','Jubilee Hills, Hyderabad',5,'A thoughtful pair of nightstands with generous open cubbies for books and a discreet single drawer with intricate wooden jaali fretwork. The amber walnut finish matches our heritage teak wardrobe seamlessly. Compact footprint with substantial storage.','June 2026','2026-06-19 13:40:00'),
('rev-09','prod-11','Kabir Mathur','Vasant Vihar, New Delhi',5,'The Kaveri executive swivel chair is worth every rupee. The splayed champagne magnesium swivel base operates with whisper-quiet precision, and the channel-tufted terracotta leather has softened into an extraordinarily comfortable contour for long studio sessions.','July 2026','2026-07-28 15:25:00');
-- Use case 1: catalogue join and filtering
SELECT p.product_id,p.title,p.price,c.name AS category,s.name AS seller FROM products p JOIN categories c ON p.category_id=c.category_id JOIN sellers s ON p.seller_id=s.seller_id;
SELECT title,price FROM products WHERE price BETWEEN 20000 AND 60000 ORDER BY price;
-- Use case 2: aggregation and subquery
SELECT category_id,COUNT(*) AS product_count FROM products GROUP BY category_id;
SELECT title,price FROM products WHERE price>(SELECT AVG(price) FROM products);
-- Use case 3: views and index
CREATE VIEW available_products AS SELECT product_id,title,price,category_id FROM products WHERE in_stock=TRUE;
CREATE VIEW order_summary AS SELECT o.order_id,o.order_code,o.customer_id,o.status,SUM(i.quantity*i.unit_price) AS total FROM orders o JOIN order_items i ON o.order_id=i.order_id GROUP BY o.order_id,o.order_code,o.customer_id,o.status;
CREATE INDEX idx_product_price ON products(price);
SELECT * FROM available_products;
SELECT * FROM order_summary WHERE customer_id=1;
DELIMITER $$
-- Use case 4: validate cart inserts and updates
CREATE TRIGGER cart_before_insert BEFORE INSERT ON cart FOR EACH ROW
BEGIN
 IF NEW.quantity<=0 OR NOT EXISTS(SELECT 1 FROM products WHERE product_id=NEW.product_id AND in_stock=TRUE) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid quantity or unavailable product';
 END IF;
END$$
CREATE TRIGGER cart_before_update BEFORE UPDATE ON cart FOR EACH ROW
BEGIN
 IF NEW.quantity<=0 OR NOT EXISTS(SELECT 1 FROM products WHERE product_id=NEW.product_id AND in_stock=TRUE) THEN
 SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid quantity or unavailable product';
 END IF;
END$$
-- Use case 5: add product to cart with IN parameters
CREATE PROCEDURE add_to_cart(IN p_customer INT, IN p_product VARCHAR(20), IN p_qty INT)
BEGIN
 INSERT INTO cart VALUES(p_customer,p_product,p_qty) ON DUPLICATE KEY UPDATE quantity=quantity+p_qty;
END$$
-- Use case 6: calculate cart amount using a function
CREATE FUNCTION cart_total(p_customer INT) RETURNS DECIMAL(18,2)
READS SQL DATA
BEGIN
 DECLARE v_total DECIMAL(18,2);
 SELECT COALESCE(SUM(c.quantity*p.price),0) INTO v_total FROM cart c JOIN products p ON c.product_id=p.product_id WHERE c.customer_id=p_customer;
 RETURN v_total;
END$$
-- Use case 7: count products for a seller using OUT
CREATE PROCEDURE seller_product_count(IN p_seller VARCHAR(40), OUT p_count INT)
BEGIN
 SELECT COUNT(*) INTO p_count FROM products WHERE seller_id=p_seller;
END$$
-- Use case 8: cursor and loop to count available catalogue products
CREATE PROCEDURE inventory_report(OUT p_count INT)
BEGIN
 DECLARE done INT DEFAULT 0;
 DECLARE v_stock BOOLEAN;
 DECLARE cur CURSOR FOR SELECT in_stock FROM products;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
 SET p_count=0;
 OPEN cur;
 read_loop: LOOP
 FETCH cur INTO v_stock;
 IF done=1 THEN LEAVE read_loop; END IF;
 IF v_stock=TRUE THEN SET p_count=p_count+1; END IF;
 END LOOP;
 CLOSE cur;
END$$
-- Use case 9: atomic order history insertion (DBMS demo, not frontend checkout)
CREATE PROCEDURE record_order(IN p_customer INT, IN p_code VARCHAR(30), IN p_city VARCHAR(100), IN p_product VARCHAR(20), IN p_qty INT)
BEGIN
 DECLARE v_order INT;
 DECLARE v_price DECIMAL(12,2) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 SELECT MAX(price) INTO v_price FROM products WHERE product_id=p_product AND in_stock=TRUE;
 IF v_price IS NULL OR p_qty IS NULL OR p_qty<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid order item'; END IF;
 INSERT INTO orders(order_code,customer_id,status,delivery_city) VALUES(p_code,p_customer,'PLACED',p_city);
 SET v_order=LAST_INSERT_ID();
 INSERT INTO order_items VALUES(v_order,p_product,p_qty,v_price);
 COMMIT;
END$$
DELIMITER ;
-- Demonstration commands
CALL add_to_cart(3,'prod-01',1);
CALL add_to_cart(3,'prod-02',2);
SELECT cart_total(3) AS cart_amount;
INSERT INTO wishlist(customer_id,product_id) VALUES(3,'prod-03');
SELECT * FROM wishlist WHERE customer_id=3;
CALL seller_product_count('atelier-taru',@n); SELECT @n AS product_count;
CALL inventory_report(@available); SELECT @available AS available_count;
CALL record_order(3,'DEMO-001','Chandigarh','prod-01',1);
SELECT * FROM order_summary WHERE customer_id=3;
UPDATE orders SET status='DELIVERED' WHERE customer_id=3 AND order_code='DEMO-001';
UPDATE cart SET quantity=3 WHERE customer_id=3 AND product_id='prod-02';
DELETE FROM wishlist WHERE customer_id=3 AND product_id='prod-03';
-- Run failure tests individually (expected errors):
-- CALL add_to_cart(3,'prod-01',0);
-- CALL record_order(3,'DEMO-002','Chandigarh','prod-01',0);
-- SELECT * FROM orders WHERE order_code='DEMO-002';
SHOW TABLES;
