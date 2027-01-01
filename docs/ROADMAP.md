# Daily Tracker frontend roadmap

Use alongside the [business rules](BUSINESS_RULES.md). These observations come from product discussion and Flutter source inspection. Reproduce each issue before implementation.

## Dashboard refresh

After check-in, creating an event due today updates the profile list, but the dashboard can stay stale until re-entry. The service already adds today's entry according to the product walkthrough. [ProfileEventsCubit](../lib/features/profile_events/presentation/cubit/profile_events_cubit.dart) emits the updated profile list separately from [TodayEventsCubit](../lib/features/today_events/presentation/cubit/today_events_cubit.dart).

Verify that a successful create displays exactly once for the active profile without navigation or another create request. A future-dated event must stay off today's dashboard.

## Daily editing

[Action buttons](../lib/features/today_events/presentation/widgets/selected_event_actions.dart) disable editing for completed and skipped entries but still permit it while running. Restrict editing to pending entries. Verify that the [daily editor path](../lib/features/today_events/presentation/widgets/today_events.dart) changes only today's copy.

## Cutoffs

- The [list item](../lib/features/today_events/presentation/widgets/event_list_item.dart) currently uses orange before cutoff. The requested pre-cutoff color is light red. Verify transitions on an idle screen.
- Announcements now follow one dashboard visit. The [daily page](../lib/features/today_events/presentation/today_events_page.dart) starts them when it appears and stops them when it is removed. The [daily Cubit](../lib/features/today_events/presentation/cubit/today_events_cubit.dart) checks at each minute boundary and once on entry, with no upper time limit, so an already overdue pending task is announced once. Rebuilds and list refreshes do not repeat a warning. Verify the following in a running host:
  - Rapid rebuilds, such as the dashboard clock, never repeat a warning.
  - Re-entering the dashboard or logging in again repeats it.
  - Changing profile or logging out stops speech.
  - Starting, completing or skipping a task while its warning is queued suppresses it.
  - Several overdue tasks speak one at a time, in cutoff order.
- Limits: the already-announced list lives in memory and resets on app restart. Checks compare time of day only, so midnight rollover is not handled. Speech depends on the device's text-to-speech support, which is unverified on Linux and Raspberry Pi.
- The planned enhancement will allow multiple cutoffs per task. Each uses its own warning, falling back to the first cutoff's message. If neither exists, remain silent. Suppress later announcements once the task leaves pending status.

## Carryover rules for future implementation

- Offer a carryover toggle. Default it on for custom-date tasks and respect manual disabling.
- Carry eligible pending or in-progress work forward in normal sequence. Preserve the original start time of a running task. Never carry completed or omitted entries.
- When the same event is already scheduled on the destination day, show one scheduled entry. Daily tasks need no duplicate.
- After missed check-ins, include eligible custom-date, weekend, fortnightly, monthly and yearly work, including items due on missed days. Exclude missed daily and every-other-day occurrences.
- An unfinished custom-date task continues until completion or omission. For example, a Tuesday task can appear on Thursday after two missed check-ins without jumping to the top.

## Other planned enhancements

| Area | Desired outcome |
| --- | --- |
| Events | Allow creation before check-in. Reflect profile reordering immediately on the active dashboard. |
| Profiles | Support renaming while maintaining uniqueness, additional profile details and optional PIN protection. |
| Archive | Deactivate the profile for three months, reserve its name and notify the user before expiry. |
| Restore | Preserve event definitions and past activity. Require a fresh check-in even on the same day. Carry nothing forward from before or during archival. |
| Expiry | Permanently remove the archived profile and associated data after three months, then release its name. |
| Offline access | Plan local storage and later synchronization separately. Agree on permitted offline actions and recovery before implementation. |

## Verification before promising support

The dashboard now resets to check-in automatically once the local calendar day changes: the [check-in Cubit](../lib/features/dashboard/presentation/cubit/check_in_status_cubit.dart) watches for this once a minute while checked in, via [MidnightResetWatcher](../lib/features/dashboard/presentation/cubit/midnight_reset_watcher.dart), and also re-checks immediately when the app resumes from the background. The reset clears today's cached events and leaves the selected profile and the full event schedule untouched. Verify in a running host:
- Leaving the dashboard open and checked in past a device-clock midnight flips it to check-in within a minute, with no navigation away from the dashboard.
- Backgrounding the app while checked in, advancing the device clock, and resuming shows the check-in view immediately.
- Checking in again afterward loads the new day's events normally.
- Switching profiles does not leave a stale watcher running against the previous profile's day.

Still to verify: expired-session routing and saved selection cleanup in a running host. The [router](../lib/core/daily_tracker_router_module.dart) checks stored preferences during entry. Presence alone does not establish token validity.

## Analytics

[DailyTrackerAnalytics](../lib/core/analytics/daily_tracker_analytics.dart) wraps the app-wide Firebase Analytics service for this feature. Screen views for all four routes were already automatic via the host's `AnalyticsRouteObserver`; this adds custom events and user identification, both previously unused anywhere in the host.

- **Identity**: login sets Firebase's user id to the Daily Tracker account id. Selecting a profile sets a `profile_id` user property. Logout clears both. Every other event also carries `profile_id` as a parameter when a profile is selected.
- **Events logged**: `dt_login`, `dt_sign_up`, `dt_logout`, `dt_profile_created`, `dt_profile_selected`, `dt_check_in` (with an `event_count` parameter), `dt_event_created` / `dt_event_updated` / `dt_event_deleted` (with an `event_type` parameter), `dt_task_started` / `dt_task_completed` / `dt_task_skipped` (with an `event_type` parameter).
- **Privacy rule**: no event parameter or user property ever carries an email, a name, or any free text a user typed (profile name, event title, description, warning message). Only internal ids, event types and counts are logged.
- **Limits**: analytics collection is disabled outside release builds (`FirebaseAnalyticsServiceImpl.initialize` only enables it in `kReleaseMode`), so none of this is observable in a debug run. Confirming events and user properties actually reach the Firebase console requires a release build against a real project, which hasn't been done yet.
