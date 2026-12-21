# Daily Tracker for Flutter

Daily Tracker helps people organize daily activities under separate profiles within one account. A **profile event** defines a schedule. **Today's entry** is the activity a person can start, complete or omit after check-in. Keeping those records separate lets someone change today's plan without rewriting the schedule.

- [Business rules](docs/BUSINESS_RULES.md) covers the intended experience.
- [Roadmap](docs/ROADMAP.md) separates current gaps from future enhancements.
- [Agent instructions](AGENTS.md) maps frontend changes to their owners and checks.

## Run in the host

1. Use the Flutter End to End workspace and its FVM pin. This private [Flutter package](pubspec.yaml) requires access to the submodule, shared Core and UI Kit, and a configured development service.
2. Check that the host workspace includes the package and that the Daily Tracker entry bridge selects the private implementation. A checkout alone does not enable it. The public stub is intentional. Coordinate any enablement change with the host owner.
3. In an enabled workspace, run `fvm flutter pub get` at the host root. Start the configured development variant from the host and open Daily Tracker. Use a development account and synthetic records.
4. Select or create a profile, check in, then open Events. Create a task due today and check the dashboard. If the list is stale, re-enter the dashboard and see the [refresh issue](docs/ROADMAP.md#dashboard-refresh).

Keep connection settings and credentials out of examples and logs.

## Follow a journey

The package uses a hybrid layout. Five presentation areas share domain concepts and data access. Cubits from Flutter BLoC manage presentation state. GetIt wires dependencies at feature entry.

| Area | Start here | Responsibility |
| --- | --- | --- |
| Authentication | [Login](lib/features/authentication/login_page.dart) | Registration and sign-in |
| Profiles | [Profile selection](lib/features/profiles/presentation/profiles_page.dart) | Create and select a profile |
| Dashboard | [Dashboard page](lib/features/dashboard/presentation/page/daily_tracker_dashboard.dart) | Check-in, daily content, events and settings |
| Profile events | [Events view](lib/features/profile_events/presentation/profile_events.dart) | Scheduled definitions and their order |
| Today’s events | [Daily list](lib/features/today_events/presentation/today_events_page.dart) | Tasks, action checklists, elapsed time and progress |

The [router](lib/core/daily_tracker_router_module.dart) chooses the destination. The [entry wrapper](lib/core/daily_tracker_wrapper_page.dart) registers dependencies and loads initialization state before providing the journey Cubits.

For example, [CheckInStatusCubit](lib/features/dashboard/presentation/cubit/check_in_status_cubit.dart) calls a [check-in use case](lib/domain/usecases/check_in) and emits the day's events on success. The dashboard passes them to the daily list. [TodayEventsCubit](lib/features/today_events/presentation/cubit/today_events_cubit.dart) groups entries and submits status changes. The profile event editor has its own Cubit, so updating that list alone does not refresh the dashboard.

## Verify changes

Run `fvm flutter analyze` in the package with workspace dependencies resolved. Exercise the affected flow in the enabled host and run relevant tests where available. Verify profile isolation, error recovery and repeated entry. Report any untested device or service behavior. See the [verification checklist](AGENTS.md#verification).
