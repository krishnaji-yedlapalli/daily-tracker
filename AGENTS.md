# Daily Tracker frontend instructions

Apply the host agent instructions when working in the monorepo. Keep business details, examples and fixtures inside the private repository. Discuss scope before editing. Preserve developer changes, host enablement and the public fallback. Backend edits, Git mutations and parent submodule updates require authorization covering those actions.

## Find the owner

Read the relevant [business rule](docs/BUSINESS_RULES.md) and [known gaps](docs/ROADMAP.md). Inspect only the affected code and consumers. The [README](README.md) maps the five journeys.

| Task | Start with |
| --- | --- |
| Entry and session | [Router](lib/core/daily_tracker_router_module.dart), [initialization](lib/core/cubit/initialization_cubit.dart), [authentication](lib/features/authentication/presentation/cubit) |
| Profile isolation | [ProfilesCubit](lib/features/profiles/presentation/cubit/profiles_cubit.dart) and [caches](lib/data/cache) |
| Check-in and date changes | [Dashboard](lib/features/dashboard/presentation/page/daily_tracker_dashboard.dart) and [check-in state](lib/features/dashboard/presentation/cubit/check_in_status_cubit.dart) |
| Schedule CRUD and order | [Events view](lib/features/profile_events/presentation/profile_events.dart), [editor](lib/features/profile_events/presentation/widgets/create_tracker_event.dart) and [ProfileEventsCubit](lib/features/profile_events/presentation/cubit/profile_events_cubit.dart) |
| Daily status and announcements | [TodayEventsCubit](lib/features/today_events/presentation/cubit/today_events_cubit.dart) and [daily widgets](lib/features/today_events/presentation/widgets) |
| Domain only | [Entities](lib/domain/entities), [contracts](lib/domain/repository) and [use cases](lib/domain/usecases). Skip UI Kit and routing unless the user expands scope. |
| Persistence or integration | [Models](lib/data/model), [repositories](lib/data/repository), [network configuration](lib/core/network) and the affected contract |

## Implementation boundaries

- Preserve the hybrid layout and Cubit approach. Keep business rules in the domain, conversions and external access in data, and localized feedback in presentation. Check existing result conventions before changing callers. For new operations use left for failure and right for success.
- Register dependencies in the [injection module](lib/core/daily_tracker_injection_module.dart). The [wrapper](lib/core/daily_tracker_wrapper_page.dart) provides session, profile, check-in and daily state. The events view provides its own profile-events Cubit. Trace both state owners before changing refresh behavior.
- Keep navigation in the feature's GoRouter module. Verify session validity separately from stored preference presence. Avoid leaking stale data across profile switches, logout or date changes.
- Keep the profile definition and daily entry distinct. Verify identifiers, ownership and date before applying asynchronous updates. Reconcile a successful create without submitting a second create request.
- Reuse Core services and UI Kit controls. Avoid sibling feature imports. Release owned timers, listeners and speech work on exit. Never expose tokens or confidential payloads.
- Keep future work separate. Update the owning guide within approved scope when behavior changes.

## Verification

1. Verify the flow and failure cases first. Use two synthetic profiles, controlled times and fake repositories where appropriate.
2. Add focused regression tests after functionality works. Check duplicate actions, profile switches during requests, re-entry and midnight when relevant.
3. Run FVM formatting on changed Dart files, package analysis and relevant test targets. Check available suites first. Exercise host integration separately when routing or registration changes.
4. Report actual results, missing coverage and any service or platform limitations. For documentation only, check source claims, links and Markdown structure.
