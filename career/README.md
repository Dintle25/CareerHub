# PART 1 — WRITTEN DECISIONS

## Question 1 — Nullability decisions

| Field         |  Decision    | Domain justification                                                                |
|---------------|--------------|-------------------------------------------------------------------------------------|
| title         | non-nullable | A company never posts a job with no name. Job seekers need a title to know what the job is.                                                                                                              |
| company       | non-nullable | A listing always comes from one company account. It cannot exist without a company. |
| location      | nullable     | A job can be fully remote, or the employer may not have picked a location yet while still  drafting.                                                                                                     |
| salary        | nullable     | An employer may choose not to disclose salary, to keep room for negotiation or by company policy.                                                                                                      |
| closingDate   | nullable     | Some jobs stay open until filled and never get a closing date.                      |
| description   | nullable     | An employer may save a listing as a draft before writing the full description.      |
| employmentType| nullable     | While drafting, the employer may not have decided yet between full-time, part-time, or contract.                                                                                                         |
| isOpen        | non-nullable | A listing always has one clear current state: it is either open or not. There is no "unknown" state.                                                                                                     |

### Most dangerous field to forget a null check on

**Salary** is the most dangerous. If a developer forgets to check for null and just prints the number, an empty
salary could show up as **"R0"** or **"R0 per month"** on screen. This tells the job seeker the job pays nothing,
which is false and could stop someone applying for a real, paid job. A missing location or closing date just looks
incomplete, but a wrong salary actively misleads the user about money.

## Question 2 — The salary type decision

**Chosen type: `double?`**

A real backend stores salary as a number, not as text, because the database and any future feature (filtering jobs
by salary range, sorting by highest pay, running salary statistics) all need to do math on it. A string like
"R30 000 – R45 000 per month" cannot be sorted or compared correctly. So the CareerHub API will most likely return
a plain number field (or `null`) for salary, not a pre-formatted sentence.

On screen, the raw number is never shown as-is. The UI layer formats it at display time, for example turning
`35000.0` into `"R35 000 per month"`. This keeps formatting (currency symbol, spacing, "per month" text) separate
from the data itself, so it can change without touching the model.

When a company marks a job as confidential, `salary` is simply `null`. The model does not need a separate flag for
"confidential" — the app can just check `if (salary == null)` and show "Salary not disclosed" instead of a number.

## Question 3 — Status representation

**Chosen approach: `String status` field**

**Main limitation:** a `String` gives no safety at all. Nothing stops a typo like `"Actve"` or a made-up value like
`"Pending"` from being stored. The compiler cannot check that every possible status has been handled, so a bug can
easily slip through untested.

**Better tool (Week 2, Day 2): `enum`**

An `enum` is better because the compiler only allows the exact values you define (`Active`, `Closed`, `Draft`,
`Expired`), and a `switch` on an enum must handle every case, so a missing case is caught at compile time instead
of causing a bug in production.

## Question 4 — Named constructor justification

**`JobListing.draft(...)`** — An employer starts filling in a new job posting and saves it before it is finished
(no description yet, no closing date yet, not visible to job seekers). The default constructor cannot represent
this safely, because it would force the employer to invent fake values just to satisfy required fields for a job
that is not actually ready to publish.

**`JobListing.expired(...)`** — When a job's closing date passes, the system needs to turn it into a closed listing
automatically. The default constructor lets `isOpen` and `closingDate` be set to *any* combination, including an
invalid one like `isOpen: true` with a closing date in the past. The `expired` constructor guarantees `isOpen` is
always `false` whenever a listing is created this way, so that invalid state can never happen.

## OUTPUT
JobListing(title: Junior Flutter Developer, company: Nova Digital, location: Bloemfontein, Free State, salary: R35 000 per month, employmentType: Full-time, isOpen: true, closingDate: 2026-07-22, canApply: true)
JobListing(title: Backend Intern, company: Kopano Systems, location: Not specified, salary: Market-related, employmentType: Not specified, isOpen: true, closingDate: No closing date, canApply: true)
JobListing(title: Sales Consultant, company: Retail Plus, location: Johannesburg, Gauteng, salary: Market-related, employmentType: Full-time, isOpen: false, closingDate: 2026-07-03, canApply: false)
JobListing(title: Remote Customer Support Agent, company: CloudDesk, location: Remote, salary: Market-related, employmentType: Part-time, isOpen: false, closingDate: No closing date, canApply: false)

canApply -> full: true, minimal: true, closed: false, remoteDraft: false
displaySalary -> full: "R35 000 per month", minimal: "Market-related"

## MANUAL VERIFICATION
1. No salary → "Market-related": job 2 (Backend Intern) has salary: null, so displaySalary returns
"Market-related" and that's exactly what the card prints — never "null".

2. No closing date → no closing date line: job 2 has closingDate: null, so the
if (job.closingDate != null) block never runs — no "Closes: " row appears at all.

3. Closed job looks different: job 3 (Sales Consultant) has isOpen: false (via .expired), so
canApply is false and the chip renders red and says "Closed", while the other cards show a green "Open" chip.

4. Remote job's location renders correctly: job 4 has location: 'Remote', so the card shows 📍 Remote.

5. Hot reload updates the card: because _jobs is a static hardcoded list and JobCard is a plain
StatelessWidget that reads straight from the JobListing passed to it, changing isOpen: true to
isOpen: false on job 1 in home_screen.dart and hitting hot reload should flip that card's chip to red/"Closed"
without restarting the app, since hot reload re-runs build() with the new source but keeps the app's state.

## Reason for color,  ColorScheme.fromSeed()
I chose teal because it reads as trustworthy and calm rather than flashy, which fits a platform people use to make serious career decisions

## 1.2 --------------------------------------------------------------------------------------------------------
# Assignment 1.2 — Part 1: Written Decisions

## Question 1 — Why the Column + ListView code crashes

`Scaffold.body` gives its child a bounded height, so a `ListView` alone works fine there. But a `Column` gives its
children **unbounded** height by default. `ListView` needs a real number to size its scroll area, so with infinite
height it crashes.

**Fix:** wrap the `ListView.builder` in **`Expanded`**, so the `Column` gives it the remaining bounded space.

## Question 2 — The grid cell problem

**2a. Card content**
- Required: title, company, status chip, salary line
- Conditional: location, employment type, closing date
- Height: ~100px minimum, ~180px maximum

**2b. `childAspectRatio`**
At 600px wide with 2 columns, each cell ≈ 280px wide. I chose 160px tall (a bit above the minimum).
`childAspectRatio = 280 ÷ 160 ≈ 1.75`

**2c. Full card in a small cell**
Content overflows — Flutter shows yellow/black stripes and may hide info like the closing date. Not acceptable.
Better fix: limit text to `maxLines` + ellipsis, or use a staggered grid so each card keeps its natural height.

## Question 3 — Dark mode breakage audit

| Hardcoded colour | Used for | Replace with | Why |
|---|---|---|---|
| `Colors.black87` | company text | `colorScheme.onSurfaceVariant` | Secondary text on the card surface |
| `Colors.black54` | location, employment type | `colorScheme.onSurfaceVariant` | Same — supporting text |
| `Colors.black45` | closing date | `colorScheme.onSurfaceVariant` | Same — muted meta text |
| `Colors.green.*` | Open chip | `colorScheme.tertiary*` | M3 has no "success" role; `tertiary` is the standard stand-in |
| `Colors.red.*` | Closed chip | `colorScheme.error*` | "Closed" = unavailable, which is exactly what `error` represents |

Title text and the `Card` background already use theme defaults, so they're fine.

## Question 4 — The extraction decision

**Chosen: the status chip (`_StatusChip`)**

1. **Single responsibility** — "shows open/closed status"
2. **Reused elsewhere** — likely needed on a job detail screen or employer view too
3. **Testable alone** — only needs one `bool`

All three are satisfied.

**Cost of not extracting:** the chip markup would be copy-pasted everywhere, harder to update consistently, and
harder to test without dragging in the rest of the card.

## Screenshots
<img width="1366" height="768" alt="Screenshot (198)" src="https://github.com/user-attachments/assets/1339ae51-eb4a-4f4e-88ec-5c3c1c55e0b2" />

<img width="1366" height="768" alt="Screenshot (195)" src="https://github.com/user-attachments/assets/242f1e6d-9575-4ccb-bd0d-477d4fadd3aa" />

<img width="1366" height="768" alt="Screenshot (196)" src="https://github.com/user-attachments/assets/177fe76f-a602-46cc-85fc-0ca5992d458c" />


## 1.3-------------------------------------------------------------------------------------------------
# Assignment 1.3 — Part 1: Written Decisions
_Date: 2026-07-11_

## Question 1 — `ref.watch` vs `ref.read`

`ref.watch` tells Riverpod "rebuild this widget whenever this value changes." That's exactly what `build()` needs,
so the UI stays in sync. `ref.read` just grabs the current value once, with no rebuild link — that's what a
callback like `onSelected` needs, because it only runs once when tapped, it doesn't need to "watch" anything.

If you use `ref.read` inside `build()`, the widget reads the value once and never updates again — the UI looks
frozen even after the state changes. If you use `ref.watch` inside a callback, Riverpod throws an error, because
`watch` is only allowed while building.

## Question 2 — Picking the right provider

- **Full job list (async, with delay):** `FutureProvider` — it loads once and returns a `Future`, which is exactly
  what this provider type is for.
- **Selected filter label:** `StateProvider<String>` — it's one simple value that changes when a chip is tapped.
- **Filtered list:** a plain `Provider` — it's just calculated from the other two, so it doesn't need its own state.

**If someone stores the filtered list in its own `StateProvider` and updates it manually:** that's a
**stale-state (sync) bug**. Example in CareerHub: the jobs finish loading from the network, but the developer
forgot to also refresh the filtered list in that code path — so the user taps "Remote" and still sees old or wrong
results until something else happens to trigger a manual update.

## Question 3 — `AsyncValue` and the UI

- **Loading:** show a spinner — tells the user something is happening, instead of a blank screen.
- **Error:** show an error message (with a retry option) — tells the user what went wrong, instead of failing
  silently.
- **Data:** show the job list.

**Fourth check inside the data case:** whether the list is **empty**. If you forget it, the user just sees a blank
screen and thinks the app is broken. Fix: check `if (list.isEmpty)` and show a friendly "No jobs found" message
instead.

## Question 4 — What the existing test will break

**Failure 1 — caused by `ConsumerWidget`:** the test pumps `HomeScreen` without a `ProviderScope`. Once
`HomeScreen` becomes a `ConsumerWidget`, Riverpod needs a `ProviderScope` above it or the test crashes with
"no ProviderScope found." **Fix:** wrap the widget under test in `ProviderScope(child: MaterialApp(home:
HomeScreen()))`.

**Failure 2 — caused by async loading:** the test checks for job cards right after `pump()`, but the jobs provider
returns a `Future`, so the first frame is still in the loading state — no cards exist yet. **Fix:** call
`await tester.pumpAndSettle()` after pumping, so the fake async clock runs forward until the `Future` resolves
before the test checks anything.

## 1.4---------------------------------------------------------------------------------------------------------------------------------------------
# Assignment 1.4 — Part 1: Written Decisions
_Date: 2026-07-13_

## Question 1 — Route tree

| Path        |     Screen | Inside or outside the shell                                   |
|-------------|------------|---------------------------------------------------------------|
| `/jobs`     | Job list   | Inside (tab 1, NavigationBar visible)                         |
| `/saved`    | Saved jobs | Inside (tab 2, NavigationBar visible)                         |
| `/profile`  | Profile    | Inside (tab 3, NavigationBar visible)                         |
| `/jobs/:id` | Job detail | Outside (full screen, no NavigationBar), nested under `/jobs` |

**Is job detail inside or outside the shell?** Outside — full screen, no NavigationBar.

**Why:** reading a job and deciding to apply is one focused task. Showing the bottom tabs would tempt the user to
jump to another tab mid-read and lose their place. **Real app example:** Indeed's app does the same thing — tapping
a job opens a full-screen detail page with just a back arrow, no bottom tabs, until you go back to the list.

**URL when the app first opens:** `/jobs`
**URL when reading the third job's detail:** `/jobs/3`

**Back button from the detail screen:** pops back to `/jobs`, and the list keeps its scroll position and filter,
since the list screen was never destroyed — the detail was just pushed on top of it.

**Back button after opening `/jobs/3` directly from a notification:** it should land on `/jobs` (the list), not
close the app. My route tree supports this because `/jobs/:id` is nested under `/jobs`, so GoRouter builds the
list screen underneath automatically, even on a direct deep link — there's always something to go back to.

## Question 2 — `context.go` vs `context.push`

a) **Tap a job card → detail slides in:** `context.push()`. The user expects back to return to exactly where they
   were on the list.

b) **Tap the "Saved" tab:** `context.go()`. Switching tabs should replace the current location, not stack up —
   back shouldn't need several taps just to undo tab switches.

c) **"Log Out" button:** `context.go()` to the login screen. This replaces the whole stack, so back can never
   return to authenticated screens after logging out.

d) **"Browse Similar Roles" button:** `context.go()` to the filtered jobs list.
   **The wrong choice would be `context.push()`.** If the user taps "Browse Similar Roles" from several different
   job details in a row, each tap would push another full list screen on top of the last one. Back would then take
   many presses to actually leave, and the same list screen would appear stacked multiple times.

## Question 3 — Why IDs, not list index, in the URL

Using list position as the URL breaks because the same index can point to a different job depending on the
current filter or sort.

**Scenario 1 (Assignment 1.3 filters):** with "Remote" selected, index `2` is the CloudDesk job. Switch to "All",
and index `2` is now a different job.

**Scenario 2 (sorting):** sorted A–Z, index `0` is "Backend Intern". Switch to Z–A, index `0` is now a different
job — same URL, different job.

**Notification scenario:** a position-based URL only works if the filter, sort, search, and job list are exactly
the same both when the notification was sent and whenever it's tapped — possibly days later, maybe after a
restart. That can't be guaranteed, since the user can change filters anytime and the job list can change on the
server. A real `id` doesn't have this problem — it always points to the same job.

## Question 4 — What the test will break, and why

**`MaterialApp` → `MaterialApp.router`:** the screen is now built through GoRouter's `Router`/`Navigator` layers
first, so it isn't ready on the very first pump — the test needs an extra `pumpAndSettle()` for the router to
resolve the route before the real screen mounts.

**Where does the test land?** With `initialLocation: '/jobs'`, it starts on the jobs list — which still matches
what the test expects. It just needs `pumpAndSettle()` to cover two async steps now instead of one: the router
resolving, and the jobs provider's loading delay. No change to what the test expects, just one more settle.