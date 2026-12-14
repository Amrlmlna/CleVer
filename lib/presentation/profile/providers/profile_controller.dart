import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/user_profile.dart';
import './master_profile_provider.dart';
import './profile_state.dart';
import './profile_sync_provider.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class ProfileController extends StateNotifier<ProfileState> {
  final Ref ref;

  ProfileController(this.ref)
    : super(
        ProfileState(
          initialProfile: null,
          currentProfile: const UserProfile(
            fullName: '',
            email: '',
            experience: [],
            education: [],
            skills: [],
            certifications: [],
          ),
        ),
      ) {
    _init();
  }

  void _init() {
    final masterProfile = ref.read(masterProfileProvider);
    if (masterProfile != null) {
      state = ProfileState(
        initialProfile: masterProfile,
        currentProfile: masterProfile,
      );
    }

    ref.listen(masterProfileProvider, (previous, next) {
      if (next != null && next != state.initialProfile) {
        if (!state.hasChanges) {
          state = state.copyWith(initialProfile: next, currentProfile: next);
        } else {
          // IMPORTANT: If photo changed in Master Profile, propagate it even if there are unsaved text changes
          if (next.photoUrl != state.currentProfile.photoUrl) {
            state = state.copyWith(
              initialProfile: next,
              currentProfile: state.currentProfile.copyWith(
                photoUrl: next.photoUrl,
              ),
            );
          } else {
            state = state.copyWith(initialProfile: next);
          }
        }
      }
    });
  }

  void updateName(String name) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(fullName: name),
    );
  }

  void updateEmail(String email) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(email: email),
    );
  }

  void updatePhone(String phone) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(phoneNumber: phone),
    );
  }

  void updateLocation(String location) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(location: location),
    );
  }

  void updateBirthDate(String birthDate) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(birthDate: birthDate),
    );
  }

  void updateGender(String gender) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(gender: gender),
    );
  }

  void updateExperience(List<Experience> experience) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(experience: experience),
    );
  }

  void updateEducation(List<Education> education) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(education: education),
    );
  }

  void updateSkills(List<Skill> skills) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(skills: skills),
    );
  }

  void updateCertifications(List<Certification> certifications) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(
        certifications: certifications,
      ),
    );
  }

  void updatePhoto(String? photoUrl) {
    state = state.copyWith(
      currentProfile: state.currentProfile.copyWith(photoUrl: photoUrl),
    );
  }

  /// Applies a freshly signed URL returned by background photo refresh without
  /// falsely marking the form dirty, and persists it to masterProfileProvider.
  void syncRefreshedPhoto(String photoUrl) {
    final nextInitial = state.initialProfile?.copyWith(photoUrl: photoUrl);
    final nextCurrent = state.currentProfile.copyWith(photoUrl: photoUrl);
    state = state.copyWith(
      initialProfile: nextInitial,
      currentProfile: nextCurrent,
    );

    final master = ref.read(masterProfileProvider);
    final target = (master ?? state.currentProfile).copyWith(photoUrl: photoUrl);
    if (master == null || master.photoUrl != photoUrl) {
      unawaited(
        ref.read(masterProfileProvider.notifier).saveProfile(target),
      );
    }
  }

  /// Persists an uploaded photo directly to masterProfileProvider without
  /// blocking on unrelated profile field validation (e.g. empty fullName/email)
  /// or marking the form dirty.
  Future<void> persistPhotoUrl(String photoUrl) async {
    final nextInitial = state.initialProfile?.copyWith(photoUrl: photoUrl);
    final nextCurrent = state.currentProfile.copyWith(photoUrl: photoUrl);
    state = state.copyWith(
      initialProfile: nextInitial,
      currentProfile: nextCurrent,
    );

    final master = ref.read(masterProfileProvider);
    final target = (master ?? state.currentProfile).copyWith(photoUrl: photoUrl);
    await ref.read(masterProfileProvider.notifier).saveProfile(target);
  }

  Future<bool> saveProfile() async {
    final fullName = state.currentProfile.fullName.trim();
    final email = state.currentProfile.email.trim();
    if (fullName.isEmpty || !_emailPattern.hasMatch(email)) {
      return false;
    }

    state = state.copyWith(isSaving: true);
    try {
      await ref
          .read(masterProfileProvider.notifier)
          .saveProfile(state.currentProfile);

      if (mounted) {
        state = state.copyWith(
          initialProfile: state.currentProfile,
          isSaving: false,
        );
      }

      // Sync immediately when possible; if offline or transient error occurs,
      // local save is already committed and heartbeat will retry.
      try {
        await ref.read(profileSyncProvider).syncProfileNow();
      } catch (e) {
        debugPrint('[ProfileController] Cloud sync deferred: $e');
      }
      return true;
    } catch (e) {
      if (mounted) {
        state = state.copyWith(isSaving: false);
      }
      rethrow;
    }
  }

  void discardChanges() {
    state = state.copyWith(
      currentProfile:
          state.initialProfile ??
          const UserProfile(
            fullName: '',
            email: '',
            experience: [],
            education: [],
            skills: [],
            certifications: [],
          ),
    );
  }
}

final profileControllerProvider =
    StateNotifierProvider.autoDispose<ProfileController, ProfileState>((ref) {
      return ProfileController(ref);
    });
