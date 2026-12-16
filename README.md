# BYSUN PDF EDITOR · Kho cập nhật chính thức

Kho phát hành Windows x64 cho BYSUN PDF EDITOR, phát triển bởi Quang Thuận.

- AppId `bysun-pdf`, kênh `stable`.
- Bản cập nhật tải từ GitHub Releases. Manifest đã ký nằm trên nhánh `bysun-registry` và khóa công khai nằm ở `keys/registry.public.pem`.
- Bản cài có BYSUN Update kiểm tra manifest và yêu cầu người dùng xác nhận trước khi tải. SDK và Bootstrapper xác minh chữ ký, SHA-256 và kích thước gói trước khi cài.

Mã nguồn ứng dụng được build ngoài kho phát hành này. Quy trình phát hành đưa ZIP đã kiểm thử lên GitHub Releases rồi ký và cập nhật manifest. Workflow trên GitHub gia hạn manifest bằng khóa ký thuộc môi trường `registry-production`.
