-- ATSARA RESTAURANT DATABASE SCHEMA
-- Execute this script in the Supabase SQL Editor to set up your database tables,
-- row-level security (RLS) policies, and insert mock data.

-- 1. DROP EXISTING TABLES (IF ANY)
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS menu_items;

-- 2. CREATE MENU ITEMS TABLE
CREATE TABLE menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    price NUMERIC NOT NULL CHECK (price >= 0),
    category TEXT NOT NULL, -- e.g., 'Appetizers', 'Main Course', 'Desserts', 'Drinks'
    image_url TEXT,
    is_available BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. CREATE ORDERS TABLE
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_name TEXT NOT NULL,
    table_number TEXT, -- Nullable (for takeaway orders)
    order_type TEXT NOT NULL CHECK (order_type IN ('dine-in', 'takeaway')),
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'preparing', 'ready', 'served', 'cancelled')),
    total_price NUMERIC NOT NULL CHECK (total_price >= 0),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 4. CREATE ORDER ITEMS TABLE (Relational Mapping)
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE NOT NULL,
    menu_item_id UUID, -- Optional relationship in case item is deleted later
    name TEXT NOT NULL, -- Saved name at order time
    price NUMERIC NOT NULL CHECK (price >= 0), -- Saved price at order time
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    notes TEXT
);

-- 5. ENABLE ROW-LEVEL SECURITY (RLS) FOR ALL TABLES
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- 6. SET UP POLICIES FOR MENU ITEMS
-- Everyone can read menu items
CREATE POLICY "Allow public read menu_items" ON menu_items 
    FOR SELECT USING (true);

-- Only authenticated users (staff) can insert/update/delete menu items
CREATE POLICY "Allow staff write menu_items" ON menu_items 
    FOR ALL TO authenticated USING (true);

-- 7. SET UP POLICIES FOR ORDERS
-- Anyone can insert a new order (customers)
CREATE POLICY "Allow public insert orders" ON orders 
    FOR INSERT WITH CHECK (true);

-- Anyone can read orders (so customers can track their orders by ID)
CREATE POLICY "Allow public read orders" ON orders 
    FOR SELECT USING (true);

-- Only authenticated staff can update order records (e.g., status changes)
CREATE POLICY "Allow staff write orders" ON orders 
    FOR UPDATE TO authenticated USING (true) WITH CHECK (true);

-- 8. SET UP POLICIES FOR ORDER ITEMS
-- Anyone can insert order items
CREATE POLICY "Allow public insert order_items" ON order_items 
    FOR INSERT WITH CHECK (true);

-- Anyone can read order items
CREATE POLICY "Allow public read order_items" ON order_items 
    FOR SELECT USING (true);

-- Only authenticated staff can write/update order items
CREATE POLICY "Allow staff write order_items" ON order_items 
    FOR ALL TO authenticated USING (true);


-- 9. INSERT INITIAL MOCK DISHES FOR ATSARA
INSERT INTO menu_items (name, description, price, category, image_url, is_available) VALUES
('ถุงทองอัญชรา (Money Bags)', 'ถุงทองทอดกรอบสอดไส้ไก่สับและกุ้ง ปรุงรสกลมกล่อม เสิร์ฟพร้อมน้ำจิ้มบ๊วยหวาน', 120.00, 'Appetizers', 'https://images.unsplash.com/photo-1541696432-82c6da8ce7bf?auto=format&fit=crop&q=80&w=600', true),
('ปอเปี๊ยะทอด (Spring Rolls)', 'ปอเปี๊ยะไส้วุ้นเส้นและผักสด ทอดจนสีเหลืองทอง กรอบนอกนุ่มใน', 95.00, 'Appetizers', 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=600', true),
('ผัดไทยกุ้งแม่น้ำ (River Prawn Pad Thai)', 'ผัดไทยสูตรโบราณ เส้นจันท์เหนียวนุ่ม ผัดกับกุ้งแม่น้ำยักษ์ เต้าหู้เหลือง และไข่เป็ด', 220.00, 'Main Course', 'https://images.unsplash.com/photo-1626804475315-9644b37a2fc4?auto=format&fit=crop&q=80&w=600', true),
('แกงเขียวหวานไก่โรตี (Green Curry with Roti)', 'แกงเขียวหวานไก่เนื้อนุ่ม เข้มข้นด้วยหัวกะทิสดและเครื่องแกงตำเอง เสิร์ฟพร้อมแป้งโรตีกรอบ', 180.00, 'Main Course', 'https://images.unsplash.com/photo-1455619452474-d2be8b1e70cd?auto=format&fit=crop&q=80&w=600', true),
('ข้าวผัดสับปะรด (Pineapple Fried Rice)', 'ข้าวผัดผงกะหรี่หอมกรุ่น ใส่เนื้อกุ้ง กุนเชียง ลูกเกด เม็ดมะม่วงหิมพานต์ เสิร์ฟในผลสับปะรดผ่าครึ่ง', 195.00, 'Main Course', 'https://images.unsplash.com/photo-1512058564366-18510be2db19?auto=format&fit=crop&q=80&w=600', true),
('ต้มยำกุ้งน้ำข้น (Tom Yum Goong)', 'ต้มยำกุ้งแม่น้ำรสจัดจ้าน ครบเครื่องสมุนไพร ข่า ตะไคร้ ใบมะกรูด บีบมะนาวสด', 250.00, 'Main Course', 'https://images.unsplash.com/photo-1548943487-a2e4e43b4853?auto=format&fit=crop&q=80&w=600', true),
('ข้าวเหนียวมะม่วง (Mango Sticky Rice)', 'มะม่วงน้ำดอกไม้หวานฉ่ำ เสิร์ฟเคียงข้าวเหนียวมูนกะทิสด โรยด้วยถั่วทองกรอบ', 140.00, 'Desserts', 'https://images.unsplash.com/photo-1528279027-68f0d7fce9f1?auto=format&fit=crop&q=80&w=600', true),
('บัวลอยสามสีกะทิสด (Three-Color Bua Loy)', 'บัวลอยแป้งนุ่มนิ่มจากธรรมชาติ (อัญชัน, ฟักทอง, ใบเตย) ในน้ำกะทิสดมะพร้าวอ่อนหวานมัน', 85.00, 'Desserts', 'https://images.unsplash.com/photo-1508737027454-e6454ef45afd?auto=format&fit=crop&q=80&w=600', true),
('น้ำอัญชันมะนาวสด (Butterfly Pea Lemonade)', 'น้ำสมุนไพรอัญชันสีน้ำเงินอมม่วง ผสมน้ำมะนาวคั้นสดรสเปรี้ยวอมหวาน ชื่นใจ', 65.00, 'Drinks', 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&q=80&w=600', true),
('ชาไทยเย็นสูตรโบราณ (Thai Iced Tea)', 'ชาไทยสีส้มเข้มข้น หอมชาใต้ ชงสดแก้วต่อแก้ว ราดนมข้นหวานและนมข้นจืดด้านบน', 70.00, 'Drinks', 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?auto=format&fit=crop&q=80&w=600', true);

-- Real-time Publication setup (allows websockets to broadcast updates to clients)
alter publication supabase_realtime add table orders;
alter publication supabase_realtime add table menu_items;
