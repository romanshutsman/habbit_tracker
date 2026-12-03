import 'package:uuid/uuid.dart';

const uuid = Uuid();

String getId() => uuid.v4();
