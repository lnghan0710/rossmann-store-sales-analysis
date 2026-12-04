select * from sales

--Biến động doanh số theo tháng
select year, month, count(distinct store) as so_cua_hang, 
	sum(sales) as tong_doanh_thu, round(avg(sales)) as dttb_ngay
from sales
group by month, year
order by year, month

with nam as (
    select year, avg(Sales) AS dt_tb_nam from sales
    group by year
),
thang12 as (
    select year, avg(Sales) AS dt_tb_t12 from sales
    where month = 12
    group by year
)
select n.year, round(t.dt_tb_t12) as dt_tb_thang12, round(n.dt_tb_nam) as dt_tb_ca_nam, 
	round((t.dt_tb_t12 / n.dt_tb_nam - 1) * 100, 1) as diff_t12
from nam n
join thang12 t on n.year = t.year
order by n.year

--Biến động theo thứ trong tuần
select DayOfWeek, count(distinct store) as so_cuahang, 
	sum(sales) as tong_dt_ngay, round(avg(sales)) as dttb_ngay, 
	round(avg(customers)) as khachtb_ngay, round(sum(sales)/sum(customers),2) as spend_per_cus
from sales
group by dayofweek
order by dayofweek

--Chi tiêu mỗi khách: Cửa hàng mạnh nhờ đông khách hay nhờ khách chi nhiều?
select round(sum(sales)/sum(customers),2) as spend_per_cus,
	round(avg(customers)) as khachtb_ngay,
	round(avg(sales)) as dttb_ngay
from sales

--Hiệu quả khuyến mãi
select dayofweek, promo,count(*)
from sales
group by dayofweek, promo
order by dayofweek, promo

with pe as (
	select promo, avg(sales) as dt, avg(customers) as khach, round(sum(sales)/sum(customers),2) as chitieu
	from sales
	where dayofweek <= 5
	group by promo
)

select round((p1.dt/p0.dt-1)*100,1) as dt_tang, 
	round((p1.khach/p0.khach-1)*100,1) as khach_tang,
	round((p1.chitieu/p0.chitieu-1)*100,1) as chitieu_tang
from pe as p1 cross join pe as p0 where p1.promo=1 and p0.promo=0

with p as (
    select storetype, promo, avg(sales) as dt
    from sales
    where dayofweek <= 5
    group by storetype, promo
)
select storetype,
       round((max(dt) filter (where promo = 1)/max(dt) filter (where promo = 0) - 1) * 100, 1) as tang_doanh_thu_pct
from p
group by StoreType
order by tang_doanh_thu_pct desc

--So sánh loại cửa hàng và mức hàng hóa
select storetype, count(distinct store) as so_cua_hang,
	round(avg(sales)) as dttb_ngay,
	round(sum(sales)/sum(customers),2) as spend_per_cus,
	round(avg(customers)) as khachtb_ngay
from sales
group by storetype
order by storetype

select assortment, count(distinct store) as so_cua_hang,
	round(avg(sales)) as dttb_ngay,
	round(sum(sales)/sum(customers),2) as spend_per_cus,
	round(avg(customers)) as khachtb_ngay
from sales
group by assortment
order by assortment

select storetype, assortment, count(distinct store) as so_cua_hang,
	round(avg(sales)) as dttb_ngay,
	round(sum(sales)/sum(customers),2) as spend_per_cus,
	round(avg(customers)) as khachtb_ngay
from sales
group by storetype, assortment
order by storetype, assortment

--Ảnh hưởng của đối thủ
select count(distinct store) as so_cua_hang,
	round(avg(sales)) as dttb_ngay, round(avg(customers)) as khachtb_ngay,
	round(sum(sales)/sum(customers),2) as spend_per_cus,
	case 
		when competitiondistance < 500 then '1. <500m'
		when competitiondistance > 500 and competitiondistance < 2000 then '2. 500m - 2km'
		when competitiondistance > 2000 and competitiondistance < 5000 then '3. 2km - 5km'
		else '4. > 5km'
	end as kc_doithu
from sales
where competitiondistance is not null
group by kc_doithu
order by kc_doithu

--Xếp hạng cửa hàng
with ct1 as (
	select store, storetype, assortment,
		round(avg(sales)) as dttb_ngay, round(avg(customers)) as khachtb_ngay, 
		round(sum(sales)/sum(customers),2) as spend_per_cus
	from sales
	group by store, storetype, assortment
)

select *, rank() over (order by dttb_ngay desc) as ranking
from ct1
qualify ranking <= 10 or rank() over (order by dttb_ngay asc) <= 10
order by ranking

--Phân nhóm cửa hàng thành 4 góc
with ct2 as (
	select store, storetype, assortment, avg(sales) as dttb_ngay, avg(customers) as khachtb_ngay, sum(sales)/sum(customers) as spend_per_cus
	from sales
	group by store, storetype, assortment
),
ct3 as (
	select median(khachtb_ngay) as mk, median(spend_per_cus) as ms
	from ct2
),
ct4 as (
	select ct2.*, case 
		when khachtb_ngay >= mk and spend_per_cus >= ms then '1. Đông khách - chi nhiều'
		when khachtb_ngay >= mk and spend_per_cus <= ms then '2. Đông khách - chi ít'
		when khachtb_ngay <= mk and spend_per_cus >= ms then '3. Ít khách - chi nhiều'
		else '4. Ít khách - chi ít'
	end as nhom
	from ct2 cross join ct3
)

select nhom, count(distinct store) as so_cua_hang, round(avg(dttb_ngay)) as dttb,
	round(avg(khachtb_ngay)) as khach, round(sum(dttb_ngay)/sum(khachtb_ngay),2) as chitieu
from ct4
group by nhom
order by nhom

select nhom, storetype, count(distinct store) as so_cua_hang
from ct4
group by nhom, storetype 
order by nhom, storetype

select nhom, assortment, count(distinct store) as so_cua_hang
from ct4
group by nhom, assortment 
order by nhom, assortment

--Kiểm tra tương quan
with s as (
    select store, avg(customers) as khach, sum(sales)/sum(customers) as chi_tieu, avg(sales) as dt
    from sales
    group by store
)
select round(corr(dt, khach),2) as tuong_quan_dt_khach,
       round(corr(dt, chi_tieu),2) as tuong_quan_dt_chitieu,
       round(corr(khach, chi_tieu),2) as tuong_quan_khach_chitieu
FROM s