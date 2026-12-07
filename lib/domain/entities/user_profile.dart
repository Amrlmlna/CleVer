import 'package:equatable/equatable.dart';
import 'experience.dart';
import 'education.dart';
import 'certification.dart';
import 'skill.dart';

export 'experience.dart';
export 'education.dart';
export 'certification.dart';
export 'skill.dart';

const Object _unset = Object();

class UserProfile extends Equatable {
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? location;
  final List<Experience> experience;
  final List<Education> education;
  final List<Skill> skills;
  final List<Certification> certifications;
  final String? photoUrl;
  final String? birthDate;
  final String? gender;

  const UserProfile({
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.location,
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.certifications = const [],
    this.photoUrl,
    this.birthDate,
    this.gender,
  });

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phoneNumber,
    String? location,
    List<Experience>? experience,
    List<Education>? education,
    List<Skill>? skills,
    List<Certification>? certifications,
    Object? photoUrl = _unset,
    String? birthDate,
    String? gender,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      location: location ?? this.location,
      experience: experience ?? this.experience,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      certifications: certifications ?? this.certifications,
      photoUrl: identical(photoUrl, _unset)
          ? this.photoUrl
          : photoUrl as String?,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'location': location,
      'experience': experience.map((e) => e.toJson()).toList(),
      'education': education.map((e) => e.toJson()).toList(),
      'skills': skills.map((s) => s.toJson()).toList(),
      'certifications': certifications.map((e) => e.toJson()).toList(),
      'photoUrl': photoUrl,
      'birthDate': birthDate,
      'gender': gender,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      location: json['location']?.toString(),
      experience:
          (json['experience'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) => Experience.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      education:
          (json['education'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) => Education.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      skills:
          (json['skills'] as List<dynamic>?)?.map((e) {
            if (e is String) return Skill.fromString(e);
            if (e is Map) return Skill.fromJson(Map<String, dynamic>.from(e));
            return Skill.fromString(e.toString());
          }).toList() ??
          const [],
      certifications:
          (json['certifications'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((e) => Certification.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          const [],
      photoUrl: json['photoUrl']?.toString(),
      birthDate: json['birthDate']?.toString(),
      gender: json['gender']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    fullName,
    email,
    phoneNumber,
    location,
    experience,
    education,
    skills,
    certifications,
    photoUrl,
    birthDate,
    gender,
  ];
}
