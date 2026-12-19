import 'package:equatable/equatable.dart';

abstract class ExportEvent extends Equatable {
  const ExportEvent();

  @override
  List<Object?> get props => [];
}

class ExportSummaryRequested extends ExportEvent {
  final String ownerUid;

  const ExportSummaryRequested(this.ownerUid);

  @override
  List<Object?> get props => [ownerUid];
}

class ExportCsvRequested extends ExportEvent {
  final String ownerUid;

  const ExportCsvRequested(this.ownerUid);

  @override
  List<Object?> get props => [ownerUid];
}
