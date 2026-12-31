import 'db.dart';
import 'queries.dart';

Reading read(Db db, String sql) => (result: readInside(db, sql), stop: () {});
