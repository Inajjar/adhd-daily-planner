# App Store listing — v1.1

Copy each block into App Store Connect → your app → version 1.1 → English (U.S.).
Character limits are checked: name ≤ 30, subtitle ≤ 30, promotional text ≤ 170, keywords ≤ 100.

---

## App name (30) — chosen: Option A (Tidyhead)
Based on real App Store search suggestions (Nov 2026): "adhd planner" is the #1 suggestion,
followed by "adhd timer", "adhd task manager", "adhd to-do", "adhd focus", "adhd routine",
"adhd organizer", "brain dump", "visual planner". Today the app ranks only for the exact phrase
"adhd daily planner" (#14) and is not in the top 190 for "adhd planner".

Option A — CHOSEN (brand + keywords; "Tidyhead" had no App Store matches):
```
Tidyhead: ADHD Planner & Timer
```
Option B — keep the current identity, better keywords:
```
ADHD Planner & Focus Timer
```

## Subtitle (30)
```
Brain Dump, To-Do & Routines
```

## Promotional text (170)
Can be changed any time without a new review.
```
Too much in your head? Dump it all, get a short plan, and start with just one small task. Now with gentle daily reminders and a focus timer that keeps running.
```

## Keywords (100)
No spaces after commas. Words already in the name/subtitle are left out on purpose (Apple indexes them already).
Apple combines words across name, subtitle and keywords: "adhd" + "organizer" → "adhd organizer",
"focus" + "timer" → "focus timer", "visual" + "planner" → "visual planner", and so on.

With option A (Tidyhead):
```
focus,task,manager,organizer,reminder,tracker,tools,visual,calendar,habit,executive,function,ai,add
```
With option B (ADHD Planner & Focus Timer):
```
task,manager,organizer,reminder,tracker,tools,visual,calendar,habit,executive,function,ai,add,daily
```

## Description
```
Too many thoughts, not enough start? Tidyhead turns mental clutter into one clear next step.

Write down everything on your mind. The app turns it into a short, doable plan for today, so you can stop planning and start doing.

HOW IT WORKS
• Brain dump: type everything that's in your head, in any order.
• Get a plan: your thoughts become a short list of small tasks with time estimates.
• Start with one: tap Start and a full-screen focus timer keeps you on a single task.
• See progress: check off tasks and watch your day fill up.

BUILT FOR ADHD BRAINS
• Short lists, not endless to-dos
• Small tasks with clear time estimates
• Focus Mode timer that keeps counting even if you switch apps
• A notification when your focus session ends
• Gentle daily reminder at the time you choose
• Routines you can load into your day with one tap
• Simple stats: tasks done and minutes focused

PREMIUM (OPTIONAL)
Unlock AI help when you need it most:
• AI priority suggestions from your brain dump
• Micro-steps that break big tasks into tiny first actions
• Daily AI plan matched to your energy level
• Overwhelm & Emergency Mode: one task, one tiny step
• Auto-rescheduler for unfinished tasks
• Unlimited routines and brain dumps

SUBSCRIPTION INFORMATION
Tidyhead Premium is available as a monthly ($5.99) or yearly ($39.99) auto-renewing subscription, each with a 3-day free trial. If you don't cancel at least 24 hours before the trial ends, the subscription starts and is charged to your Apple ID. Payment is charged to your Apple ID at confirmation of purchase. The subscription renews automatically unless cancelled at least 24 hours before the end of the current period. You can manage or cancel your subscription in your App Store account settings.

Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://adhd-daily-planner-d0fc6.web.app/privacy.html

Tidyhead is a productivity tool and is not a medical device. It does not diagnose or treat ADHD.
```

## What's New in this version
```
• New: gentle daily reminder — choose the time in Settings
• Focus timer now keeps counting when you leave the app, and notifies you when the session ends
• Fixed: the selected option in onboarding was hard to see
• Fixed: the keyboard no longer covers your plan after a brain dump
• Faster, more reliable AI features for Premium users
• Stability improvements
```

---

## Screenshots
Already uploaded to version 1.1 (iPhone 6.9", 1320 × 2868). Apple scales them for smaller iPhones.
1. 01_braindump.png — "Too much in your head?"
2. 02_plan.png — "Get a short plan back"
3. 03_today.png — "Know what to do first"
4. 04_overwhelmed.png — "Stuck? Start really small"
5. 05_focus.png — "One task. One timer."
6. 06_routines.png — "Routines in one tap"

To regenerate: `store/capture_screenshots.sh` (simulator capture), then
`python3 -I store/render_screenshots.py`.
