SELECT COUNT(*) FROM train
SELECT COUNT(*) FROM store

DESCRIBE train
DESCRIBE store

-- Ngày đóng cửa
SELECT Open, COUNT(*) AS so_dong, SUM(Sales) AS tong_doanh_so
FROM train GROUP BY Open

-- Ngày mở cửa nhưng không bán được
SELECT COUNT(*) FROM train WHERE Open = 1 AND Sales = 0

-- Cửa hàng bị thiếu dữ liệu
SELECT so_ngay, COUNT(*) AS so_cua_hang
FROM (SELECT Store, COUNT(*) AS so_ngay FROM train GROUP BY Store)
GROUP BY so_ngay
ORDER BY so_ngay

SELECT MIN(Date), MAX(Date), COUNT(DISTINCT Store)
FROM train
WHERE Store IN (SELECT Store FROM train GROUP BY Store HAVING COUNT(*) < 800) AND Date BETWEEN '2014-07-01' AND '2014-12-31'

-- Cửa hàng không có thông tin đối thủ
SELECT * FROM store WHERE CompetitionDistance IS NULL

-- Tạo bảng sạch
CREATE TABLE sales AS
SELECT
    t.Store,
    t.Date,
    t.DayOfWeek,
    YEAR(t.Date)  AS Year,
    MONTH(t.Date) AS Month,
    t.Sales,
    t.Customers,
    t.Sales / NULLIF(t.Customers, 0) AS SalesPerCustomer,
    t.Promo,
    t.StateHoliday,
    t.SchoolHoliday,
    s.StoreType,
    s.Assortment,
    s.CompetitionDistance,
    s.Promo2
FROM train t
JOIN store s USING (Store)
WHERE t.Open = 1 AND t.Sales > 0


  
  
  