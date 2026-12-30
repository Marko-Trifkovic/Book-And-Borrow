import '../models/loan.dart';
import 'base_provider.dart';

class LoanProvider extends BaseProvider<Loan> {
  LoanProvider(super.api) : super(endpoint: 'loans');

  @override
  Loan fromJson(Map<String, dynamic> json) => Loan.fromJson(json);

  Future<Loan> execute(int id, String action, [Map<String, Object?>? request]) async {
    final Loan loan = fromJson(await api.put('$endpoint/$id/${action.toLowerCase()}', request));
    refresh();

    return loan;
  }

  Future<Loan> pickupByCode(String code) async {
    final Loan loan = fromJson(await api.put('$endpoint/pickup-by-code', {'code': code}));
    refresh();

    return loan;
  }

  Future<List<LoanStatusHistory>> getHistory(int id) async {
    final List<dynamic> json = await api.get('$endpoint/$id/history');

    return json.map((dynamic item) => LoanStatusHistory.fromJson(item as Map<String, dynamic>)).toList();
  }
}

class ReservationProvider extends BaseProvider<Reservation> {
  ReservationProvider(super.api) : super(endpoint: 'reservations');

  @override
  Reservation fromJson(Map<String, dynamic> json) => Reservation.fromJson(json);

  Future<Reservation> cancel(int id) async {
    final Reservation reservation = fromJson(await api.put('$endpoint/$id/cancel'));
    refresh();

    return reservation;
  }
}

class FineProvider extends BaseProvider<Fine> {
  FineProvider(super.api) : super(endpoint: 'fines');

  @override
  Fine fromJson(Map<String, dynamic> json) => Fine.fromJson(json);

  Future<Fine> pay(int id) async {
    final Fine fine = fromJson(await api.put('$endpoint/$id/pay'));
    refresh();

    return fine;
  }
}
