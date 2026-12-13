# Từ rule Checkov đến Knowledge Graph Terraform trong Neo4j

Hướng dẫn này đi từ **456 rule Checkov cho Terraform AWS** đến nhánh bảo mật trong Neo4j. Hai ví dụ xuyên suốt là `CKV_AWS_16` kiểm tra mã hóa RDS và `CKV2_AWS_6` kiểm tra Public Access Block của S3. Chúng minh họa điều kiện trên một tham số và điều kiện kết hợp giữa nhiều resource.

## 1. Hiểu KG gốc trước khi thêm rule

Trong Neo4j, **node** là một đối tượng như loại resource `aws_db_instance` hoặc tham số `storage_encrypted`. **Cạnh** biểu diễn quan hệ giữa hai node. Ví dụ, cạnh `HAS_ARGUMENT` cho biết một tham số thuộc về resource nào. Node `Resource` trong repo mô tả **loại** resource. Một DB instance hoặc bucket cụ thể chỉ xuất hiện trong cấu hình hay plan Terraform của lần triển khai tương ứng.

Repo thu thập và phân tích tài liệu Terraform trong `data/tf_docs/`. [Notebook chuẩn hóa schema](../notebooks_kg_construction/kg_json_construction.ipynb) dùng dữ liệu tài liệu và schema để tạo `notebooks_kg_construction/output_schemas/`. [Notebook dựng KG](../notebooks_kg_construction/build_knowledge_graph.ipynb) đọc thư mục này để tạo các node như `Resource`, `Argument`, `Block`, `Attribute` và `Example`. [Notebook tham chiếu](../notebooks_kg_construction/relations_reference.ipynb) bổ sung quan hệ `REFERENCES` giữa các trường dựa trên các bản ghi trong `reference_relations/`.

Luồng Checkov giữ cùng cách tổ chức dữ liệu. File nguồn được giữ riêng, bản đã chuẩn hóa được lưu dưới dạng JSON, rồi trình nhập nối dữ liệu mới vào các node Terraform đã dựng.

```mermaid
flowchart LR
    T[Tài liệu và schema Terraform] --> TS[output_schemas]
    TS --> TG[KG Terraform gốc]
    C[Policy YAML và Python của Checkov] --> CJ[rules.json]
    TG --> N[Neo4j có nhánh bảo mật]
    CJ --> N
```

## 2. Nạp file gốc vào data source

[Policy Index](https://www.checkov.io/5.Policy%20Index/terraform.html) giúp tìm rule theo ID và dẫn tới file nguồn. Điều kiện nằm trong định nghĩa YAML hoặc Python. Ví dụ, tiêu đề của rule S3 chỉ nói bucket cần Public Access Block, còn định nghĩa YAML cho biết chính xác hai cờ nào được kiểm tra.

- [`data/checkov/raw/`](../data/checkov/raw/) chứa `aws_terraform_policies.zip` với 456 file policy gốc, lớp Python dùng để đối chiếu các kiểm tra giá trị, hai file mẫu ban đầu và giấy phép Apache 2.0.
- [`data/checkov/manifest.json`](../data/checkov/manifest.json) ghi commit nguồn, đường dẫn gốc, SHA-256 của từng file và các đích xuất hiện trong chỉ mục. Các đích được phân biệt theo loại `resource`, `data` và `provider`. Một rule có thể áp dụng cho nhiều đích, nhưng chỉ xuất hiện một lần theo ID.
- Các file được lấy từ [commit Checkov 375ed1dc](https://github.com/bridgecrewio/checkov/tree/375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf). SHA-256 giúp xác định đúng nội dung nguồn khi chạy lại hoặc khi bổ sung một phiên bản khác.

Để tái tạo snapshot, lưu HTML của chỉ mục, cài `beautifulsoup4` và chuẩn bị thư mục nguồn Checkov tại commit ghi trong manifest. Chạy `python scripts/snapshot_checkov_aws.py <index.html> <thu-muc-nguon-checkov>`. Script lấy danh sách ID và đường dẫn từ bảng, gom các đích theo ID rồi đóng gói đúng các file nguồn và cập nhật hash. Tập đầu vào đã có sẵn trong repo, nên khi chỉ cần dựng lại KG, bắt đầu từ bước 3.

## 3. Chuẩn hóa và kiểm tra tên resource, argument

Mở PowerShell ở thư mục gốc của repo. Cài hai thư viện cần cho bước Checkov. Cả hai cũng nằm trong `requirements.txt`.

```powershell
python -m pip install "PyYAML>=6.0" "neo4j>=5.28.1"
python scripts/import_checkov.py prepare
```

Lệnh `prepare` kiểm tra hash và sinh [`data/checkov/rules.json`](../data/checkov/rules.json). Mỗi phần tử lưu ID, mô tả, phạm vi trong chỉ mục, nguồn và mức độ chuẩn hóa. Với YAML, script giữ cây logic và điều kiện gốc. Với rule Python kiểm tra một giá trị literal đã nhận diện, script biểu diễn đường dẫn trường và giá trị mong đợi. Rule RDS vẫn dùng điều kiện đã được đối chiếu trong manifest. Các rule Python khác giữ mã triển khai gốc trong thuộc tính `implementation`; trường `extraction = python_source` cho biết rule cần được đọc qua mã gốc hoặc thực thi bằng Checkov.

Trước khi ghi `rules.json`, script đối chiếu loại resource và đường dẫn argument với `output_schemas/`. Ví dụ, `storage_encrypted` khớp với argument của `aws_db_instance`. Chỉ mục Checkov bao phủ nhiều loại tài nguyên hơn schema của repo. Khi không có kết quả khớp chính xác, script giữ đích gốc để nhập vào một node `CheckovTarget`. Bước này giúp tra được toàn bộ rule mà vẫn phân biệt phần đã nối với schema Terraform.

## 4. Dựng KG Terraform gốc nếu cần

<a id="chay-neo4j-bang-docker-compose"></a>

### Chạy Neo4j bằng Docker Compose

Mở Docker Desktop. Từ thư mục gốc của repo, chạy lệnh sau nếu bạn chưa có file `.env`. Nếu file đã tồn tại, mở file đó và thêm các biến tương ứng từ `.env.example`.

```cmd
copy .env.example .env
```

Mở `.env`, đặt `NEO4J_PASSWORD` ít nhất 8 ký tự, rồi chạy:

```cmd
docker compose up -d --wait
docker compose ps
```

Mặc định, Docker dùng [Neo4j Browser ở cổng 17474](http://localhost:17474/browser/) và URI `bolt://localhost:17687`, tài khoản `neo4j`, database `neo4j`. Hai cổng này cho phép Docker chạy song song với Neo4j Windows trên `7474` và `7687`. Nếu đổi cổng trong `.env`, dùng cổng mới trong Browser, notebook và script.

Docker Compose tự tạo volume `neo4j_data` cho thư mục `/data` trong container. Volume mới chứa database trống. Thực hiện các bước nạp KG bên dưới để đưa dữ liệu Terraform và Checkov vào database đó. Nếu muốn chuyển nguyên database Windows, dùng quy trình [Neo4j dump/load](https://neo4j.com/docs/operations-manual/current/backup-restore/offline-backup/).

- `docker compose stop` dừng container và giữ dữ liệu. Chạy lại `docker compose up -d --wait` để bật.
- `docker compose down` xóa container và giữ volume. Tùy chọn `-v` của lệnh này sẽ xóa cả volume và dữ liệu KG.
- `docker compose logs -f neo4j` xem log khởi động. Mật khẩu trong `.env` được dùng để khởi tạo volume mới. Với volume đã có database, đổi mật khẩu trong Neo4j rồi cập nhật `.env` cho khớp.

### Nạp schema Terraform

1. Chọn database dùng cho dự án. Nếu dùng bản Docker ở trên, đặt URI là `bolt://localhost:17687`. Nếu dùng bản Windows với cấu hình mặc định, dùng `bolt://localhost:7687` và mở Browser tại `http://localhost:7474/browser/`.
2. Nếu database đã có KG Terraform, chuyển thẳng tới bước 5. Nếu dùng database trống, mở `notebooks_kg_construction/build_knowledge_graph.ipynb` trong Jupyter hoặc VS Code. Đặt thư mục làm việc của kernel là `notebooks_kg_construction/` để đường dẫn tương đối `output_schemas` trỏ đúng dữ liệu.
3. Trong phần kết nối của notebook, dùng thông tin của Neo4j đang chạy. Notebook dùng database mặc định của tài khoản. Với quy trình này, hãy dùng cùng database mặc định khi chạy bước 5. Chạy các cell khởi tạo lớp và nhập `output_schemas`. Trả lời `n` khi notebook hỏi xóa database. Lệnh nhập gốc dùng `CREATE`, vì vậy chỉ chạy bước dựng toàn bộ schema một lần trên database trống.
4. Nếu cần thêm các cạnh `REFERENCES` cho GR-Ref, repo có notebook riêng để nhập các bản ghi trong `reference_relations/`. Nhánh Checkov chỉ cần các node và cạnh schema từ bước 3. Trong Neo4j Browser, có thể kiểm tra phần cơ sở bằng truy vấn sau.

```cypher
MATCH (r:Resource)
RETURN count(r) AS resource_types;
```

## 5. Nạp nhánh Checkov vào Neo4j

Quay lại thư mục gốc repo. Dùng đúng URI, tài khoản và database của KG Terraform. Script sẽ hỏi mật khẩu nếu biến môi trường `NEO4J_PASSWORD` chưa có.

```powershell
python scripts/import_checkov.py import --uri bolt://localhost:17687 --user neo4j --database neo4j
```

Lệnh trên dùng cổng Bolt mặc định của Compose. Với bản Windows, thay `17687` bằng `7687`.

Trình nhập đọc `rules.json` và tìm các node đích trong Neo4j. Nó nối đến `Resource` hoặc `Argument` khi có đúng một kết quả khớp. Đích chưa có trong schema hoặc database được lưu dưới label `CheckovTarget`. Nếu có nhiều node Terraform khớp cùng một đích, script dừng để bạn xử lý dữ liệu trùng trước.

Sau khi kiểm tra, script tạo hai loại node và các cạnh sau.

| Node hoặc cạnh | Ý nghĩa |
|---|---|
| `SecurityRule` | ID Checkov, tên, phiên bản, URL nguồn và mức độ chuẩn hóa. Rule Python phức tạp có thêm thuộc tính `implementation`. |
| `INDEXED_FOR` | Đích được liệt kê cho rule trong chỉ mục Terraform. Đây là cạnh chung để tra tất cả rule. Một số rule liên kết nhiều loại resource, nên danh sách có thể gồm cả resource tham gia vào điều kiện. |
| `APPLIES_TO` | Resource đích đã được xác nhận cho hai rule mẫu ban đầu. |
| `HAS_CONDITION` | Nối rule tới cây điều kiện hoặc nối một nhóm điều kiện tới các điều kiện con. |
| `SecurityCondition` | Một nhóm logic hoặc một phép kiểm tra. `name` là nhãn ngắn, còn `description` giải thích điều kiện bằng tiếng Anh. Các trường như `operator`, `expected_json` và `expression_json` lưu chi tiết kỹ thuật. |
| `ON_RESOURCE` và `TO_RESOURCE` | Resource nằm trong phạm vi điều kiện và resource ở đầu kia của phép kiểm tra liên kết. |
| `CHECKS` | Tham số Terraform cụ thể được kiểm tra. |
| `CheckovTarget` | Tên loại resource, data source, provider hoặc trường trong policy chưa ánh xạ được vào schema. |

Các khóa duy nhất và lệnh `MERGE` cho phép nhập lại cùng snapshot mà không tạo thêm node hoặc cạnh trùng. Snapshot này có **456 node `SecurityRule`** và **609 node `SecurityCondition`**. Trong phần mẫu, RDS có một điều kiện. S3 có một nhóm `AND` và bốn điều kiện con.

## 6. Xem nhánh bảo mật trong Neo4j Browser

Mở Browser của bản Neo4j đang dùng tại `http://localhost:17474/browser/` (Docker) hoặc `http://localhost:7474/browser/` (Windows). Kết nối đến Bolt và chọn đúng database đã nhập. Dán truy vấn rồi chọn chế độ **Graph** để xem các node và cạnh. Bấm một node để đọc thuộc tính. Chế độ **Table** phù hợp để xem ID và giá trị một cách chính xác.

Bấm một node `SecurityCondition` để đọc `description`. Để hiện tên ngắn ngay trên đồ thị, chọn label `SecurityCondition` trong phần tổng quan kết quả và đặt **Caption** thành `name`. Nếu KG đã nạp từ phiên bản cũ, chạy lại lệnh ở bước 5 để cập nhật các thuộc tính này.

Bấm một cạnh trong nhánh Checkov để đọc giải thích tiếng Anh ở trường `description` trong **Relationship details**. Ví dụ, cạnh `ON_RESOURCE` của điều kiện kiểm tra liên kết S3 mô tả hướng bắt đầu: “Start the connection check from aws_s3_bucket.” Cả sáu loại cạnh Checkov đều có thuộc tính này sau khi nhập.

### Xem KG gốc quanh RDS

```cypher
MATCH p = (:Resource {name: 'aws_db_instance'})
          -[:HAS_ARGUMENT]->(:Argument {name: 'storage_encrypted'})
RETURN p;
```

Đường dẫn này cho biết `storage_encrypted` tồn tại và thuộc RDS. Trong schema của repo, thuộc tính `required` có giá trị `false`, tức đây là tham số tùy chọn theo Terraform.

### Xem hai nhánh mẫu RDS và S3

```cypher
MATCH (rule:SecurityRule {source: 'checkov'})
WHERE rule.id IN ['CKV_AWS_16', 'CKV2_AWS_6']
  AND rule.revision = '375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf'
MATCH policy = (rule)-[:APPLIES_TO]->(:Resource)
MATCH tree = (rule)-[:HAS_CONDITION*1..]->(condition:SecurityCondition)
OPTIONAL MATCH detail = (condition)-[:CHECKS|ON_RESOURCE|TO_RESOURCE]->()
RETURN policy, tree, detail;
```

Bạn có thể tìm nhánh từ resource bằng cách lần ngược cạnh `APPLIES_TO` tới `SecurityRule`, rồi đi theo `HAS_CONDITION` để đọc logic.

- **RDS** có nhánh `aws_db_instance ← APPLIES_TO ← CKV_AWS_16 → HAS_CONDITION → condition → CHECKS → storage_encrypted`. Điều kiện có `operator = equals` và `expected_json = true` ở dạng văn bản JSON. KG gốc cung cấp trường cấu hình, còn nhánh rule ghi rõ giá trị để đạt chính sách mã hóa. [Rule RDS gốc](https://github.com/bridgecrewio/checkov/blob/375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf/checkov/terraform/checks/resource/aws/RDSEncryption.py)
- **S3** có nhánh `aws_s3_bucket ← APPLIES_TO ← CKV2_AWS_6 → HAS_CONDITION → AND`. Dưới nhóm `AND`, bộ lọc xác định phạm vi là bucket, điều kiện `connection` nối sang `aws_s3_bucket_public_access_block`, và hai điều kiện `attribute` yêu cầu `block_public_acls` cùng `block_public_policy` bằng `true`. KG gốc mô tả các loại resource, trường và ví dụ. Nhánh mới cho biết những điều kiện nào phải thỏa **cùng nhau** để đạt rule. [Rule S3 gốc](https://github.com/bridgecrewio/checkov/blob/375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf/checkov/terraform/checks/graph_checks/aws/S3BucketHasPublicAccessBlock.yaml)

### Kiểm tra số lượng và đọc giá trị ở dạng bảng

```cypher
MATCH (r:SecurityRule {source: 'checkov'})
WHERE r.revision = '375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf'
  AND r.id IN ['CKV_AWS_16', 'CKV2_AWS_6']
MATCH (r)-[:HAS_CONDITION*1..]->(c:SecurityCondition)
RETURN r.id AS rule, count(DISTINCT c) AS conditions
ORDER BY rule;
```

Kết quả dự kiến là `CKV2_AWS_6 = 5` và `CKV_AWS_16 = 1`. Có thể chạy lại lệnh import rồi đối chiếu số lượng để kiểm tra tính lặp lại.

### Đếm toàn bộ rule và tìm theo resource

```cypher
MATCH (r:SecurityRule {source: 'checkov'})
WHERE r.revision = '375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf'
RETURN r.extraction AS method, count(r) AS rules
ORDER BY method;
```

Kết quả gồm 80 rule YAML, 87 rule Python được trích điều kiện theo mẫu literal, 1 rule Python đã đối chiếu thủ công và 288 rule có mã Python cần Checkov đánh giá.

```cypher
MATCH p = (r:SecurityRule {source: 'checkov'})-[:INDEXED_FOR]->(target {name: 'aws_s3_bucket'})
WHERE r.revision = '375ed1dc5ea2cf679e6fa60fd4777d62d18ca1cf'
RETURN p;
```

Để đọc một rule Python phức tạp, đổi chế độ sang **Table**, dùng truy vấn theo `r.id` và trả về `r.implementation` cùng `r.source_url`. Khi cần kiểm tra một cấu hình cụ thể, dùng chính Checkov để giữ đầy đủ ngữ nghĩa của rule.

Nhánh này cung cấp tri thức bảo mật ở cấp **loại resource và tham số**. Để kiểm tra một file Terraform cụ thể, dùng Checkov làm bộ đánh giá. Để LLM sử dụng các rule khi sinh mã, bước tích hợp tiếp theo là cho Graph RAG truy vấn `SecurityRule` theo các resource đã nhận diện.
