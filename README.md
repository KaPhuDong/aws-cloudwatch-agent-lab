# AWS CloudWatch Agent Lab

Lab này tự động tạo EC2 Ubuntu 24.04, gắn IAM Role có policy `CloudWatchAgentServerPolicy`, cài đặt CloudWatch Agent và thu thập custom metrics RAM/disk.

## Files

- `main.tf`: Tạo EC2, IAM Role, Instance Profile, Security Group và User Data cài CloudWatch Agent.
- `variables.tf`: Biến cấu hình region, instance type, prefix và SSH CIDR.
- `outputs.tf`: Xuất public IP của EC2.
- `amazon-cloudwatch-agent.json`: Cấu hình metric `mem_used_percent` và `disk_used_percent`.

## Deploy

Cần cài Terraform CLI và cấu hình AWS credentials trước, ví dụ bằng `aws configure`.

Không cần tạo EC2 Key Pair thủ công trên AWS Console. Terraform sẽ tự tạo private key `.pem` ở local, upload public key lên AWS Key Pair, rồi gắn key đó vào EC2.

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

Mặc định lab dùng region Singapore `ap-southeast-1`. Nên giới hạn SSH về IP của bạn:

```bash
terraform apply -auto-approve -var="ssh_cidr=YOUR_PUBLIC_IP/32"
```

Sau khi apply thành công, Terraform sẽ tạo file private key:

```text
./xbrain-lab-key.pem
```

## Verify

Sau khi EC2 khởi tạo xong vài phút, vào CloudWatch:

1. Metrics
2. All metrics
3. CWAgent
4. Tìm metrics `mem_used_percent` và `disk_used_percent` theo `InstanceId`

Nếu cần SSH vào máy, dùng public IP từ output `instance_public_ip`.

Ví dụ:

```bash
ssh -i ./xbrain-lab-key.pem ubuntu@PUBLIC_IP
```

Trong lệnh trên:

- `./xbrain-lab-key.pem` là private key do Terraform tự tạo ở local.
- `PUBLIC_IP` là IP public lấy từ output `instance_public_ip`.
- `path/to/your-key.pem` chỉ là ví dụ placeholder, không phải đường dẫn thật.
- Nếu chạy trên Git Bash/Linux/macOS và SSH báo key permission quá mở, chạy: `chmod 400 ./xbrain-lab-key.pem`.

## Evidence

Phần này dùng để lưu bằng chứng khi nộp lab. Hiện tại đã tạo source code và format Terraform thành công; các ảnh AWS cần chụp thêm sau khi chạy deploy.

### Đã thực hiện trong local

- Đã tạo file `amazon-cloudwatch-agent.json` cấu hình custom metrics:
  - `mem.used_percent`
  - `disk.used_percent`
  - dimension `InstanceId`

![File cấu hình CloudWatch Agent](docs/images/01-cloudwatch-agent-config.png)

- Đã tạo Terraform code:
  - EC2 Ubuntu 24.04
  - IAM Role cho EC2
  - Attach AWS managed policy `CloudWatchAgentServerPolicy`
  - Instance Profile gắn vào EC2
  - Security Group cho SSH
  - User Data tự động cài CloudWatch Agent và load config

![Source code Terraform](docs/images/02-terraform-source-code.png)

- Đã chạy thành công:

```bash
terraform fmt
terraform fmt -check
terraform providers
```

Kết quả `terraform providers`:

```text
Providers required by configuration:
.
`-- provider[registry.terraform.io/hashicorp/aws] ~> 5.0
```

![Kết quả kiểm tra Terraform local](docs/images/03-terraform-local-checks.png)

### Chưa verify được trong môi trường hiện tại

Lệnh `terraform init -backend=false` chưa hoàn tất vì môi trường hiện tại bị timeout khi tải provider từ `registry.terraform.io`. Cần chạy lại trên máy có internet ổn định:

```bash
terraform init
terraform validate
terraform plan
terraform apply -auto-approve
```

### Ảnh cần chụp thêm sau khi deploy

Chụp các màn hình sau để chứng minh lab chạy thành công:

1. Terminal sau khi chạy `terraform apply -auto-approve`, có output `instance_public_ip`.

![Terraform apply thành công](docs/images/04-terraform-apply-output.png)

2. File private key `xbrain-lab-key.pem` được tạo ở thư mục lab.

![File private key được tạo](docs/images/05-private-key-created.png)

3. AWS EC2 console, instance tên `xbrain-CloudWatch-Lab` đang ở trạng thái `Running`.

![EC2 instance running](docs/images/06-ec2-instance-running.png)

4. Tab EC2 instance details, có Key Pair `xbrain-lab-key` và IAM Role/Instance Profile `xbrain-ec2-profile`.

![EC2 instance details](docs/images/07-ec2-instance-details.png)

5. IAM Role `xbrain-ec2-cloudwatch-role`, có policy `CloudWatchAgentServerPolicy`.

![IAM Role CloudWatchAgentServerPolicy](docs/images/08-iam-role-cloudwatch-policy.png)

6. Security Group `xbrain-allow-ssh-sg`, có inbound SSH port `22`.

![Security Group SSH](docs/images/09-security-group-ssh.png)

7. SSH vào EC2 và chạy:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

Cần chụp kết quả có status `running`.

![CloudWatch Agent đang chạy](docs/images/10-cloudwatch-agent-status-running.png)

8. SSH vào EC2 và chạy:

```bash
cat /opt/aws/amazon-cloudwatch-agent/bin/config.json
```

Cần chụp nội dung có `mem`, `disk`, và `InstanceId`.

![Config CloudWatch Agent trên EC2](docs/images/11-cloudwatch-agent-config-on-ec2.png)

9. CloudWatch Console:
   - Metrics
   - All metrics
   - `CWAgent`
   - metric `mem_used_percent`
   - metric `disk_used_percent`
   - dimension theo `InstanceId`

![CloudWatch namespace CWAgent](docs/images/12-cloudwatch-cwagent-namespace.png)

![Metric mem_used_percent](docs/images/13-cloudwatch-mem-used-percent.png)

![Metric disk_used_percent](docs/images/14-cloudwatch-disk-used-percent.png)

10. Biểu đồ CloudWatch của `mem_used_percent` và `disk_used_percent` có datapoints.

![Biểu đồ CloudWatch có datapoints](docs/images/15-cloudwatch-metrics-datapoints.png)

## Cleanup

```bash
terraform destroy -auto-approve
```
