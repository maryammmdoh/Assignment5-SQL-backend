-- 1- Create the required tables for the retail store database based on the tables structure and relationships.
    -- create table Suppliers Table:
        CREATE TABLE suppliers (
            SupplierID INT PRIMARY KEY AUTO_INCREMENT,
            SupplierName TEXT,
            ContactNumber TEXT
        );

    -- Create table Products Table:
        CREATE TABLE products (
            ProductID INT PRIMARY KEY AUTO_INCREMENT,
            ProductName TEXT,
            Price DECIMAL,
            StockQuantity INT,
            SupplierID INT,
            FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
        );

    -- Create table sales Table:
        CREATE TABLE sales (
            SaleID INT PRIMARY KEY AUTO_INCREMENT,
            ProductID INT,
            QuantitySold INT,
            SaleDate DATE,
            FOREIGN KEY (ProductID) REFERENCES products(ProductID)
        );

-- 2- Add a column “Category” to the Products table
    ALTER TABLE products
    ADD COLUMN Category TEXT;

-- 3- Remove the “Category” column from Products.
    ALTER TABLE products
    DROP COLUMN Category;

-- 4- Change “ContactNumber” column in Suppliers to VARCHAR (15).
    ALTER TABLE suppliers
    CHANGE ContactNumber ContactNumber Varchar(15);

-- 5- Add a NOT NULL constraint to ProductName.
    ALTER TABLE products
    MODIFY ProductName TEXT NOT NULL;
    --OR
    ALTER TABLE products
    CHANGE ProductName ProductName TEXT NOT NULL;

-- 6- Perform Basic Inserts
    -- a- Add a supplier with the name 'FreshFoods' and contact number '01001234567'.
        INSERT INTO suppliers (SupplierName, ContactNumber)
        VALUES ('FreshFoods', '01001234567');

    -- b- Insert the following three products, all provided by 'FreshFoods':
    -- i.'Milk' with a price of 15.00 and stock quantity of 50.
    -- ii.'Bread' with a price of 10.00 and stock quantity of 30.
    -- iii.'Eggs' with a price of 20.00 and stock quantity of 40.
        INSERT INTO products (ProductName, Price, StockQuantity, SupplierID)
        VALUES 
        ('Milk', 15.00, 50, (SELECT SupplierID FROM suppliers WHERE SupplierName = 'FreshFoods')),
        ('Bread', 10.00, 30, (SELECT SupplierID FROM suppliers WHERE SupplierName = 'FreshFoods')),
        ('Eggs', 20.00, 40, (SELECT SupplierID FROM suppliers WHERE SupplierName = 'FreshFoods'));

    -- c- Add a record for the sale of 2 units of 'Milk' made on '2025-05-20'.
        INSERT INTO sales (ProductID, QuantitySold, SaleDate)
        VALUES ((SELECT ProductID FROM products WHERE ProductName = 'Milk'), 2, '2025-05-20');

-- 7- Update the price of 'Bread' to 25.00.
    UPDATE products
    SET Price = 25.00
    WHERE ProductName = 'Bread';

-- 8- Delete the product 'Eggs'.
    DELETE FROM products
    WHERE ProductName = 'Eggs';

-- 9- Retrieve the total quantity sold for each product.
    SELECT ProductID, SUM(QuantitySold) 
    AS Total_Sum 
    FROM sales 
    GROUP BY ProductID;

-- 10- Get the product with the highest stock.
    SELECT * 
    FROM products
    ORDER BY StockQuantity DESC
    LIMIT 1;

-- 11- Find suppliers with names starting with 'F'
    SELECT * 
    FROM suppliers
    WHERE SupplierName LIKE 'F%';

-- 12- Show all products that have never been sold
    SELECT * 
    FROM products
    WHERE ProductID NOT IN (SELECT DISTINCT ProductID FROM sales);

    --Also we can make it by left join
        SELECT p.*
        FROM products AS p
        LEFT JOIN sales AS s
        ON p.ProductID = s.ProductID
        WHERE s.ProductID IS NULL;

-- 13- Get all sales along with product name and sale date.
    SELECT p.ProductName , s.SaleDate 
    FROM sales AS s
    INNER JOIN products AS p
    ON p.ProductID = s.ProductID;

-- User Permissions Management Notes:
    /*
    create a user --> CREATE USER 'store_manager'@'localhost' IDENTIFIED BY 'password123'; --> this will create a user named "store_manager" with the password "password123"

    I want to enter the database using this user --> mysql -u store_manager -p; --> this will prompt for the password

    ON *.* = ALL databases, ALL tables
    ON database_name.* = ALL tables in a specific database
    ON database_name.table_name = specific table in a specific database

    To give SELECT, INSERT, and UPDATE permissions to the user "store_manager" on all tables in all databases we can do it by:
    GRANT SELECT, INSERT, UPDATE ON *.* TO 'store_manager'@'localhost'; --> this will give SELECT, INSERT, UPDATE permission globally


    If we want to avoid granting UPDATE permission we can do it by two ways:
    1. REVOKE UPDATE ON *.* FROM 'store_manager'@'localhost'; --> this will remove UPDATE permission from all databases and all tables
    2. GRANT SELECT, INSERT ON *.* TO 'store_manager'@'localhost'; --> this will give only SELECT and INSERT permission globally

    If we want to give DELETE permission only on Sales table we can do it by:
    GRANT DELETE ON sales TO 'store_manager'@'localhost'; --> this will give DELETE permission only on sales table in all databases
    This means that the user "store_manager" can delete records only from the "sales" table, but cannot delete records from any other table in the database.

    FLUSH PRIVILEGES; --> this will apply the changes made to user permissions
    */

-- 14- Create a user “store_manager” and give them SELECT, INSERT, and UPDATE permissions on all tables.
    CREATE USER 'store_manager'@'localhost' IDENTIFIED BY 'password123';    
    GRANT SELECT, INSERT, UPDATE ON *.* TO 'store_manager'@'localhost';
    FLUSH PRIVILEGES;

-- 15- Revoke UPDATE permission from “store_manager”.
    REVOKE UPDATE ON *.* FROM 'store_manager'@'localhost';
    FLUSH PRIVILEGES;

-- 16- Grant DELETE permission to “store_manager” only on the Sales table.
    GRANT DELETE ON sales TO 'store_manager'@'localhost';
    FLUSH PRIVILEGES;
