import '../domain/visit.dart';

abstract interface class VisitApi {
  Future<void> send(Visit visit);
}
