# Ground truth cho phát hiện sai cấu hình liên tài nguyên

Bộ này đánh giá hệ thống nhận **một file Terraform** và tìm sai cấu hình bằng đồ thị tri thức. Đơn vị chấm là **file đầu vào + địa chỉ resource + ID rule**. Ví dụ, hai hosted zone trong cùng file có thể nhận hai kết quả khác nhau cho cùng một rule.

## Dữ liệu và nhãn

| File | Mục đích |
|---|---|
| [`reviewed.json`](reviewed.json) | Các nhãn đối chiếu thủ công theo mã Terraform và định nghĩa rule đã lưu trong repo. Mỗi nhãn có lý do cụ thể. Dùng tập này làm mốc kiểm thử ban đầu. |
| [`checkov_reference.json`](checkov_reference.json) | Kết quả tham chiếu do Checkov tạo trên corpus. Dùng để đo độ đồng thuận với Checkov và chọn thêm trường hợp để rà soát. |
| [`checkov_upstream_tests.json`](checkov_upstream_tests.json) | Nhãn `PASS` / `FAIL` công bố trong bộ test chính thức của Checkov, ở đúng commit được dùng trong KG. |
| [`../dataset/`](../dataset/) | Mã Terraform đầu vào có sẵn. Case `N` tương ứng với `ground_truth/dataset/N/main.tf`. |

`fail` nghĩa là hệ thống cần báo một finding cho rule và resource đó. `pass` nghĩa là cặp đó không nên bị báo. Các cặp thiếu nhãn, bị skip hoặc có kết quả mâu thuẫn nằm ngoài phạm vi chấm. Một file có cặp `pass` vẫn có thể có sai cấu hình thuộc rule khác.

Tập đọc và đối chiếu thủ công có **20 cặp trên 13 file, bao phủ 8 rule**. Kết quả tham chiếu Checkov có **1.702 cặp trên corpus 458 file**, gồm 574 `pass` và 1.128 `fail`. Trong 56 rule có điều kiện liên kết đã được chọn để chạy, 43 rule trả về ít nhất một nhãn trên corpus này. Danh sách 56 rule nằm trong `rule_inventory` của file tham chiếu.

Ví dụ, case `291` có bucket và resource versioning liên kết đúng địa chỉ. `versioning_configuration.status` là `Disabled`, nên cặp `aws_s3_bucket.example` và `CKV_AWS_21` có nhãn `fail`. Case `290` có cùng tên resource và trạng thái `Enabled`, nên cặp tương ứng có nhãn `pass`. Hai case kiểm tra được cả việc lần đúng liên kết lẫn đọc thuộc tính của resource đích.

**Một điểm khác biệt giữa nhãn thủ công và kết quả chạy Checkov.** Với [case 121](../dataset/121/main.tf#L23), trường `bucket` của cấu hình logging trỏ đến bucket nguồn `aws_s3_bucket.example`, còn `target_bucket` trỏ đến `aws_s3_bucket.log_bucket` để nhận log. Checkov trả `pass` cho cả hai bucket theo `CKV_AWS_18`. Tập nhãn đọc thủ công ghi `fail` cho bucket nhận log vì file không xác định cấu hình logging riêng cho bucket đó. Kết quả này giúp kiểm tra hệ thống có phân biệt **bucket được bật logging** với **bucket nhận log** hay không.

## Cách dùng khi nghiên cứu

1. Đưa **chỉ file `main.tf`** của mỗi case vào hệ thống phát hiện. Bước này giữ cố định đầu vào giữa các phương pháp. Với Terraform, tên loại resource trong KG và địa chỉ instance trong file là hai thông tin khác nhau, ví dụ `aws_s3_bucket` và `aws_s3_bucket.example`.
2. Lưu các finding thành một mảng JSON. Mỗi phần tử có `case` (chuỗi), `rule_id` và `resource`. Ví dụ:

   ```json
   [
     {"case": "291", "rule_id": "CKV_AWS_21", "resource": "aws_s3_bucket.example"}
   ]
   ```

3. Sau khi chạy hết các case đã chọn, chấm từ thư mục gốc repo:

   ```powershell
   python scripts/score_cross_resource_findings.py findings.json
   ```

   Script mặc định dùng `reviewed.json` và in báo cáo tiếng Việt. Báo cáo giải thích số phát hiện đúng, số cấu hình đạt, báo nhầm và bỏ sót. Các trường hợp báo nhầm hoặc bỏ sót có ID bài, rule, resource và lý do từ bộ nhãn nếu có. Báo cáo chưa có nhãn được đếm riêng, không tính vào tỷ lệ.

   Dùng `--format json` để lấy dữ liệu có cấu trúc, gồm cả danh sách báo cáo chưa có nhãn. Dùng `--ground-truth ground_truth/checkov_cross_resource/checkov_reference.json` để đối chiếu riêng với Checkov. Nếu chỉ chạy một phần corpus, dùng `--ground-truth` với một tập nhãn được lọc theo đúng case đã chạy.

Nên giữ nhãn và file Terraform tham chiếu ngoài ngữ cảnh truy xuất của LLM. Khi so sánh hai hệ thống, dùng cùng file đầu vào và cùng tập nhãn. Các nhãn từ Checkov là thước đo độ đồng thuận với Checkov, vì tri thức trong KG và bộ tham chiếu cùng xuất phát từ một nguồn policy.

## Tạo lại kết quả tham chiếu

Tạo môi trường Python riêng và cài Checkov từ [commit đã lưu trong manifest](https://github.com/bridgecrewio/checkov/tree/375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf). Sau đó chạy từ thư mục gốc repo:

```powershell
python scripts/build_cross_resource_reference.py --checkov-revision 375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf
```

Script chọn các rule có điều kiện `connection` trong cây điều kiện của KG, rồi quét tĩnh từng file riêng biệt. Nó ghi SHA-256 của file cùng các cặp mà Checkov thật sự trả về kết quả. Một rule có trong danh mục nhưng vắng trong kết quả có thể chưa gặp resource phù hợp trong corpus. Các rule Python chưa có cây điều kiện trong KG nằm ngoài phạm vi chọn này. Có thể kiểm tra một vài case bằng `--case 0 --case 291 --output partial.json`.

## Nhãn từ bộ test chính thức của Checkov

File `checkov_upstream_tests.json` có **1.081 nhãn trong 299 ca kiểm thử**, bao phủ **228 rule** trong danh mục AWS Terraform của KG. Tập này bao gồm **đủ 56 rule** có điều kiện `connection` được biểu diễn trong KG. Script nhập đọc `expected.yaml` của các graph policy và các khẳng định `PASS` / `FAIL` có thể trích xuất tĩnh từ unit test Python. Các mục `skip`, `ignore` và kết quả mâu thuẫn giữa các nhánh cùng ca không được tính làm nhãn. [Hướng dẫn kiểm thử YAML của Checkov](https://www.checkov.io/6.Contribution/Contribute%20YAML-based%20Policies.html) · [Hướng dẫn kiểm thử Python của Checkov](https://www.checkov.io/6.Contribution/Contribute%20Python-Based%20Policies.html)

Mỗi ca có `case` bắt đầu bằng `upstream:`, `test_url` để xem nguồn, `test_sha256` để đối chiếu nội dung nguồn, `selector` để tìm đúng phương thức khi một file chứa nhiều test và `checks` để chấm. `input_paths` liệt kê đường dẫn fixture **trong repo Checkov** khi xác định được. Với ca dùng Terraform viết trực tiếp trong unit test, dùng `test_url` và `selector` để đối chiếu. Một ca có thể dùng nhiều file Terraform làm một module, nên chỉ chọn các ca có đúng một đầu vào khi so sánh với thí nghiệm một file.

Mục `coverage` liệt kê đủ 456 ID. `has_connection` đánh dấu các rule liên tài nguyên theo cây điều kiện hiện có. Trong nhóm chưa trích được nhãn, 212 rule có file test ứng viên nhưng chưa khớp mẫu trích xuất và 16 rule chưa khớp được file test. Hai trạng thái này diễn tả độ bao phủ của trình nhập.

Để tái tạo file nhãn, cài `PyYAML`, tải [ZIP nguồn Checkov đã chốt](https://github.com/bridgecrewio/checkov/archive/375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf.zip), rồi chạy:

```powershell
python scripts/import_checkov_test_labels.py path/to/checkov.zip
```

Để chấm kết quả từ các ca chính thức, dùng ID `upstream:...` tương ứng và chọn file nhãn này. Nếu chỉ chạy một phần, lọc bộ nhãn theo các ca đã chạy trước khi chấm.

```powershell
python scripts/score_cross_resource_findings.py upstream_findings.json --ground-truth ground_truth/checkov_cross_resource/checkov_upstream_tests.json
```
