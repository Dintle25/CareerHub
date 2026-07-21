// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'applications_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ApplicationsFilterNotifier)
const applicationsFilterProvider = ApplicationsFilterNotifierProvider._();

final class ApplicationsFilterNotifierProvider
    extends $NotifierProvider<ApplicationsFilterNotifier, ApplicationStatus?> {
  const ApplicationsFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'applicationsFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$applicationsFilterNotifierHash();

  @$internal
  @override
  ApplicationsFilterNotifier create() => ApplicationsFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ApplicationStatus? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ApplicationStatus?>(value),
    );
  }
}

String _$applicationsFilterNotifierHash() =>
    r'cbbc008636a6b4f943ca6bd2322e7282f8832e3f';

abstract class _$ApplicationsFilterNotifier
    extends $Notifier<ApplicationStatus?> {
  ApplicationStatus? build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<ApplicationStatus?, ApplicationStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ApplicationStatus?, ApplicationStatus?>,
              ApplicationStatus?,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}

@ProviderFor(filteredApplications)
const filteredApplicationsProvider = FilteredApplicationsProvider._();

final class FilteredApplicationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<JobApplication>>,
          AsyncValue<List<JobApplication>>,
          AsyncValue<List<JobApplication>>
        >
    with $Provider<AsyncValue<List<JobApplication>>> {
  const FilteredApplicationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredApplicationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredApplicationsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<JobApplication>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<JobApplication>> create(Ref ref) {
    return filteredApplications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<JobApplication>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<JobApplication>>>(
        value,
      ),
    );
  }
}

String _$filteredApplicationsHash() =>
    r'525170e0894200d717c651c2563f89a5e00ac717';
