--Lab ในชั้นเรียนวันที่ 13 สิงหาคม 2569
--1. ต้องการข้อมูล รหัสใบชื้อ ยอดเงินรวมที่หักส่วนลด จากแต่ละใบสั่งซื้อ ทั้งหมด เรียงลำดับตามยอดเงิน จากมากไปน้อย
SELECT OrderID ,format (SUM(UnitPrice * Quantity * (1 - Discount)), 'n2') TotalCash
FROM [Order Details]
GROUP BY OrderID
ORDER BY SUM(UnitPrice * Quantity * (1 - Discount)) DESC


--2. ต้องการชื่อประเทศ ของผู้แทนจำหน่าย (suppliers) และผู้แทนจำหน่ายในแต่ละประเทศ
--แสดงมาเฉพาะรายการที่มีผู้แทนจำหน่ายมีมากกว่า 1 ราย
SELECT Country ,COUNT(*) TotalSuppliers
FROM Suppliers
GROUP BY Country
HAVING COUNT(*) > 1


--3. รหัสสินค้า จำนวนรวมทั้งหมดที่ขายได้ ราคาสูงสุดที่ขายได้ ราคาต่ำสุดที่ขายได้
--แสดงเฉพาะสินค้าที่ขายได้รวมมากว่า 1500 ชิ้น
SELECT ProductID , SUM(Quantity) totalQuantity
FROM [Order Details]
WHERE Discount >0
GROUP BY ProductID
HAVING SUM(Quantity) > 500
order by ProductID


--การ Query ข้อมูล จากหลายตาราง (Join Table)
Select * from Products
Select * from Categories

--Inner Join
Select *
from Products inner join Categories
			on products.CategoryID = Categories.CategoryID
--ต้องการรหัสหมวดหมู่สินค้า ชื่อหมวดหมู่สินค้า รหัสสินค้า ชื่อสินค้า ราคา
--โดยเรียงลำดับตามหมวดหมู่สินค้า และราคาสูงไปต่ำ
select products.CategoryID, CategoryName, productID, ProductName, UnitPrice
from Products inner join Categories
			on PRODUCTS.CategoryID = Categories.CategoryID
	order by CategoryID Asc , UnitPrice desc

select P.CategoryID, CategoryName, productID, ProductName, UnitPrice
from Products  p inner join Categories c
			on p.CategoryID = C.CategoryID
	order by CategoryID Asc , UnitPrice desc

--ต้องการชื่อผู้รับชอบการสั้งซื่อแต่ละรายการ
select * from orders
select * from Employees

--ต้องการรหัสใบสั่งซื้อ วันที่สั่งซื้อ วันที่รับสินค้า ปรเทศปลายทาง ชื่อพนังงานที่รับผิดชอบ
select o.OrderID,format ( o.OrderDate , 'd', 'en-gb') ,
				format ( o.ShippedDate , 'd', 'en-gb') , o.ShipCountry,
		e.FirstName + space (2) + e.LastName
from orders o join Employees e on o.EmployeeID = e.EmployeeID

--ต้องการรหัสหมวดหมู่สินค้า ชื่อหมวดหมู่สินค้า รหัสสินค้า ชื่อสินค้า ราคา ประเทศที่มา
--โดยเรียงลำดับตามหมวดหมู่สินค้า และราคาสูงไปต่ำ และสินค้ามาจากประเทศ USA, Mexico, Canada
select  c.categoryID, c.categoryName, p.productID, p.productName, p.Unitprice, s.country 
from products p inner join categories c
	on p.categoryID = c.categoryID
	inner join Suppliers s on p.SupplierID = s.SupplierID
where s.Country in ('USA', 'Japen', 'Canada')
order by s.Country



--แบบฝึกหัดการ join ตาราง
--1.ต้อการรหัสขนส่ง ชื่อบริษัทขนส่ง จำนวนใบสั่งซื้อที่เกี่ยวข้อง ยอดรวมค่าขนส่ง
SELECT s.ShipperID,s.CompanyName,
    COUNT(o.OrderID),SUM(o.Freight)
FROM Shippers s inner join Orders o
    ON s.ShipperID = o.ShipVia
GROUP BY s.ShipperID,s.CompanyName

--2. รหัสใบสั่งซื้อ วันที่สั่งซื้อ ชื่อบริษัทลูกค้า ให้แสดงเฉพาะลูกค้าที่อยู่ในประเทศ USA
SELECT o.OrderID, o.OrderDate , c.CompanyName 
FROM Orders o JOIN Customers c
    ON o.CustomerID = c.CustomerID
WHERE c.Country = 'USA'

--3. รหัสพนังงาน ชื่อนามสกุล จำนวนใบสั่งซื้อที่เกี่ยวข้อง
select e.EmployeeID, FirstName + SPACE(2) + LastName employeeName,
		count (*) Totalorders
from Employees e join Orders o on e.EmployeeID = o.EmployeeID
group by e.EmployeeID, FirstName + SPACE(2) + LastName 


--4. รหัสใบสั่งซื้อ วันที่ส่งซื้อ ชื่อพนังงาน ชื่อบริษัทลูกค้า ชื่อบริษัทขนส่ง
--ยอดรวมในใบสั่งซื้อ เฉพาะรายการที่ขายในปี 1997 เรียงตามลำดับ ยอดเงินจากมากไปน้อย
select o.OrderID, FORMAT (o.OrderDate,'d', 'en-gb') , FirstName EmployeeName,
		c.CompanyName customerCompany, s.CompanyName shipperCompany,
		sum (od.unitprice * od.quantity * (1-Discount))
from Orders o join Employees e on o.EmployeeID = e.EmployeeID
			  join Customers c on o.CustomerID = c.CustomerID
			  join [Order Details] od on o.OrderID = od.OrderID
			  join Shippers s on o.ShipVia = s.ShipperID
where YEAR(OrderDate) = 1997
group by o.OrderID, FORMAT (o.OrderDate ,'d', 'en-gb'),FirstName, c.CompanyName, s.CompanyName

--ต้งการ รหัสสินค้า ชื่อสินค้า จำนวนที่ขายได้ เฉพาะสินค้าที่ขายดีที่สุด 5 อันดับแรก ในปี 1997
SELECT TOP 5 p.ProductID,p.ProductName,SUM(od.Quantity) จำนวนที่ขายสินค้า
FROM Products p JOIN [Order Details] od ON p.ProductID = od.ProductID
				JOIN Orders o ON od.OrderID = o.OrderID
WHERE YEAR(o.OrderDate) = 1997
GROUP BY p.ProductID, p.ProductName
ORDER BY 3 DESC


--ต้องการ ชื่อบริษัทลูกค้า และประเทศลูกค้า ที่ซื้อสินค้าที่มาจากบริษัทชื่อ Exotic Liquid
Select c.CompanyName , c.Country
From Customers c join Orders o on c.CustomerID = o.CustomerID
                 join [Order Details] od on o.OrderID = od.OrderID
                 join Products p on od.ProductID = p.ProductID
                 join Suppliers s on p.SupplierID = s.SupplierID

Where s.CompanyName = ('Exotic Liquids') 
--ชื่อบริษัทลูกค้าที่ซื้อสินค้าหมวดหมู่ seafood
Select c.CompanyName 
From Customers c join Orders o on c.customerID = o.CustomerID
                 join [Order Details] od on o.OrderID = od.OrderID
                 join Products p on od.ProductID = p.ProductID
                 join Categories Cate on p.CategoryID = Cate.CategoryID
Where cate.CategoryName = 'Sea Food'





--sup query (query ซ้อนกัน)
--ชื่อพนังงานที่มีตำแหน่งเดียวกับ Nancy 
select FirstName
from Employees
where Title = (select Title from Employees where FirstName = 'nancy')

--ชื่อพนังงานที่อายุน้อยกว่า robert
select firstname
from Employees
where BirthDate > (select BirthDate from Employees where FirstName = 'robert') 

--รหัสสินค้า ชื่อสินค้า ที่มีราคาสูงกว่าค่าเฉลี่ยทั้งหมดของราคาสินค้า(ค่าเฉลี่ยราคาของสินค้าคืออะไร)
select productID, productName, unitprice
from Products
where UnitPrice > (select Avg(UnitPrice) from Products) --ราคาเฉลี่ยของสินค้าทั้งหมด

--ชื่อ นามสกุล พนักงานที่อายุมากที่สุด
select firstname
from Employees
where BirthDate = (select Min(BirthDate) from Employees)

--ชื่อนามสกุล พนักงานที่เข้าทำงานหลังสุด
select firstname
from Employees
where HireDate = (select Max(HireDate) from Employees)


