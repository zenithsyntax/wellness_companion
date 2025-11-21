import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

@freezed
abstract class Failure with _$Failure {
  const factory Failure.database({required String message}) = DatabaseFailure;
  const factory Failure.validation({required String message}) = ValidationFailure;
  const factory Failure.unexpected({required String message}) = UnexpectedFailure;
}
