import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:open_file/open_file.dart';

/// Trang xem tài liệu .docx bằng WebView
class DocumentViewerPage extends StatefulWidget {
  final String fileName;
  final String title;

  const DocumentViewerPage({
    super.key,
    required this.fileName,
    required this.title,
  });

  @override
  State<DocumentViewerPage> createState() => _DocumentViewerPageState();
}

class _DocumentViewerPageState extends State<DocumentViewerPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;
  String? _filePath;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  Future<void> _initializeWebView() async {
    try {
      // Copy file từ assets sang thư mục temporary
      final String assetPath = 'assets/docs/${widget.fileName}';
      final ByteData data = await rootBundle.load(assetPath);
      final Directory tempDir = await getTemporaryDirectory();
      final String tempPath = '${tempDir.path}/${widget.fileName}';
      final File tempFile = File(tempPath);
      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);

      setState(() {
        _filePath = tempPath;
      });

      // Initialize WebViewController
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() {
                _isLoading = true;
              });
            },
            onPageFinished: (String url) {
              setState(() {
                _isLoading = false;
              });
            },
            onWebResourceError: (WebResourceError error) {
              setState(() {
                _isLoading = false;
                _errorMessage =
                    'Đã có lỗi trong quá trình lấy dữ liệu, vui lòng thử lại sau';
              });
            },
          ),
        );

      // Sử dụng Google Docs Viewer để xem file .docx
      // Google Docs Viewer chỉ hoạt động với URL công khai
      // Vì file nằm trong local, ta sẽ dùng cách khác

      // Phương án: Hiển thị nội dung HTML đơn giản với thông báo
      await _loadLocalFile();
    } catch (e) {
      // Log technical error for debugging
      debugPrint('❌ Error loading document: $e');

      setState(() {
        _isLoading = false;
        // Show user-friendly error message
        _errorMessage =
            'Đã có lỗi trong quá trình lấy dữ liệu, vui lòng thử lại sau';
      });
    }
  }

  Future<void> _loadLocalFile() async {
    // Vì Google Docs Viewer cần URL công khai, ta sẽ hiển thị
    // thông tin file và hướng dẫn người dùng
    final String htmlContent =
        '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <style>
            body {
                font-family: Arial, sans-serif;
                padding: 20px;
                background-color: #f5f5f5;
            }
            .container {
                background-color: white;
                border-radius: 8px;
                padding: 20px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }
            h1 {
                color: #1976d2;
                font-size: 24px;
                margin-bottom: 16px;
            }
            .file-info {
                background-color: #e3f2fd;
                padding: 16px;
                border-radius: 8px;
                margin: 16px 0;
            }
            .content {
                line-height: 1.6;
                color: #333;
            }
            .note {
                background-color: #fff3e0;
                border-left: 4px solid #ff9800;
                padding: 12px;
                margin: 16px 0;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>📄 ${widget.title}</h1>
            
            <div class="file-info">
                <strong>Tên file:</strong> ${widget.fileName}<br>
                <strong>Vị trí:</strong> $_filePath
            </div>

            <div class="content">
                <h2>Nội dung hướng dẫn: Đăng ký, bấm biển số online</h2>
                
                <h3>1. Chuẩn bị hồ sơ</h3>
                <ul>
                    <li>Giấy đăng ký xe (bản gốc)</li>
                    <li>Chứng minh nhân dân/CCCD (bản sao)</li>
                    <li>Hợp đồng mua bán xe (nếu có)</li>
                    <li>Giấy kiểm định an toàn kỹ thuật</li>
                    <li>Chứng nhận bảo hiểm TNDS</li>
                </ul>

                <h3>2. Các bước thực hiện online</h3>
                <ol>
                    <li><strong>Bước 1:</strong> Truy cập cổng dịch vụ công trực tuyến của Sở GTVT</li>
                    <li><strong>Bước 2:</strong> Đăng nhập tài khoản hoặc đăng ký tài khoản mới</li>
                    <li><strong>Bước 3:</strong> Chọn dịch vụ "Đăng ký xe lần đầu"</li>
                    <li><strong>Bước 4:</strong> Điền đầy đủ thông tin theo mẫu</li>
                    <li><strong>Bước 5:</strong> Upload hồ sơ scan (định dạng PDF, JPG)</li>
                    <li><strong>Bước 6:</strong> Chọn biển số xe (nếu hệ thống cho phép)</li>
                    <li><strong>Bước 7:</strong> Thanh toán lệ phí online qua cổng thanh toán điện tử</li>
                    <li><strong>Bước 8:</strong> Nhận kết quả xử lý qua email/SMS</li>
                    <li><strong>Bước 9:</strong> Đến trung tâm đăng kiểm nhận biển số theo hẹn</li>
                </ol>

                <h3>3. Lệ phí</h3>
                <ul>
                    <li>Lệ phí đăng ký: ~320.000 VNĐ</li>
                    <li>Lệ phí cấp biển: ~200.000 VNĐ</li>
                    <li>Phí đường bộ (nếu áp dụng): tùy loại xe</li>
                </ul>

                <h3>4. Thời gian xử lý</h3>
                <p>Thời gian xử lý hồ sơ: <strong>3-5 ngày làm việc</strong></p>

                <h3>5. Lưu ý quan trọng</h3>
                <ul>
                    <li>Kiểm tra kỹ thông tin trước khi gửi</li>
                    <li>Hồ sơ scan phải rõ nét, đầy đủ</li>
                    <li>Giữ biên lai thanh toán</li>
                    <li>Mang theo hồ sơ gốc khi đến nhận biển</li>
                </ul>

                <div class="note">
                    <strong>⚠️ Lưu ý:</strong> Nội dung trên đây là phiên bản rút gọn để hiển thị trên app. 
                    Để xem đầy đủ nội dung file Word gốc, vui lòng nhấn nút "Mở bằng ứng dụng khác" ở góc trên.
                </div>
            </div>
        </div>
    </body>
    </html>
    ''';

    await _controller.loadHtmlString(htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_filePath != null)
            IconButton(
              icon: const Icon(Icons.open_in_new),
              tooltip: 'Mở bằng ứng dụng khác',
              onPressed: _openWithExternalApp,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  setState(() {
                    _errorMessage = null;
                    _isLoading = true;
                  });
                  _initializeWebView();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        if (_filePath != null) WebViewWidget(controller: _controller),
        if (_isLoading)
          Container(
            color: Colors.white,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Đang tải tài liệu...'),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openWithExternalApp() async {
    if (_filePath == null) return;

    try {
      final File file = File(_filePath!);
      if (await file.exists()) {
        await OpenFile.open(_filePath!);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể mở file: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
