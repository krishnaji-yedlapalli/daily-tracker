# Daily Tracker business rules

These are the agreed product rules. The [roadmap](ROADMAP.md) identifies implementation gaps and future behavior. This guide does not certify runtime behavior.

## Account and profiles

Register with any valid email address and password. Email verification is unnecessary for sign-in. Password reset is outside the current scope.

One login supports unlimited profiles. Each profile currently requires only a name, unique within the account. Anyone signed into that account can select a profile. Choose a profile and select Go to open its dashboard.

A valid session resumes the saved profile, or opens profile selection if none is saved. Expiry signs the user out. Logout clears the saved selection. Settings also allows switching profiles without signing out.

## Check-in

Check-in belongs to one profile and one device-local calendar day. A new profile can check in with no events. Check-in opens today's activities. Switching profiles uses the destination profile's own check-in status. At local midnight the open dashboard should automatically return to check-in. The dashboard has no previous-day browser.

## Profile events and daily entries

Create events after check-in. Define a title, description, start date and schedule. Scheduling terms include daily, every other day starting on the chosen date, weekends, fortnightly, monthly, yearly and a custom date and time. Verify available choices in the editor before promising support.

| Operation | Expected result |
| --- | --- |
| Create an event due today | Close the successful editor and show one daily entry immediately. |
| Edit or delete a profile event | Change the schedule while preserving today's existing entry. |
| Edit a pending daily task | Change only today's copy. |
| Reorder profile events | Save the profile sequence. Immediate dashboard reordering is planned. |

## Tasks and actions

Tasks begin pending in the configured order. Selecting one shows details and available actions.

| Action | Outcome |
| --- | --- |
| Start | Record the start time, show in-progress feedback and run the elapsed timer. |
| Complete directly | A pending task can finish without a timed start. |
| End | Record the end time and mark the running task completed. |
| Skip | Mark the task omitted for today. |

Completed and omitted tasks move below outstanding work. The next outstanding task advances in sequence. Only pending entries are editable. Multiple tasks can run concurrently. Switching profiles does not pause them. On return, elapsed time is the difference between now and the saved start time for an unfinished running task.

An action presents a checklist instead of a timer. For example, someone leaving home may select a laptop and charger while leaving sunglasses unchecked. Completing the action does not require every checkbox.

## Cutoffs

For a pending timed task, the intended warning color is light red in the ten minutes before cutoff and red after cutoff. Speak a configured warning only for the selected profile while the task is pending. Speak it once per dashboard visit, within moments of the cutoff minute starting. If the dashboard opens after the cutoff and the task is still pending, speak the warning once on entry. Logging in again or returning to the dashboard repeats it, but a screen refresh does not. When several tasks are overdue, speak their warnings one at a time in cutoff order. Once started, completed or omitted, suppress subsequent announcements, including a warning that is waiting to be spoken. Leaving the dashboard stops announcements. See [cutoff differences and planned extensions](ROADMAP.md#cutoffs).
