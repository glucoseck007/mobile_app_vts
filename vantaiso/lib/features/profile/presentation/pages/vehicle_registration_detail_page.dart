import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/my_vehicle_registration.dart';

class VehicleRegistrationDetailPage extends ConsumerStatefulWidget {
  final MyVehicleRegistration registration;

  const VehicleRegistrationDetailPage({super.key, required this.registration});

  @override
  ConsumerState<VehicleRegistrationDetailPage> createState() =>
      _VehicleRegistrationDetailPageState();
}

class _VehicleRegistrationDetailPageState
    extends ConsumerState<VehicleRegistrationDetailPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đăng ký xe'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.go(
                '/profile/vehicle-registration/edit',
                extra: widget.registration,
              );
            },
            tooltip: 'Sửa',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildVehicleInfoCard(),
            const SizedBox(height: 16),
            _buildImagesCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.directions_car,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Thông tin xe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              'Biển số xe',
              widget.registration.plateNumber.isNotEmpty &&
                      widget.registration.plateNumber != 'N/A'
                  ? widget.registration.plateNumber
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Loại xe',
              widget.registration.vehicleTypeDisplayName.isNotEmpty &&
                      widget.registration.vehicleTypeDisplayName != 'N/A'
                  ? widget.registration.vehicleTypeDisplayName
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Hãng xe',
              widget.registration.brand.isNotEmpty &&
                      widget.registration.brand != 'N/A'
                  ? widget.registration.brand
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Mẫu xe',
              widget.registration.model.isNotEmpty &&
                      widget.registration.model != 'N/A'
                  ? widget.registration.model
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Màu xe',
              widget.registration.color.isNotEmpty &&
                      widget.registration.color != 'N/A'
                  ? widget.registration.color
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Năm sản xuất',
              widget.registration.manufactureYear > 0
                  ? widget.registration.manufactureYear.toString()
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Nước sản xuất',
              widget.registration.manufactureCountry.isNotEmpty &&
                      widget.registration.manufactureCountry != 'N/A'
                  ? widget.registration.manufactureCountry
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Số khung',
              widget.registration.vinNumber.isNotEmpty &&
                      widget.registration.vinNumber != 'N/A'
                  ? widget.registration.vinNumber
                  : 'Chưa cập nhật',
            ),
            _buildInfoRow(
              'Số máy',
              widget.registration.engineNumber.isNotEmpty &&
                      widget.registration.engineNumber != 'N/A'
                  ? widget.registration.engineNumber
                  : 'Chưa cập nhật',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.photo_library,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hình ảnh giấy đăng ký xe',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildImageContainer(
                    'Mặt trước',
                    widget.registration.registrationImageFront,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildImageContainer(
                    'Mặt sau',
                    widget.registration.registrationImageBack,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageContainer(String title, String imageUrl) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[100],
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported,
                              color: Colors.grey,
                              size: 40,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Không thể tải ảnh',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )
                : Container(
                    color: Colors.grey[100],
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_outlined,
                          color: Colors.grey,
                          size: 40,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Chưa có ảnh',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Text(': '),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
