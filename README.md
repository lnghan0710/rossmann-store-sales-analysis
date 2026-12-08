[English](README_EN.md) | **Tiếng Việt**

# Rossmann Store Sales – Phân tích hiệu quả cửa hàng bằng SQL & Power BI

Phân tích doanh số của **1.115 cửa hàng Rossmann (01/2013 - 07/2015)** để tìm ra yếu tố quyết định doanh thu và đề xuất hành động cho quản lý cửa hàng.

📄 **Bài phân tích đầy đủ:** [Notion](https://speckle-option-f51.notion.site/Rossmann-Store-Sales-Ph-n-t-ch-hi-u-qu-c-a-h-ng-b-ng-SQL-Power-BI-42a2111afe5d80779b48e487d91fd27e)

📊 **Dashboard (PDF):** [powerbi/rossmann_dashboard.pdf](powerbi/rossmann_dashboard.pdf)

**Công cụ:** SQL (DuckDB, DBeaver) · Power BI · DAX

![Dashboard – Tổng quan](image/rossmann_1_tong_quan.png)

## Kết quả chính

- **Lượt khách quyết định doanh thu:** tương quan 0,83, trong khi chi tiêu mỗi khách gần như không tương quan (0,00).
- **Doanh thu có tính mùa vụ:** đỉnh vào tháng 12, cao hơn trung bình năm 22-26%.
- **Khuyến mãi tăng doanh thu 38,8%** nhờ cả lượt khách (+19,8%) lẫn chi tiêu mỗi khách (+15,9%).
- **Cửa hàng loại b** (vốn đã đông khách) chỉ tăng 20% khi có khuyến mãi, bằng khoảng một nửa các loại khác.
- **Mức hàng hóa đầy đủ** cho doanh thu cao hơn mức cơ bản 3-16% ở mọi loại cửa hàng.

## Đề xuất

- Tăng nhân sự và tồn kho từ đầu tháng 11 để đón cao điểm tháng 12.
- Ngày có khuyến mãi: tăng thu ngân và bố trí hàng bán kèm gần quầy.
- Giảm khuyến mãi ở loại b, dồn ngân sách cho loại d (mức tăng cao nhất).
- Thí điểm mở rộng hàng hóa ở các cửa hàng mức cơ bản trước khi áp dụng toàn chuỗi.

## Quy trình

1. **Làm sạch dữ liệu (SQL):** 1.017.209 dòng → 844.338 dòng sau khi loại ngày đóng cửa và ngày mở cửa có doanh thu bằng 0. Phát hiện 180 cửa hàng thiếu dữ liệu nửa cuối 2014, nên dùng doanh thu trung bình mỗi cửa hàng mỗi ngày thay cho tổng doanh thu.
2. **Phân tích (SQL):** 8 câu hỏi kinh doanh: mùa vụ, thứ trong tuần, khuyến mãi, loại cửa hàng, mức hàng hóa, đối thủ, xếp hạng và phân nhóm cửa hàng. Dùng CTE, window function (`RANK`, `NTILE`), `FILTER`, `MEDIAN`, `CORR`.
3. **Mô hình dữ liệu (Power BI):** star schema gồm `fact_sales`, `dim_store` và `DimDate`.
4. **Dashboard (Power BI + DAX):** 3 trang: Tổng quan, Khuyến mãi, Hiệu quả cửa hàng. Các chỉ số được đối chiếu với kết quả SQL.

## Dashboard

| Tổng quan | Khuyến mãi | Hiệu quả cửa hàng |
| --- | --- | --- |
| ![](image/rossmann_1_tong_quan.png) | ![](image/rossmann_2_khuyen_mai.png) | ![](image/rossmann_3_hieu_qua_cua_hang.png) |

## Cấu trúc thư mục

```
rossmann-store-sales-analysis/
├── README.md                   # Bản tiếng Việt
├── README_EN.md                # Bản tiếng Anh
├── sql/
│   ├── 02_load_and_check.sql   # Nạp dữ liệu, kiểm tra chất lượng và làm sạch
│   ├── 03_analysis.sql         # Các câu SQL trả lời câu hỏi kinh doanh
│   └── 04_export.sql           # Xuất bảng fact/dimension cho Power BI
├── powerbi/
│   ├── rossmann_dashboard.pbix
│   └── rossmann_dashboard.pdf
└── image/
    ├── rossmann_1_tong_quan.png
    ├── rossmann_2_khuyen_mai.png
    └── rossmann_3_hieu_qua_cua_hang.png
```

## Chạy lại project

1. Tải `train.csv` và `store.csv` từ cuộc thi [Rossmann Store Sales trên Kaggle](https://www.kaggle.com/c/rossmann-store-sales/data). Dữ liệu không được đưa lên repository này.
2. Tạo kết nối DuckDB trong DBeaver, sửa đường dẫn file trong các script cho đúng với máy của bạn, rồi chạy lần lượt các file trong thư mục `sql/`.
3. Mở `powerbi/rossmann_dashboard.pbix` bằng Power BI Desktop.

## Hạn chế

- Không có dữ liệu chi phí, nên chưa tính được lợi nhuận của khuyến mãi.
- Kết quả là tương quan, cần thí điểm để kiểm chứng nhân quả.
- Loại b chỉ có 17 cửa hàng; chưa phân tích Promo2, ngày lễ và kỳ nghỉ học.
