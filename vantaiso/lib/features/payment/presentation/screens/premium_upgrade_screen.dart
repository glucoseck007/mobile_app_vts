import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:dio/dio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../providers/premium_upgrade_provider.dart';

class PremiumUpgradeScreen extends ConsumerStatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  ConsumerState<PremiumUpgradeScreen> createState() =>
      _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends ConsumerState<PremiumUpgradeScreen> {
  Timer? _pollingTimer;
  bool _isSavingImage = false;

  @override
  void initState() {
    super.initState();
    // Check initial premium status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(premiumUpgradeProvider.notifier).checkPremiumStatus();
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        ref.read(premiumUpgradeProvider.notifier).checkPremiumStatus();
      }
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    // Don't call stopPolling() here - it triggers the listener again
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(premiumUpgradeProvider);
    final theme = Theme.of(context);

    // Listen for polling state changes
    ref.listen<PremiumUpgradeState>(premiumUpgradeProvider, (previous, next) {
      // Only react to actual state changes
      if (previous?.isPolling != next.isPolling) {
        if (next.isPolling && !next.isPremium) {
          _startPolling();
        } else {
          _stopPolling();
        }
      }

      // Show success message when premium is activated
      if (next.isPremium && (previous?.isPremium != true)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Chúc mừng! Bạn đã nâng cấp Premium thành công!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }

      // Show error message if any
      if (next.error != null && next.error != previous?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
      }
    });

    return PopScope(
      canPop: !state.isPolling,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldPop = await _showCancelPaymentDialog(context);
        if (shouldPop == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Nâng cấp Premium'), elevation: 0),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: state.isPremium && state.paymentInfo == null
                ? _buildPremiumActivatedView(theme)
                : _buildUpgradeView(context, state, theme),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumActivatedView(ThemeData theme) {
    final state = ref.watch(premiumUpgradeProvider);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 48),
          Icon(Icons.verified, size: 120, color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            '⭐ Bạn đã là thành viên Premium!',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (state.remainingDays != null)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time,
                        color: theme.colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('Còn lại: ', style: theme.textTheme.titleMedium),
                      Text(
                        '${state.remainingDays} ngày',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  if (state.expiryDate != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Hết hạn: ${_formatExpiryDate(state.expiryDate!)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // Bắt đầu flow gia hạn
              ref.read(premiumUpgradeProvider.notifier).startRenewal();
              // Fetch QR code mới
              ref.read(premiumUpgradeProvider.notifier).fetchQRCode();
            },
            icon: const Icon(Icons.autorenew),
            label: const Text('Gia hạn thêm 30 ngày'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cảm ơn bạn đã ủng hộ ứng dụng',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatExpiryDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }

  Widget _buildUpgradeView(
    BuildContext context,
    PremiumUpgradeState state,
    ThemeData theme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Premium benefits card
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.workspace_premium,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Premium',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildBenefitItem(
                  icon: Icons.check_circle,
                  text: 'Không quảng cáo',
                  theme: theme,
                ),
                _buildBenefitItem(
                  icon: Icons.check_circle,
                  text: 'Truy cập đầy đủ tính năng',
                  theme: theme,
                ),
                _buildBenefitItem(
                  icon: Icons.check_circle,
                  text: 'Hỗ trợ ưu tiên',
                  theme: theme,
                ),
                _buildBenefitItem(
                  icon: Icons.check_circle,
                  text: 'Cập nhật tính năng mới sớm nhất',
                  theme: theme,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Giá: ', style: theme.textTheme.titleMedium),
                      Text(
                        '45,000 VNĐ',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '/ 30 ngày',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Payment section
        if (state.paymentInfo == null)
          ElevatedButton.icon(
            onPressed: state.isLoading
                ? null
                : () {
                    ref.read(premiumUpgradeProvider.notifier).fetchQRCode();
                  },
            icon: state.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.qr_code),
            label: Text(
              state.isLoading ? 'Đang tải...' : 'Lấy mã QR thanh toán',
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(fontSize: 16),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
          )
        else
          _buildPaymentInfoView(state, theme),
      ],
    );
  }

  Widget _buildBenefitItem({
    required IconData icon,
    required String text,
    required ThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Text(text, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoView(PremiumUpgradeState state, ThemeData theme) {
    final paymentInfo = state.paymentInfo!;

    return Column(
      children: [
        Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  'Quét mã QR để thanh toán',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Image.network(
                    paymentInfo.qrCodeUrl,
                    width: 280,
                    height: 280,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 280,
                        height: 280,
                        color: Colors.grey[200],
                        child: const Center(
                          child: Icon(Icons.error_outline, size: 48),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        width: 280,
                        height: 280,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                // Save QR Image button
                ElevatedButton.icon(
                  onPressed: _isSavingImage
                      ? null
                      : () => _saveQRImage(paymentInfo.qrCodeUrl, context),
                  icon: _isSavingImage
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download),
                  label: Text(
                    _isSavingImage ? 'Đang lưu...' : 'Lưu mã QR về thư viện',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(12),
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                _buildInfoRow('Ngân hàng:', paymentInfo.bankName, theme),
                _buildInfoRow('STK:', paymentInfo.accountNumber, theme),
                _buildInfoRow('Chủ TK:', paymentInfo.accountName, theme),
                _buildInfoRow(
                  'Số tiền:',
                  '${paymentInfo.amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} VNĐ',
                  theme,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nội dung chuyển khoản:',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SelectableText(
                              paymentInfo.transferContent,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  paymentInfo.instructions,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (state.isPolling) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Đang chờ xác nhận thanh toán...',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showCancelPaymentDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hủy thanh toán?'),
          content: const Text(
            'Bạn có chắc chắn muốn hủy thao tác thanh toán? '
            'Mã QR này sẽ không còn hiệu lực.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Tiếp tục thanh toán'),
            ),
            TextButton(
              onPressed: () {
                ref.read(premiumUpgradeProvider.notifier).reset();
                Navigator.of(context).pop(true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveQRImage(String imageUrl, BuildContext context) async {
    setState(() => _isSavingImage = true);

    try {
      // Request appropriate permission based on platform and Android version
      Permission permission;

      if (Platform.isAndroid) {
        // Android 13+ (API 33+) uses different permissions
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.version.sdkInt >= 33) {
          // Android 13+ doesn't need storage permission for Gal
          permission = Permission.photos;
        } else {
          // Android 12 and below
          permission = Permission.storage;
        }
      } else {
        // iOS uses photos permission
        permission = Permission.photos;
      }

      // Check if permanently denied
      if (await permission.isPermanentlyDenied) {
        if (mounted) {
          final shouldOpen = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Cần quyền truy cập'),
              content: const Text(
                'Ứng dụng cần quyền truy cập thư viện để lưu ảnh QR. '
                'Vui lòng bật quyền trong Cài đặt.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Hủy'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Mở Cài đặt'),
                ),
              ],
            ),
          );
          if (shouldOpen == true) {
            await openAppSettings();
          }
        }
        return;
      }

      // Request permission
      PermissionStatus status = await permission.request();

      if (!status.isGranted && !status.isLimited) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Cần quyền truy cập thư viện để lưu ảnh'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      // Download image
      final response = await Dio().get(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      // Save to temporary file first
      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/qr_payment_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(response.data);

      // Save to gallery using Gal (handles permissions internally for Android 13+)
      await Gal.putImage(tempFile.path);

      // Clean up temp file
      await tempFile.delete();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Đã lưu mã QR vào thư viện'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi lưu ảnh: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingImage = false);
      }
    }
  }
}
