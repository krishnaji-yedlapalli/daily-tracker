# Daily Tracker frontend roadmap

Use alongside the [business rules](BUSINESS_RULES.md). These observations come from product discussion and Flutter source inspection. Reproduce each issue before implementation.

## Dashboard refresh

After check-in, creating an event due today updates the profile list, but the dashboard can stay stale until re-entry. The service already adds today's entry according to the product walkthrough. [ProfileEventsCubit](../lib/features/profile_events/presentation/cubit/profile_events_cubit.dart) emits the updated profile list separately from [TodayEventsCubit](../lib/features/today_events/presentation/cubit/today_events_cubit.dart).

Verify that a successful create displays exactly once for the active profile without navigation or another create request. A future-dated event must stay off today's dashboard.

## Daily editing

[Action buttons](../lib/features/today_events/presentation/widgets/selected_event_actions.dart) disable editing for completed and skipped entries but still permit it while running. Restrict editing to pending entries. Verify that the [daily editor path](../lib/features/today_events/presentation/widgets/today_events.dart) changes only today's copy.

## Cutoffs

- The [list item](../lib/features/today_events/presentation/widgets/event_list_item.dart) currently uses orange before cutoff. The requested pre-cutoff color is light red. Verify transitions on an idle screen.
- The [daily Cubit](../lib/features/today_events/presentation/cubit/today_events_cubit.dart) polls every minute within a ten-minute window after cutoff. Reloading clears announcement tracking, so warnings may repeat. Check refresh, profile switch and status changes while speech is pending.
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

Check automatic midnight reset, expired-session routing and saved selection cleanup in a running host. The [router](../lib/core/daily_tracker_router_module.dart) checks stored preferences during entry. Presence alone does not establish token validity.
