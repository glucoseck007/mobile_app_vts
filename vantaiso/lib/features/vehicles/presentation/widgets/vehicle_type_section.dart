import 'package:flutter/material.dart';
import '../../domain/entities/vehicle.dart';

class VehicleTypeSection extends StatelessWidget {
  final VehicleType vehicleType;
  final List<Vehicle> vehicles;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final Function(Vehicle) onVehicleTap;

  const VehicleTypeSection({
    super.key,
    required this.vehicleType,
    required this.vehicles,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.onVehicleTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _buildHeader(context),
          if (isExpanded) _buildVehiclesList(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return InkWell(
      onTap: onToggleExpanded,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getVehicleTypeColor(context).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getVehicleTypeIcon(),
                color: _getVehicleTypeColor(context),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicleType.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${vehicles.length} phương tiện',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehiclesList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: Column(
        children: vehicles
            .map((vehicle) => _buildVehicleItem(context, vehicle))
            .toList(),
      ),
    );
  }

  Widget _buildVehicleItem(BuildContext context, Vehicle vehicle) {
    return InkWell(
      onTap: () => onVehicleTap(vehicle),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            ),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableWidth = constraints.maxWidth;
            final baseFontSize = availableWidth < 300
                ? 11.0
                : (availableWidth < 350 ? 12.0 : 13.0);
            final smallFontSize = availableWidth < 300
                ? 10.0
                : (availableWidth < 350 ? 11.0 : 12.0);

            return Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    vehicle.plateNumber,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      fontSize: baseFontSize,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            flex: 3,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Năm sản xuất: ${vehicle.manufactureYear ?? 'Chưa cập nhật'}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontSize: baseFontSize),
                                maxLines: 1,
                              ),
                            ),
                          ),
                          if (vehicle.color != null) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    vehicle.color!,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onPrimaryContainer,
                                          fontSize: 10,
                                        ),
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Khung: ${_displayOrFallback(vehicle.chassisNumber)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontSize: smallFontSize,
                              ),
                          maxLines: 1,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Số máy: ${_displayOrFallback(vehicle.engineNumber)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontSize: smallFontSize,
                              ),
                          maxLines: 1,
                        ),
                      ),
                      if (vehicle.message != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          vehicle.message!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontStyle: FontStyle.italic,
                                fontSize: smallFontSize,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  children: [
                    if (vehicle.registrationId != null)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    if (vehicle.insuranceId != null)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    if (vehicle.maintenanceId != null)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  IconData _getVehicleTypeIcon() {
    switch (vehicleType) {
      case VehicleType.car:
        return Icons.directions_car;
      case VehicleType.bus:
        return Icons.directions_bus;
      case VehicleType.truck:
        return Icons.local_shipping;
      case VehicleType.motorbike:
        return Icons.two_wheeler;
    }
  }

  Color _getVehicleTypeColor(BuildContext context) {
    switch (vehicleType) {
      case VehicleType.car:
        return Colors.blue;
      case VehicleType.bus:
        return Colors.green;
      case VehicleType.truck:
        return Colors.orange;
      case VehicleType.motorbike:
        return Colors.purple;
    }
  }

  String _displayOrFallback(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return 'Chưa cập nhật';
    }
    return normalized;
  }
}
