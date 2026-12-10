// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Status _$StatusFromJson(Map<String, dynamic> json) =>
    Status((json['code'] as num?)?.toInt(), json['message'] as String?);

Map<String, dynamic> _$StatusToJson(Status instance) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
};
