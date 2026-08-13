# Somio — Product Requirements

## Concept

> Usual mornings need no setup.

Somio remembers a person's normal wake-up routine. On the occasional day their schedule changes, they can change **only tomorrow's** alarm. That change expires automatically after the alarm, so the usual routine is never lost or left in the wrong state.

## Primary persona

An office worker who normally wakes at a fixed time on weekdays and a different time on weekends, but has occasional exceptions such as an afternoon start, an early meeting, or a day off.

They are tired before bed and do not want to manage a list of alarms. Their main anxiety is: “Did I set tomorrow correctly, and will I forget to change it back?”

## Problem to solve

The iPhone Clock app supports repeating alarms, but exception days require editing or enabling/disabling normal alarms. This creates a reset task and the risk of forgetting it.

Somio solves this by separating:

- a persistent **usual routine**
- a temporary **tomorrow-only override**

## MVP promise

1. A user sets their usual weekday and weekend wake-up times once.
2. Somio automatically selects the next applicable routine alarm.
3. When tomorrow is different, the user can replace it with a one-day alarm or skip it.
4. The home screen always states the next alarm and whether it is routine or temporary.
5. Once a temporary alarm has occurred, Somio returns to the usual routine automatically.

## MVP flow

### First use

1. Set weekday wake-up time.
2. Set weekend wake-up time.
3. Confirm sound and snooze defaults.
4. Grant required notification/alarm permission.

### Usual night

No action is required. The home screen, if opened, shows the next wake-up time, its source, and time remaining.

### Exception night

1. Tap “Change tomorrow only”.
2. Choose a time, or choose “No alarm tomorrow”.
3. Confirm the summary: tomorrow's time and the routine that will resume afterwards.

### After waking

The one-day change expires automatically. The following alarm follows the usual routine.

## MVP features

- Weekday and weekend routine times
- Automatic selection of the next routine alarm based on day of week
- One-day time override
- One-day skip
- Next-alarm status and origin (routine / one-day change)
- Alarm sound and snooze configuration
- Local persistence
- Clear permission and unavailable-state guidance

## Non-goals for MVP

- Calendar integration or calendar-event interpretation
- Multiple independently managed alarm lists
- Sleep tracking or Health integration
- Accounts, cloud sync, Apple Watch, widgets, or Shortcuts
- Music streaming, social features, and gamification

## Product principles

- Do not make the user decide or confirm a normal morning every night.
- Make an exception take only a few deliberate interactions.
- Never require the user to remember to restore the usual setting.
- Show exactly what will happen next; do not hide state behind a settings list.
- Prefer predictable, explainable behavior over speculative automation.
- Keep all initial data on device and minimize permissions.

## Platform direction

- iPhone-first
- Swift and SwiftUI
- Local-first persistence
- The implementation must accurately communicate iOS alarm/background limitations; no unsupported “guaranteed alarm” claims.
