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

## 2.1--------------------------------------------------------------------------------------------------------------------------------------
# Assignment 2.1 — Part 1: Written Decisions
_Date: 2026-07-14_

Based on the real `Job` and `Company` C# models from the CareerHub API.

## Question 1 — Why a DTO, not `fromJson` on the Job model

**Real API `Job` fields vs our Flutter `JobListing` fields:**

| API field     | Type      | Flutter field | Mismatch                                                                                        |
|---------------|-----------|---------------|-------------------------------------------------------------------------------------------------|
| `id`          | `Guid`    | `id`          | **Type mismatch** — our model uses `int`, the API sends a GUID string                           |
| `title`       | `string`  | `title`       | same name                                                                                       |
| `description` | `string`  | `description` | same name                                                                                       |
| `company`     | nested object (`{ id, name, description }`) | `company` (flat `String`) | **Shape mismatch**, not just a name — API sends an object, we store a string |
| `location`    | `string`  | `location`    | same name                                                                                       |
| `type`        |`JobType`enum| `employmentType` | different name, and enum vs `String?` |
| `salaryMin` / `salaryMax` | `decimal?` × 2 | `salary` (single `double?`) | two fields collapse into one |
| `closingDate` | `DateTime` (never null) | `closingDate` (`DateTime?`) | API always has it, our model treats it as optional |
| `isActive`    | `bool`    | `isOpen` | different name, same meaning |
| `postedAt`    | `DateTime` | *(not in our model at all)* | see below |

**Which Flutter files break if the API renames a field, with no DTO?**
- `company` → `job_card.dart`, `job_detail_screen.dart` (both read `job.company`)
- `employmentType` → same two files, plus `home_screen.dart` (filter matching)
- `isOpen` → `job.dart`'s own `canApply` getter, plus `job_status_badge.dart`, `job_card.dart`, `job_detail_screen.dart`

**How many files change if the API renames a field?**
- **With a DTO:** just the DTO's mapping — 1 place.
- **Without one** (`fromJson` directly on `Job`): the model field usually gets renamed too, to keep parsing clean
  — which then breaks every UI file listed above (2–4 files per field, depending on the field).

**Why the difference:** the DTO is the only thing that has to know the API's exact wording (`isActive`,
`salaryMin`/`salaryMax`, the nested `company` object). `Job` keeps names and shapes chosen for readable UI
code (`isOpen`, a single `salary`, a flat `company` string). The DTO absorbs API changes; without one, those
changes leak straight into the UI.

**Should the DTO capture fields the UI doesn't use yet?** Yes — for example `postedAt` isn't shown anywhere in
our UI today, but it costs nothing to add it to the DTO now. Six months from now, if we want a "Posted 3 days
ago" label on the card, it's already parsed and ready — no need to re-open the API contract and touch the
parsing layer again.

**One more thing this comparison caught:** our current `JobListing.id` is an `int`, but the real API's `Id` is a
`Guid`. That's not just a naming difference — it also affects our GoRouter setup from Assignment 1.4, since
`/jobs/:id` currently does `int.tryParse()` on the path parameter. Once we wire up the real API, `id` needs to
become a `String` (or a `Guid`-aware type) both on `Job` and in the router — this is something to fix when we
build the DTO in Part 2, not just a documentation note.

## Question 2 — Why the repository owns Dio, not the provider

**Classes that watch `jobsProvider` / `visibleJobsProvider` right now:**
- `visibleJobsProvider` itself watches `jobsProvider`
- `HomeScreen` watches `visibleJobsProvider`
- `JobDetailScreen` watches `jobsProvider` directly

**How many need to know where the data came from?** Zero — all three only care about getting a
`List<Job>`, not whether it came from HTTP, a database, or a hardcoded list.

**Switching from Dio to a different HTTP client:**
- **With a repository:** 1 file changes — the repository.
- **Without one** (Dio used directly inside `JobsNotifier`): today it's also 1 file, but as more notifiers are
  added and each touches Dio directly, that list grows with every one of them.

**Why the shorter list matters on a team:** fewer files touched means fewer merge conflicts — one person can
own the repository file while everyone else edits their own provider/widget files without stepping on each other.

## Question 3 — What `@riverpod` generates

**What is `_$JobsNotifier`?** A base class riverpod_generator creates from your hand-written `JobsNotifier`. It
lives in the generated `.g.dart` file, which doesn't exist yet — that's exactly why the IDE underlines it red:
the file hasn't been generated.

**When does the red underline disappear?** As soon as the `.g.dart` file exists and the analyzer picks it up.
**Command:** `dart run build_runner build --delete-conflicting-outputs`.

**What does the generator read to build the type parameters?** Your `build()` method's return type (e.g.
`Future<List<Job>> build()`) — that exact method.

**A mistake possible before code generation:** hand-typing the provider's generic type as `List<JobDto>` while
`build()` actually returns `List<Job>`. This compiles fine, but crashes at runtime the moment UI code calls a
`Job`-only method (like `canApply`) on what's really a `JobDto`.

**Why the generator makes that impossible:** it copies the type straight from your `build()` method instead of
a human re-typing it separately — there's no step where a mismatch could sneak in.

## Question 4 — Why the test overrides the provider instead of mocking the network

**What happens with no API server available:** Dio tries to connect and throws a `DioException`. Since `build()`
is async, Riverpod normally catches a thrown exception and turns it into `AsyncValue.error(...)` cleanly — in
that case the test just fails as a normal assertion mismatch (`find.text(...)` finds nothing, since the error
screen shows instead of the job list). **But** if no connect timeout is configured, the call can hang instead of
failing fast, and `pumpAndSettle()` itself throws a timeout exception — a framework-level throw, not a clean
assertion failure. That risk (a hanging or unpredictable network call) is exactly why the test shouldn't touch
the real network at all.

**What does `overrideWith` do?** It swaps the real provider's implementation for a fake one for the test — only
that provider changes; every other provider and widget in the tree behaves normally.

**Single responsibility of the widget test:** to check that `HomeScreen` renders the right UI for a given,
controlled provider state.

**Two things it's NOT responsible for:**
1. Whether the real HTTP call and JSON parsing actually work — covered by a repository-level unit test (mocked
   Dio, fake JSON matching the real `Job`/`Company` shape).
2. Whether `JobDto.fromJson()` maps every field correctly, including the nested `company` object and nulls —
   covered by a plain unit test on the DTO itself, no widgets involved.

## 2.2--------------------------------------------------------------------------------
# Assignment 2.2 — Part 1: Written Decisions
_Date: 2026-07-15_

## Question 1 — The equality problem

**Why refresh looks "changed" even when it isn't:** Dart's `==` checks memory address, not values. Two `Job`
objects with the same data are still "not equal" by default. So after a refresh, Riverpod sees a new list of
objects and thinks everything changed — even if the data is identical.

**Real risk in our app:** the Saved tab will need to check "is this job saved?" using `savedJobs.contains(job)`.
Without value equality, that check breaks after every refresh — the saved checkmark would just disappear, even
for the same job.

**After Freezed:** Freezed compares by field value, not by memory address.

| Field                                                     | Compares correctly?                     |
|-----------------------------------------------------------|-----------------------------------------|
| id, title, company, location, employmentType, description | Yes (String)                            |
| salary                                                    | Yes (double)                            |
| isOpen                                                    | Yes (bool)                              |
| closingDate                                               | Yes (DateTime already compares by value)|

All our fields already work correctly. If we ever add a list or a nested object later, that would need extra
care — Freezed handles lists fine on its own, but a nested custom class would need its own `==` too.

## Question 2 — Which model gets json_serializable

`JobDto` reads the raw JSON. `Job` does not.

**Why not put json_serializable on `Job` too:** the API's field names don't match ours — `type` vs
`employmentType`, `isActive` vs `isOpen`, `salaryMin`/`salaryMax` (two fields) vs our one `salary`. Renaming a
field is easy for the generator, but combining two fields into one, or renaming a value like `"FullTime"` →
`"Full-time"`, is not — that needs real code, which is what `Job.fromDto` is for.

**Why `JobDto` needs no `@JsonKey`:** its field names already match the API exactly, on purpose.

**Why `Job.fromDto` still exists:** it's the one place doing the actual translation (API names → our names,
combining fields). Codegen can't do that part.

**If the API renames a field:** with `fromDto`, only `JobDto` and one line in `fromDto` change — no UI files.
Without it, the model's field itself would likely get renamed, breaking every UI file that uses it.

## Question 3 — Freezed's private constructor

**What `const Job._()` does:** Freezed classes normally only get one generated constructor. To add our own
methods (like `canApply`), Dart needs an empty private constructor to attach them to. That's what `Job._()` is
for.

**Without it:** the app won't build — Freezed shows an error telling you to add it.

**The `fromDto` problem:** once `Job` is `@freezed`, every `factory` constructor is treated as a new "variant"
of the type. `fromDto` isn't a new variant, just a different way to build the same shape.

**Fix:** make `fromDto` a `static` method instead of a `factory`. Static methods aren't touched by Freezed.

**Why nothing else changes:** `Job.fromDto(dto)` looks exactly the same to call, whether it's a static method or
a factory constructor. The repository code doesn't change at all.

## Question 4 — Sealed classes

**What `sealed` enforces:** every subclass must live in the same file. No other file can add a new one. That's
what lets the compiler know it has seen every possible case.

**Exhaustiveness checking:** if you `switch` on a sealed type and forget one case (like `Failure`), the code
won't compile. Not a warning — a real build error. With a plain `abstract class`, anyone could add a new
subclass later, so the compiler can never promise it caught every case — a missed case would only show up as a
bug while running, not while building.

**Why `Failure<T>` still needs `<T>`:** `ApiResult<T>` is generic, so every subclass must keep the same `<T>` to
stay type-correct — even if `Failure` itself never actually uses a value of that type.   

## three-sentence explanation
1. _FakeJobsNotifier sits above JobsRepository — it overrides build() directly, so it never reaches the repository at all.
2. It bypasses the repository, Dio, ApiResult, and the real network call — same as it always did.
3. Riverpod only checks that build() returns Future<List<Job>> — the fake still returns that directly, while the real one now internally unwraps an ApiResult first but ends up with the same outward shape, so the override keeps working with zero test changes.

## 2.3------------------------------------------------------------------------------------------------------
## Part 1: Written Decisions
_Date: 2026-07-21_

**Heads up:** Isar caused a real version conflict with our other tools earlier in this project (we switched to
`shared_preferences` for Applications because of it). These answers are still correct either way, but we may hit
that same wall again once we write real code for Jobs.

## Question 1 — Why the two storage tools aren't interchangeable

**Why jobs can't go in SharedPreferences:** it only stores simple values like text and numbers, never a full
`Job` object. To store a list of jobs, we'd have to turn it into one big JSON string on every save, and turn it
back into objects on every read. That conversion runs on the same thread that draws the screen. If the list is
big, the app can freeze for a moment right when the user opens the jobs screen.

**Why jobs can't go straight into Isar either:** Isar needs to know a class's exact shape ahead of time to store
it properly. A plain Dart class doesn't give it that. The `@collection` tool generates the missing piece: real
save/read code and search tools built specifically for that class's shape.

**Why we need a third class:** `@freezed` classes are locked — once made, their fields never change. Isar needs
the opposite — it builds an empty object first, then fills in each field one by one while reading from storage.
Those two rules can't both apply to the same class, so we need a separate class just for Isar.

## Question 2 — Storing enums and dates in Isar

**Enums:** (our `Job` model doesn't have a real enum yet — we'd add one for job type.) Store it as plain text
(the enum's name), and turn it back into the enum when reading. If the saved text doesn't match anything anymore
(e.g. it was renamed), fall back to a safe default instead of crashing. A fallback matters because an old cached
value not matching is normal and expected, not a bug — it shouldn't break the app.

**Dates:** Isar can store real `DateTime` values directly, and always reads them back correctly no matter what
timezone the phone is set to. If we stored dates as plain numbers instead, a date saved on one device could come
back showing the wrong day on a device with a different timezone — which could wrongly make a job look open or
closed.

## Question 3 — Getting things ready before the app starts

**`WidgetsFlutterBinding.ensureInitialized()`:** this sets up the connection between Flutter and the phone's
native features. Every plugin (storage, files, etc.) needs this ready first. Skipping it gives a clear error
telling you exactly to add this line.

**Why the placeholder providers throw an error instead of just doing nothing:** a clear error right away is easy
to notice and fix. A silent "do nothing" would let the app keep running broken, and the real problem would be
much harder to find later.

**When the real values replace the placeholders:** before the app ever shows anything on screen. `main()` waits
for storage to be ready first, then starts the app — so by the time any screen tries to use storage, the real
version is already in place.

**Why not set up storage lazily instead (only when first needed):** two reasons. First, every part of the app
that uses storage would have to handle a loading state, just for something that should only matter once, at
startup. Second, if storage fails to open, it would only be discovered deep inside the app later, instead of
right at startup where it's easy to catch and show clearly.

## Question 4 — How "show cached data first" works step by step

**Three steps:**
1. App starts loading — shows a spinner.
2. If there's saved data, show it immediately — spinner disappears, list appears.
3. Once the real network check finishes: if it worked, update the list. If it failed but we still have saved
   data, just keep showing that saved data. Only show an error if there was no saved data to begin with.

**What if we showed an error instead of the saved data on failure?** The user would see a broken error screen
even though we already had good data to show them. That's worse — showing an error only makes sense when there's
truly nothing to show at all.

**What happens right when the app opens while offline?** The "you're offline" banner might not show for a brief
moment, because the tool we use only tells us when the connection *changes* — not what it currently is, right
away. This is fine to leave as-is: it's just a tiny delay, not broken behaviour, and the user still sees their
saved data either way.

## 2.4 ------------------------------------------------------------------------------
# Part 1: Written Decisions
_Date: 2026-07-21_

## Question 1 — Token storage and security

**Why not SharedPreferences for tokens:** on Android it's a plain text XML file. With USB debugging on, anyone
with physical access can pull it out using `adb backup` — no root needed. Since it's plain text, the token is
just sitting there to steal.

**What the Keychain adds:** items can require the device passcode to unlock, and on devices with a Secure
Enclave, keys are stored in a separate hardware chip that never exposes the raw key, even if the OS is
compromised.

**`WhenUnlocked` vs `AfterFirstUnlock`:** the first only works while the phone is actively unlocked. The second
works any time after the phone's first unlock since restart, even if locked again. Tokens that need background
refresh should use `AfterFirstUnlock`.

**`EncryptedSharedPreferences`:** encrypts the file itself, using the Android Keystore (added in API 23) to
manage the keys. Below API 23 it throws a runtime crash — with no warning at compile time.

## Question 2 — The sealed AuthState

**Why not an enum:** an enum can't carry different data per case. `Authenticated` needs a `User`, `AuthError`
needs a `String` — an enum can't attach either. A sealed class lets each state carry exactly the data that
belongs to it, safely.

**Two different loading states:**
1. **`AsyncValue` loading** — while `build()` runs at cold boot. Redirect should do nothing yet; user sees a
   splash screen.
2. **`AuthState.Authenticating`** — set the moment the user taps login. Redirect should keep them on the login
   screen; user sees a small spinner on the button, not a splash screen.

**Why `redirect` uses `read`, not `watch`:** `watch` would re-run redirect on every tiny auth change, causing
flicker between screens. `read` checks once, right when a decision is needed. The router itself still uses
`watch` on a separate listenable — that just says "recheck now," it doesn't decide anything itself. Different
jobs, no conflict.

## Question 3 — Two Dio instances and the 401 queue

**Why the shared Dio would loop forever:** its interceptor reacts to any 401 by refreshing. If refresh itself
gets a 401 (expired refresh token), the interceptor tries to refresh again, forever. A separate plain Dio with no
interceptor just returns the failure directly.

**Three 401s at once:** if all three try to refresh with the same token, the server accepts one and rotates it —
the other two now look like reused/stolen tokens, and the server may revoke the whole session. The
`Completer<String>` queue fixes this: only the first 401 triggers a real refresh; the other two just wait on a
queued `Completer`. Once the real refresh finishes, all queued completers get the new token at once — only one
real refresh call happens.

**The guard on the refresh endpoint's own 401s:** without it, a failed refresh retriggers another refresh,
forever. `_isRefreshing` gets stuck `true`, the queue keeps growing, and the user is stuck on a spinner forever
instead of being sent to login — even though the session is genuinely over.

## Question 4 — Logout ordering

**If logout ran first:** the redirect and teardown could kill an in-flight jobs request mid-flight, possibly
failing oddly or writing data after the user's already logged out. Invalidating data providers first means the
app controls the cleanup order itself.

**Why not invalidate inside `AuthNotifier.logout()`:** that needs `auth_notifier.dart` to import
`jobs_notifier.dart`. If that file's own imports ever looped back to `auth_notifier.dart`, that's a circular
import — not always a hard compile error, but a real source of confusing init-order bugs and codegen problems.
Keeping invalidation in the logout button's own code avoids this entirely.

**Why logout uses `AsyncData`, not `AsyncError`:** logging out isn't a failure, it's a normal action. Using
`AsyncError` would make the whole app think something broke.

**What happens after:** the jobs screen has nothing stale left to show. But logging out doesn't clear the Isar
cache automatically — only the tokens. So old cached jobs could briefly show up again for a different user later
unless the cache is explicitly cleared too.

## 3.1 ----------------------------------------------------------------------------------------------
## Part 1: Written Decisions
_Date: 2026-07-22_

## Question 1 — The three trees and rebuild scope

**Same type, same key:** keeps its RenderObject. Layout/paint only rerun if something actually changed.
**Different type:** old element is thrown away, everything rebuilds from scratch.

**Tapping a filter chip today:** the whole screen rebuilds, so the AppBar, logout button, filter row, and every
`JobCard` all get new widget objects — even unchanged ones. Not free: Flutter still has to build and compare all
of them, even if most don't end up needing a real repaint.

**After splitting the filter row and job list out:** the screen's own `build()` runs once, at mount. Its `body`
never changes, so it can be `const`. A `const` widget Flutter's seen before does nothing at all — no rebuild, no
diff.

## Question 2 — const short-circuit vs RepaintBoundary

**const:** identical `const` values are literally the same object. Seeing one again, Flutter just checks "same as
last time?" and stops there — no `build()`, no diff, no RenderObject touched.

**RepaintBoundary:** splits off its own GPU layer. Without one, a small change can force a whole shared layer to
redraw. With one, only that layer redraws — the rest stays cached (Flutter's layer caching). Cost: extra GPU
memory per boundary.

**Two bad spots for it:** something that changes every frame (never benefits from caching), or lots of tiny
widgets each wrapped individually (managing many small layers can cost more than just repainting normally).

## Question 3 — Hooks and controller lifecycle

**Why hook order can't change:** hooks are matched by position in a list, not by name. Wrapping
`useTextEditingController()` in an `if` that changes shifts every hook after it — the framework detects the
mismatch and throws, crashing the widget.

**Field controller vs hook controller:** a field-based controller only gets disposed if you remember to do it
yourself — forget, and it leaks forever. `useTextEditingController()` disposes itself automatically as part of the
hook's own lifecycle.

**An un-memoized `GlobalKey`:** a new key every rebuild makes Flutter think it's a whole new widget, so it drops
the old `FormBuilder` and mounts an empty one — the form keeps clearing itself.

## Question 4 — FormBuilder and cross-field validation

**Why `save()` runs before `validate()`:** validators only read saved values, not the live screen. Validating
first would check stale data, so something like a "date must be in the future" check could pass or fail wrongly.

**Why `required()` must be first:** `compose()` stops at the first failure. If `minLength(50)` runs before
`required()` on an empty field, it checks the length of nothing — a confusing error instead of "required."

**Optional URL field, three cases:** empty is valid, a real URL is valid, non-empty-but-not-a-URL is invalid.
`FormBuilderValidators.url()` alone treats empty as invalid — wrong. Needs a guard that returns valid immediately
when empty, and only checks the URL when something's actually typed.

Part 3 — Widget Extraction and const

Baseline: not captured — we made the code change before measuring the "before" numbers, so there's no real baseline to compare against.

What we did: split home_screen.dart into two small pieces — _FilterChips and _JobList — each with a const constructor. The main screen no longer watches the filter or the jobs list at all, so it has nothing to react to when a filter chip is tapped.

What we measured (tapping a filter chip 3 times, alternating with "All"):

|Widget       |	Rebuilds |
|-------------|------------|
|_FilterChips |	3        |
|_JobList	  |   3        |
|HomeScreen	  |   1        |
|JobCard	     |   13       |

_FilterChips and _JobList match what was expected. HomeScreen's 1 is just from it appearing once, not from any of the taps. JobCard's 13 is higher than expected, but that's because switching filters actually shows different jobs each time — new cards showing up for the first time isn't wasted work, it's just new content.

## 3.2 ----------------------------------------------------------------------------------------------------
# Part 1: Written Decisions
_Date: 2026-07-23_

## Question 1 — Two mocking styles

**What subclass-override misses:** it only shows the final result, not how the code got there. If `build()`
accidentally calls `getJobs()` twice but gets the same data back both times, the test still looks fine — nothing
catches the extra call. `mocktail`'s `verify()` can check "was this called exactly once?" and would catch it.

**When to use each:** subclass-override for testing a screen — does it show the right thing? Mocktail for
testing the notifier itself — did it call the right things, correctly?

**Why not mix mocktail into widget tests:** a widget test already checks "does the screen look right." Also
checking "was this method called N times" mixes two different questions into one test.

## Question 2 — ProviderContainer and loading states

**Reading right away vs after waiting:** right after creating the container, reading the provider gives
`AsyncLoading` — nothing's finished yet. After awaiting its future, reading it again gives the real result
(`AsyncData`, or `AsyncError` if it failed).

**If `build()` throws:** the future fails instead of completing. Reading the provider afterward gives
`AsyncError`, holding that exception.

**Skipping cleanup between tests:** things like a connectivity listener keep running forever if never cleaned up.
Across dozens of tests, that piles up in memory, test after test.

## Question 3 — Widget tests vs Patrol

**Why date pickers break widget tests:** tapping the field opens a calendar overlay whose layout depends on
today's date and screen size. A test that taps a fixed spot breaks the moment the date or screen size changes.

**What Patrol can do instead:** it runs on the real app on a real device, so it can reliably find things and even
reach things outside Flutter entirely — like OS permission popups. Flutter's own test engine can't see those at
all, since the OS draws them, not Flutter.

**Where the line falls in `ApplyScreen`:** the start date field needs Patrol, since it opens that calendar
overlay. Every other field (name, email, cover letter, experience, URL, checkbox) is just typing or a tap — a
widget test is enough. The rule: if it opens something whose layout depends on date or screen size, it needs
Patrol; plain typing or tapping doesn't.

## Question 4 — What a test actually proves

**What `expect(result, isNotNull)` still misses, even with high coverage:**
1. Whether the result is actually *correct*, not just non-null.
2. Whether loading happened properly before the result showed up.
3. Whether a failure case works at all — this only tests success.

**Implementation detail vs behaviour:** an implementation-detail test checks *how* the code works internally
(e.g. does it use `ref.read` or `ref.watch`) and breaks if that changes, even if nothing looks different to the
user. A behaviour test checks the *result* — does the shown job list match what came back — and survives any
internal rewrite.

**Why Patrol alone isn't enough:** unit tests are fast and can cheaply check lots of small edge cases that would
be painful to test one-by-one as full app flows. Patrol alone would miss small logic bugs. On the other side,
Patrol catches real device/OS problems a unit test never touches at all.

## 3.3 ----------------------------------------------------------------------------------------------
# Part 1: Written Decisions
_Date: 2026-07-27_

## Question 1 — Compile-time config and security

**Bundled config file vs compile-time constant:** an APK is just a zip file — anyone can unzip it with a basic
decompiling tool and read a bundled JSON config in plain text. A `String.fromEnvironment` value gets baked
directly into the compiled code instead, with no separate readable file to just open.

**The QA accident:** using the production config by mistake creates real test data inside the real system — a
data contamination problem. `--dart-define-from-file` helps because the config used is written into the CI
script itself, visible and reviewable — a manual run has no such record, so mistakes go unnoticed. The extra CI
fix: make the pipeline refuse to run against production unless explicitly allowed.

## Question 2 — HTTP status codes and the 409 case

- **201:** success — go to confirmation.
- **400:** their mistake — show the field errors, let them fix it.
- **401:** session's dead — send them to login.
- **409 (already applied):** not fixable by retrying — tell them clearly, show their existing application.
- **422 (listing closed):** also not their fault — tell them it closed, send them back to the list.

**Why 409 as a generic error is a product failure:** the user already succeeded earlier. A scary "something went
wrong" message for something that isn't broken confuses people who did nothing wrong.

**Null status vs 503:** null means no response arrived at all (timeout, connection error) — check your
connection, retry is fine. 503 means the server responded but is struggling — not their fault, retrying isn't
guaranteed to help since the problem's on the server's side.

## Question 3 — WebSockets vs polling

- **30s polling:** cheap, but up to 30s delay.
- **5s polling:** costly (constant requests, most finding nothing new), faster updates.
- **WebSocket:** one open connection, near-instant updates, but has to stay alive.

**What to build first:** 30-second polling — simplest, and status changes aren't urgent enough to need instant
updates. Simplest option that's good enough wins for a first release.

**The tunnel scenario:** the connection genuinely drops with no signal. SignalR's auto-reconnect handles retrying
on its own. During the outage the screen just shows stale, unchanged statuses. Once reconnected, the three
missed changes were never delivered live — the app needs to re-fetch the current full list on reconnect, not just
resume listening, or those changes never show up.

## Question 4 — The two error surfaces

**`FlutterError.onError`** catches Flutter's own rendering errors — e.g. a widget's `build()` crashing on an
unexpectedly null value. **`runZonedGuarded`** catches uncaught async Dart errors outside rendering — e.g. a
background token refresh throwing with nothing to catch it. Each only sees its own kind of error.

**Why swapping dev/production crash behaviour is harmful:** forwarding every crash in development floods the
real reporting service with test noise. Only printing in production means real users' crashes are never actually
seen by anyone.

**Why this must be a compile-time constant:** a value stored in SharedPreferences could be missing or wrong on
some device, silently making production behave like dev. A compile-time constant can't drift wrong later.

# ------------------------------------------------------------------------------------------------
# Release Pipeline

.github/workflows/release.yml builds a release Android App Bundle on every push to main, after the quality gate (flutter_test.yml) has already passed on that code. It's a separate job from the test workflow — one checks quality, the other produces an artifact — and only the release workflow triggers on push, never on pull_request.

The signing gap: the .aab this workflow produces is unsigned. The Play Store requires every release build to be signed with a real release keystore before it can be uploaded. Two pieces of information would need to be added as GitHub secrets to close this gap:

The keystore file itself, base64-encoded — a .jks/.keystore file is binary, and GitHub secrets only store text, so the file gets base64-encoded first, stored as a secret (e.g. RELEASE_KEYSTORE_BASE64), and decoded back to a real file inside the workflow before the build step (e.g. echo "$RELEASE_KEYSTORE_BASE64" | base64 -d > android/app/release-keystore.jks).
The keystore credentials — the store password, key alias, and key password (e.g. RELEASE_KEYSTORE_PASSWORD, RELEASE_KEY_ALIAS, RELEASE_KEY_PASSWORD), stored as separate secrets.

Where these get consumed: in android/app/build.gradle.kts, inside a signingConfigs { release { ... } } block, which reads the keystore file path and the three credential values (usually via Gradle properties passed in as -P flags from the workflow, or read from environment variables at build time) and attaches that signing config to the release build type. This isn't implemented yet — it's the next step after this assignment, once a real release keystore actually exists for this app.

Step 3.4: this repository is not currently connected to a remote GitHub repo, so the workflows can't be observed running in the Actions tab. flutter analyze and flutter test have been run locally (see Parts 1-2 of this document) and both pass, which is what these workflow steps would run in CI.

# Part 4 — HTTP Status Code Handling

Audit (Step 4.1): both repositories previously mapped errors by DioExceptionType only, not by status code — e.g. any badResponse (400, 401, 404, 409, 422, 503, anything) all produced the same generic message: "The server returned an unexpected response ($statusCode)." Neither file had any status-code-specific branching at all, and neither returned a raw e.message, but both were clear candidates for replacement per the brief.

getJob(id) doesn't exist in this project — JobsRepository only has getJobs() (the full list) and getCachedJobs(). JobDetailScreen finds a single job by filtering the already-fetched list client-side, so there's no separate single-job network call with its own catch block to update.

# -----------------------------------------------------------------------------------------------

app-release.apk (total compressed)                                         22 MB
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  META-INF/
    androidx                                                                3 KB
  assets/
    flutter_assets                                                        125 KB
  classes.dex                                                             604 KB
  lib/
    arm64-v8a                                                              19 MB
    Dart AOT symbols accounted decompressed size                            6 MB
      package:flutter                                                       3 MB
      dart:mixin_deduplication                                            378 KB
      dart:core                                                           291 KB
      dart:ui                                                             216 KB
      dart:typed_data                                                     185 KB
      dart:async                                                          135 KB
      package:career                                                      121 KB
      dart:io                                                             106 KB
      package:riverpod                                                    104 KB
      package:go_router                                                    90 KB
      dart:collection                                                      82 KB
      dart:convert                                                         74 KB
      package:material_color_utilities                                     71 KB
      package:isar_community                                               58 KB
      package:dio                                                          48 KB
      package:source_span                                                  42 KB
      package:vector_math/
        vector_math_64.dart                                                36 KB
      package:characters                                                   35 KB
      package:flutter_form_builder                                         26 KB
      package:path                                                         26 KB
    armeabi-v7a                                                           897 KB
    x86_64                                                                  1 MB
  kotlin/
    collections                                                             2 KB
    concurrent                                                              1 KB
    kotlin.kotlin_builtins                                                  5 KB
    ranges                                                                  1 KB
    reflect                                                                 1 KB
  AndroidManifest.xml                                                       2 KB
  res/
    1I.9.png                                                                2 KB
    1J.9.png                                                                2 KB
    G2.9.png                                                                1 KB
    IX.9.png                                                                2 KB
    KL.png                                                                  1 KB
    Li.9.png                                                                2 KB
    MF.9.png                                                                3 KB
    NA.9.png                                                                2 KB
    bn.png                                                                  1 KB
    color-v23                                                               2 KB
    dO.xml                                                                  1 KB
    gK.png                                                                  2 KB
    h7.9.png                                                                1 KB
    io.9.png                                                                1 KB
    nf.png                                                                  1 KB
    o-.png                                                                  1 KB
    qD.9.png                                                                3 KB
    rj.9.png                                                                1 KB
    zV.9.png                                                                2 KB
  resources.arsc                                                          142 KB