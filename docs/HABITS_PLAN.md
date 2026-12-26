# Habit Tracker Plan

Adds a **Habits** tab: each habit is a card with a check button, a streak, and a grid of
small day squares. Architecture and conventions follow [PLAN.md](PLAN.md) and `CLAUDE.md`.

## 1. What the user gets

- **Habits tab**: one card per habit with emoji, name, "Streak: 3", a check button for
  today, and the day grid.
- **Day grid**: one column per week, Monday at the top, newest week on the right. Filled =
  done, faint = missed, outlined = today, blank = future. Month names above, thin lines
  between months.
- **Add / edit / delete**: name, emoji, color. Delete asks to confirm.
- **Detail screen** (tap a card): statistics, a chart, and a month calendar for correcting
  past days.
- Habits are included in JSON backups.

**Not in this version** (the reference app has them): measured habits ("Замер"), weekly goals
("Неделя"), category filter chips, reminders, reordering, archiving. See §7.

## 2. Rules

| Rule | Decision |
|---|---|
| Frequency | Every habit is daily, done or not done. |
| Current streak | Consecutive done days ending today. If today isn't checked yet, count from yesterday, so the streak doesn't read 0 every morning. It drops to 0 after a full missed day. |
| Best streak | Longest run of consecutive done days ever. |
| Completion rate | Done days ÷ days in the last 30. A newer habit counts only from its first day (creation or first done day, whichever is earlier). |
| Past days | Can be checked or unchecked on the detail screen. Streaks are always recalculated, never stored. |
| Future days | Can't be checked. |
| Month of a week column | The month of its Monday. |

These rules match the reference screenshot: "Duo" was last missed on Thu 26 Nov, and 27 Nov
to 25 Dec is 29 days, the streak it shows. That becomes a test case.

## 3. Data

```dart
class Habit {
  String id;                // UUID v4
  String name;
  String emoji;
  int color;                // ARGB, like AppSettings.labelColors
  Set<DateTime> doneDays;   // local midnights, like the calendar's day keys
  DateTime createdAt;
  DateTime updatedAt;
}
```

- New Hive box `habits` (key = id, value = JSON string), next to `tasks` and `settings`.
  Existing data needs no conversion.
- Days are saved as `"2026-12-25"`, without time or zone, so travelling never moves a check
  to another day.
- Done days live inside the habit: deleting a habit removes its history in the same write. A
  year of checks is about 5 KB.

## 4. Files

| Layer | New | Changed |
|---|---|---|
| `core/` | `utils/streaks.dart`, `utils/habit_grid.dart` | `utils/date_utils.dart` (day stepping, day key), `theme/app_colors.dart` (`habitPalette`) |
| `data/` | `models/habit.dart`, `repositories/habit_repository.dart` | `db/hive_setup.dart`, backup model, codec and merge, `settings_repository.dart` |
| `providers/` | `habits_provider.dart`, `today_provider.dart` | `repository_providers.dart`, `backup_provider.dart` |
| `ui/habits/` | `habits_screen.dart`, `habit_card.dart`, `habit_editor_sheet.dart`, `habit_detail_screen.dart`, `habit_month_calendar.dart`, `habit_chart.dart` | |
| `ui/widgets/` | `habit_grid_view.dart`, `habit_check_button.dart` | `tag_color_picker.dart` (accept a palette, hide "Default color") |
| `ui/shell/` | | `home_shell.dart` (fifth tab) |

Reused as is: `EmptyState`, `GradientFab`, `GradientButton`, `showConfirmDialog`,
`LabelColors.onColor`. No new packages.

## 5. Phases

Each phase ends with `flutter analyze` clean and all tests passing.

### H1: Day math
- [x] `AppDates`: `addDays` (by calendar fields), `mondayOf`, `dayKey` / `parseDayKey`.
- [x] Fix `AppDates.daysFrom`: it divides elapsed hours by 24, so where clocks change, the day
      after a 23-hour day counts as "today". Compare dates in UTC instead.
- [x] `streaks.dart`: `Streaks.current`, `best`, `completionRate`, `byMonth`.
- [x] `habit_grid.dart`: `HabitGrid.build(today:, weeks:)` returns week columns and month spans.
- [x] Tests: today unchecked, gaps, month/year/leap-day boundaries, the 29-day "Duo" case.

### H2: Storage and state
- [x] `Habit` with `copyWith`, `==`, JSON round-trip; bad input throws `FormatException`.
- [x] `habits` box in `HiveBoxes`; update `test/helpers/test_hive.dart`.
- [x] `HabitRepository`, mirroring `TaskRepository` (skips corrupt entries).
- [x] `HabitsNotifier`: `add`, `edit`, `delete`, `toggleToday`, `toggleDay` (ignores future days).
- [x] `todayProvider`: refreshed when the app returns to the foreground and on every check.
- [x] Tests: model, repository, notifier with a fixed clock.

### H3: Habits tab
- [ ] `HabitGridView`: one `CustomPainter` for all squares, as many weeks as the width fits,
      and one spoken summary for screen readers.
- [ ] `HabitCheckButton`: at least 48×48, outlined → filled with a check, no touch effect.
- [ ] `HabitCard`, `HabitsScreen` with empty state and "New habit" button.
- [ ] `HabitEditorSheet`: name (required), emoji presets, color.
- [ ] Fifth tab, order: Board · Calendar · **Habits** · Messy Can · Settings.
- [ ] Tests: create, check/uncheck updates streak and grid, edit, delete, five-tab shell test.

### H4: Backup
Ships in the same release as H3, so no habit data exists without a backup.
- [ ] JSON gains a `habits` list; schema version 1 → 2. Version 1 files still import, and older
      app versions refuse version 2 files instead of silently dropping habits.
- [ ] `ensureSchema` moves the stored version from 1 to 2 (it only handles first run today).
- [ ] **Restore**: replaces habits only if the file contains them. CSV and version 1 files leave
      habits alone, as CSV already does with settings. The confirm text says so.
- [ ] **Merge**: newer `updatedAt` wins for name, emoji and color; done days from both sides are
      combined, so no check is lost. Downside: a day unchecked on one side can come back.
- [ ] Import preview and backup screen show habit counts; the CSV description says "no habits".
- [ ] Tests: round-trip, version 1 import, restore without habits, merge.

### H5: Detail screen and visualization
- [ ] Four numbers: current streak, best streak, total days, 30-day completion.
- [ ] Day grid scrolling sideways over the past year, opening at the newest week.
- [ ] Bar chart of done days per month, last 6 months, in the habit's color.
- [ ] `HabitMonthCalendar` (`table_calendar`): tap a past day to check or uncheck it.
- [ ] Edit and delete in the app bar.
- [ ] Tests: numbers, correcting a past day changes the streak, future days ignored.

### H6: Finish
- [ ] Check light and dark themes, large text, and a 360 dp wide phone on an emulator.
- [ ] Update `docs/GLOSSARY.md`, `docs/PLAN.md` and `CLAUDE.md` (new `ui/habits/` folder).

## 6. Risks

1. **Squares are too small to tap** (about 14 dp; a comfortable target is 48 dp). The card's
   grid is display-only; past days are corrected on the month calendar.
2. **Midnight**: with the app left open overnight, the card can show yesterday as today until
   the app is reopened or a habit is checked. The check itself always lands on the real date.
3. **Five tabs** is the most a bottom bar should hold, and "Messy Can" may be tight on narrow
   phones. H6 checks this.
4. **Pale colors**: several `labelPalette` colors (cream, peach) vanish on white. Habits get
   their own 8 colors, tested for at least 3:1 contrast on both themes.
5. **Look**: the layout follows the screenshot, the styling stays this app's (pastel gradient,
   both themes). The neon glow is not copied.

## 7. Later

Weekly goals (e.g. 3× a week, needs its own streak rule) · measured habits (e.g. 2 L of water) ·
category filter · reminders (needs a notifications package and permission) · reorder / archive ·
home-screen widget.

"Enable repeating task" in `alty_todo.md` stays a separate feature: a repeating task creates
board cards, a habit only records days.
