import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    int? id,
    required String name,
    required DateTime dateOfBirth,
    required String gender,
    required double height,
    required double weight,
    required String primaryRole,
    DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  const UserModel._();

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      name: name,
      dateOfBirth: dateOfBirth,
      gender: gender,
      height: height,
      weight: weight,
      primaryRole: primaryRole,
      createdAt: createdAt,
    );
  }

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      name: entity.name,
      dateOfBirth: entity.dateOfBirth,
      gender: entity.gender,
      height: entity.height,
      weight: entity.weight,
      primaryRole: entity.primaryRole,
      createdAt: entity.createdAt,
    );
  }

  Map<String, dynamic> toDatabase() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'height': height,
      'weight': weight,
      'primaryRole': primaryRole,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory UserModel.fromDatabase(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      dateOfBirth: DateTime.parse(map['dateOfBirth'] as String),
      gender: map['gender'] as String,
      height: map['height'] as double,
      weight: map['weight'] as double,
      primaryRole: map['primaryRole'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}