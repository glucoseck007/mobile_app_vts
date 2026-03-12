import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/driver_license.dart';

class LicenseCard extends StatefulWidget {
  final DriverLicense license;
  final bool isEditing;
  final Function(DriverLicense) onUpdate;
  final Function(String, String) onImageUpload; // (filePath, imageType)

  const LicenseCard({
    super.key,
    required this.license,
    required this.isEditing,
    required this.onUpdate,
    required this.onImageUpload,
  });

  @override
  State<LicenseCard> createState() => _LicenseCardState();
}

class _LicenseCardState extends State<LicenseCard> {
  late TextEditingController _licenseNumberController;
  late TextEditingController _licenseClassController;
  late TextEditingController _issuedByController;
  late DateTime _issueDate;
  late DateTime _expiryDate;
  String? _frontImageUrl;
  String? _backImageUrl;

  @override
  void initState() {
    super.initState();
    _licenseNumberController = TextEditingController(
      text: widget.license.licenseNumber,
    );
    _licenseClassController = TextEditingController(
      text: widget.license.licenseClass,
    );
    _issuedByController = TextEditingController(text: widget.license.issuedBy);
    _issueDate = widget.license.issueDate;
    _expiryDate = widget.license.expiryDate;
    _frontImageUrl = widget.license.frontImageUrl;
    _backImageUrl = widget.license.backImageUrl;
  }

  @override
  void dispose() {
    _licenseNumberController.dispose();
    _licenseClassController.dispose();
    _issuedByController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            if (widget.isEditing)
              ..._buildEditingFields()
            else
              ..._buildDisplayFields(),
            const SizedBox(height: 16),
            _buildImageSection(),
            if (widget.isEditing) ...[
              const SizedBox(height: 16),
              _buildSaveButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            widget.license.type,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const Spacer(),
        if (widget.license.isExpiringSoon)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning, size: 16, color: Colors.orange.shade700),
                const SizedBox(width: 4),
                Text(
                  'Sắp hết hạn',
                  style: TextStyle(
                    color: Colors.orange.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  List<Widget> _buildDisplayFields() {
    return [
      _buildInfoRow('Số giấy phép', widget.license.licenseNumber),
      _buildInfoRow('Hạng', widget.license.licenseClass),
      _buildInfoRow('Ngày cấp', widget.license.formattedIssueDate),
      _buildInfoRow('Ngày hết hạn', widget.license.formattedExpiryDate),
      _buildInfoRow('Nơi cấp', widget.license.issuedBy),
    ];
  }

  List<Widget> _buildEditingFields() {
    return [
      _buildTextField('Số giấy phép', _licenseNumberController),
      const SizedBox(height: 12),
      _buildTextField('Hạng', _licenseClassController),
      const SizedBox(height: 12),
      _buildTextField('Nơi cấp', _issuedByController),
      const SizedBox(height: 12),
      _buildDateField(
        'Ngày cấp',
        _issueDate,
        (date) => setState(() => _issueDate = date),
      ),
      const SizedBox(height: 12),
      _buildDateField(
        'Ngày hết hạn',
        _expiryDate,
        (date) => setState(() => _expiryDate = date),
      ),
    ];
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildDateField(
    String label,
    DateTime date,
    Function(DateTime) onChanged,
  ) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          '${date.day}/${date.month}/${date.year}',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ảnh giấy phép',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildImageCard(
                'Mặt trước',
                _frontImageUrl,
                widget.isEditing ? () => _pickImage('front') : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildImageCard(
                'Mặt sau',
                _backImageUrl,
                widget.isEditing ? () => _pickImage('back') : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageCard(String title, String? imageUrl, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          ),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: imageUrl?.isNotEmpty == true
            ? ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: CachedNetworkImage(
                  imageUrl: imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) =>
                      _buildImagePlaceholder(title, onTap != null),
                ),
              )
            : _buildImagePlaceholder(title, onTap != null),
      ),
    );
  }

  Widget _buildImagePlaceholder(String title, bool isEditable) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isEditable ? Icons.add_photo_alternate : Icons.image,
          size: 32,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        if (isEditable) ...[
          const SizedBox(height: 4),
          Text(
            'Chạm để chọn',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 10,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveChanges,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text('Lưu thay đổi'),
      ),
    );
  }

  void _pickImage(String imageType) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      widget.onImageUpload(image.path, imageType);
      setState(() {
        if (imageType == 'front') {
          _frontImageUrl = image.path; // Temporary show local path
        } else {
          _backImageUrl = image.path; // Temporary show local path
        }
      });
    }
  }

  void _saveChanges() {
    final updatedLicense = widget.license.copyWith(
      licenseNumber: _licenseNumberController.text.trim(),
      licenseClass: _licenseClassController.text.trim(),
      issuedBy: _issuedByController.text.trim(),
      issueDate: _issueDate,
      expiryDate: _expiryDate,
      frontImageUrl: _frontImageUrl,
      backImageUrl: _backImageUrl,
    );

    widget.onUpdate(updatedLicense);
  }
}
