import 'passenger_route.dart';

class PassengerRoutesPage {
  final List<PassengerRoute> routes;
  final int currentPage;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PassengerRoutesPage({
    required this.routes,
    required this.currentPage,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });
}
