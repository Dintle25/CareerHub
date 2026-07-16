// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'applications_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$filteredApplicationsHash() =>
    r'1a2186cd77c2eff3ac7f67370a3a14b3c9b3a524';

/// See also [filteredApplications].
@ProviderFor(filteredApplications)
final filteredApplicationsProvider =
    AutoDisposeProvider<AsyncValue<List<JobApplication>>>.internal(
      filteredApplications,
      name: r'filteredApplicationsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$filteredApplicationsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredApplicationsRef =
    AutoDisposeProviderRef<AsyncValue<List<JobApplication>>>;
String _$applicationsFilterNotifierHash() =>
    r'cbbc008636a6b4f943ca6bd2322e7282f8832e3f';

/// See also [ApplicationsFilterNotifier].
@ProviderFor(ApplicationsFilterNotifier)
final applicationsFilterNotifierProvider =
    AutoDisposeNotifierProvider<
      ApplicationsFilterNotifier,
      ApplicationStatus?
    >.internal(
      ApplicationsFilterNotifier.new,
      name: r'applicationsFilterNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$applicationsFilterNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ApplicationsFilterNotifier = AutoDisposeNotifier<ApplicationStatus?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
