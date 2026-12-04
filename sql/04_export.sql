-- Bảng fact: mỗi dòng = 1 cửa hàng × 1 ngày (chỉ ngày mở cửa)
copy (
    select store, date, dayOfWeek, sales, customers, promo, stateholiday, schoolholiday
    from sales
) to 'D:/Portfolio DA Project/Rossmann/fact_sales.csv' (header);

-- Bảng dimension: mỗi dòng = 1 cửa hàng
copy (
    select store, storetype, assortment, promo2, cast(competitiondistance as integer) as competitiondistance,
    	case
    		when competitiondistance is null then '5. Không rõ'
    		when competitiondistance < 500 then '1. < 500m'
    		when competitiondistance < 2000 then '2. 500m – 2km'
    		when competitiondistance < 5000 then '3. 2 – 5km'
    		else '4. > 5km'
    	end competitiongroup
    from store
) to 'D:/Portfolio DA Project/Rossmann/dim_store.csv' (header);