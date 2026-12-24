import 'package:fittodo/core/readings.dart';
import 'package:fittodo/data/importer.dart';

class FakeConnector implements Connector {
  List<Reading> readings = [];
  final asked = <(String, String)>[];
  Object? error;

  @override
  String get id => 'garmin';
  @override
  String get name => 'Garmin';
  @override
  List<Stat> get daily => const [Stat.steps];

  @override
  Future<List<Reading>?> read(String from, String to) async {
    asked.add((from, to));
    if (error case final e?) throw e;
    return readings;
  }
}
