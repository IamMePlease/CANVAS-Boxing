# CANVAS Boxing Management

A boxing manager game for Android, built with Godot 4.8. Recruit promising
amateurs, established professionals or retired veterans, train them, book
fights and guide them up the rankings to world titles and undisputed glory.

## Download

Grab the latest APK from the [Releases page](../../releases) and install it
on your phone (arm64 Android). It is a debug-signed build, so Android will
ask you to allow installing from your browser/files app.

## Features

- 18 weight divisions (all 17 classic men's pro classes plus bridgerweight
  at 224lb), 640+ generated boxers from 41 nations with flags and
  culturally matched names, plus a create-a-boxer editor
- Four sanctioning bodies per division with separate champions and rankings,
  regional and intercontinental titles, unification and undisputed status,
  plus custom belts and stadiums you can add yourself
- Realistic hierarchy: journeymen cannot challenge champions, fights are
  booked weeks ahead with training camps, and booked fighters are unavailable
- Fight lengths by level (4/6/8/10/12 rounds), full fightplans, live ringside playback,
  knockdown counts, punch statistics, three judges' scorecards,
  UD/SD/MD decisions and split/majority/unanimous draws, DQs and NCs
- CPU camps, matchmakers and rich promoters offer your fighters bouts;
  negotiate purses, accept superfights, watch out for corruption
- Diet plans and weight management, steroid testing with bans and stripped
  titles, injuries, ageing, retirement, brothers, fighter opinions and
  grudges, tournaments, yearly awards, Hall of Fame and legacy records
- Weekly fight cards at named venues, a living news feed, three save slots
- v1.6G: amateur pedigree with Lomachenko-style fast-tracking, custom career
  start year (1950-2026), bare-knuckle mode (5 x 2-minute rounds), named
  referees with strict/lenient sensitivity, any-age custom boxers,
  retirement recommendations and farewell fights, rare life-changing
  injuries, outside-life events (accidents, law, investigations, overturned
  results) with an off switch, promoter athlete exchanges and numbered PPV
  superfights. Career settings are chosen when you start a career.
- v1.7: every weight class from minimumweight (105lb) to heavyweight, and
  regional circuits. Start at Regional level and your boxers fight men from
  around home first (a Greek fights Greeks, Albanians and Turks around the
  Balkans) in local halls for small purses, chasing the circuit title and
  graduating Regional -> National -> Continental -> World by winning and
  climbing the rankings. Fourteen regions, regional rankings and champions
  in every division. Old saves migrate: boxers are redistributed into the
  new divisions by weight and the world fills out around your stable.

- v1.8: real boxers and speed. Career settings gain a Roster choice:
  Generated, Real or Mixed. Real mode fills the divisions with 1,421 real
  boxers across six eras (1970-1979, 1980-1989, 1990-1999, 2000-2010,
  2011-2020, 2020-2026), champions and journeymen alike, each at his true
  age and form for your start year with records seeded to that point in his
  career. The next generation turns pro in their real debut years as the
  career runs. Mixed keeps the real stars with generated fill. The weekly
  simulation, matchmaking and saving were also reworked for speed: cached
  rankings, leaner CPU bouts, debounced autosaves and compact compressed
  save files. Old saves still load.

- v1.8h (hotfix): auto-advance week. An AUTO bar sits at the top of the
  screen in game: tap AUTO and weeks roll by themselves at 1x, 2x or 4x
  (about 1.2s, 0.6s or 0.3s per week). It pauses itself the moment
  something needs you: a new fight offer or title shot in the inbox,
  fight night for one of your men, a stable injury, outside-life trouble,
  a ban, or a retirement/farewell agreement, and takes you to the right
  screen. Saves every four auto weeks and whenever it stops or pauses.

- v1.9: all-real mode, free agency, BoxRec ratings and records. Real mode
  is now ALL real: no generated fill anywhere, including the signing pool
  (your own created fighter is the only exception), backed by a deeper
  journeyman database of 1,421 real boxers. Belts, venues, referees and
  promoters go real and era-appropriate in Real/Mixed careers: WBA and WBC
  before 1983, IBF joins in 1983, WBO in 1988, plus The Ring champion, IBO
  and area titles (EBU, British/Commonwealth, NABF, OPBF, ABU, PABA,
  Fedelatin), Madison Square Garden to the T-Mobile Arena, Ruby Goldstein
  to Kenny Bayless, Don King and Bob Arum to Eddie Hearn and Riyadh Season.
  Contracts expire and promoters release men, so real boxers become free
  agents anyone can sign; your own men's deals come due too. A new Ratings
  career setting offers BoxRec ratings: points reward opponent quality,
  inactivity bleeds them, and bouts carry a star rating for fight quality.
  Fighter records now read like BoxRec: date, opponent, his w-l-d in
  green/red/blue, a W-KO / L-TKO / W-UD result badge and rounds, with tap
  to expand for venue, belts, judges' scores, referee and purse.

## Building

Requires Godot 4.8 with export templates, JDK 17 and the Android SDK
(platform 36, build-tools 36.1.0).

```bash
pip install pillow
python3 tools/make_icons.py   # launcher icons are generated, not committed
godot --headless --import .
godot --headless --export-debug "Android" build/CANVAS-Boxing.apk
```

CI does this automatically: every push to `main` (or a `v*` tag) builds the
APK and publishes it to GitHub Releases. See
`.github/workflows/release.yml`.

## Tests

Headless simulation suite (seasons, titles, offers, knockdowns, saves):

```bash
godot --headless --script test_sim.gd
```

## v3.0 Public — the version everyone should download

- Press conferences, face-offs and weigh-ins: trash talk by personality,
  hype raises purses and gate, staredown shoves can cut a man, missed
  weight means fines, catchweight, and a stripped champion.
- Training camps and sparring partners: altitude, closed, overseas and
  luxury camps; club-to-champion sparring that sharpens you or cuts you.
- Women's boxing: real women (Taylor, Serrano, Shields, Mayer,
  Baumgardner, Marshall and 180+ more) plus generated worlds, own
  divisions and belts, Mixed cards / Separate world / Off setting.
- Historical recreation: 17 classics (Ali-Frazier I & III, Rumble in the
  Jungle, Hagler-Hearns, Gatti-Ward I, Tyson-Douglas, Taylor-Serrano...)
  with the real records of that night. Pick your corner.
- Judges with tendencies, cutman quality, fight-week injuries and
  replacements, ticket pricing and gate money, gym upgrades and staff
  (cutman, physio, nutritionist, head coach), era broadcast deals,
  Olympic cycles feeding medalist prospects, comeback offers for retired
  legends, exhibition fights, Hall of Fame voting ceremonies.
- Import any real fighter into any session (seeded record or 0-0), and a
  fighter library: save any boxer and import him into another career.
- Slower, honest weight jumping: one division at a time, months to
  settle, ranking earned again. World title shots require at least 10
  pro fights for everyone, elite amateurs included. Eliminators need 8+.

## v3.1 — rich divisions, clickable records

- Divisions are rich like real boxing: 100-200 men per weight class
  (about 2,165 men) and 48-80 women per class in Generated and Mixed
  worlds, with weekly cards and off-card bouts scaled so the depth
  actually fights. Rankings paginate 25 at a time with the full count
  shown, and the signing pool gains name/nation search plus a division
  filter. Real mode stays all-real with no invented fill, so its
  divisions are as deep as the real database honestly allows.
- Tap an opponent's name on any record table to open his page, with a
  back button returning to the man you came from. Seeded real opponents
  link too; invented seeded names are greyed out.
- Performance work for the bigger world: champion checks and belt
  syncing no longer scan every division, matchmaking samples divisions,
  and depth boxers' diet upkeep is staggered.

## v3.1h — minor belts stop gatekeeping

- Regional, Intercontinental and circuit champions automatically vacate
  when they reach world level: winning a world belt, entering the world
  top 10, or graduating to the World circuit. The belt passes to the
  next eligible contender below that level, with a news item, and the
  former holder keeps his title history. Existing saves are repaired
  on load.

## v3.2 — UI remaster

- One design system: dark arena palette with gold primary and crimson
  danger actions, consistent type scale, cards, chips and section
  headers. Slimmer header with the AUTO bar integrated underneath.
- Boxer pages split into Overview / Record / Attributes / Career tabs
  with a chip summary (record, OVR, stars, division) up top.
- Rankings and signing use division dropdowns and segmented controls
  instead of button grids; boxer rows are compact cards everywhere.
- Stable actions are one primary row plus a tidy Club grid. Settings
  grouped into World / Rules / Career with short captions. Sandbox
  god-controls grouped into collapsible Belts / Body & career / Edit /
  Transfers & life sections. Camp and sparring are dropdowns.
- Checked at 20:9, 19.5:9 and 720x1280 with no cropped text or
  buttons; touch targets stay at least 60 logical pixels tall.

## v3.3 — calendar dates, round progression, BoxRec profiles

- The calendar is real dates now: header, news, booked fight nights,
  offers, cards and record rows show dates like 25 Feb 1995 instead of
  week numbers. The simulation still ticks weekly underneath.
- Rounds grow with the record: 4-6 rounds learning the trade, then 8,
  then 10, then 12 at title/elite level. Elite amateurs step up sooner
  but never straight into 12-rounders, and champions never fight
  four-rounders.
- Early opponents are journeymen and fellow novices until the record
  is built, in matchmaking, CPU bookings and offers alike, unless the
  amateur pedigree says otherwise. The 10-fight world title rule stands.
- Boxer pages carry a BoxRec-style profile: green/red/blue W-L-D boxes
  with KO counts, alias, division, status, bouts, rounds boxed, KO%,
  career span, debut date, sex, nationality, stance, height and reach
  in imperial and metric, residence and birthplace.
- Record rows show the date, both men's weights in kg, opponent
  w-l-d, last-six form dots, result badge, rounds, venue and stars,
  expanding to referee, judges' scores, belts and notes.

## v3.4 — fight engine rebalance

- Fight endings are decided by every stat, not power alone: punch skills,
  speed, accuracy, ring IQ and volume against defence, guarding, reflexes
  and footwork decide who lands; power against chin and toughness decides
  how much it hurts; stamina, age, experience and accumulated damage
  decide who fades.
- Decision merchants exist: slick boxers and volume punchers with low
  power win rounds and decisions. Judges score clean work, volume and jab
  control, not just damage.
- Stoppage rates measured over thousands of simulated fights: elite
  12-rounders about 35-45% stoppages, contender 10-rounders about 29%,
  club 8-rounders about 21%, early mismatches end sooner, RTD is rare.
  Hurt fighters clinch and spoil, leaders box safe late, knockdowns are
  rarer and recovery matters.

## v3.5 — MMA crossovers, boxer icons, save export/import

- MMA fighters who tried pro boxing join the real database with their real
  records: Conor McGregor, Nate and Nick Diaz, Jorge Masvidal, Tyron
  Woodley, Ben Askren, Francis Ngannou, Anderson Silva, Vitor Belfort,
  Tito Ortiz, Anthony Pettis, Jose Aldo, Jeremy Stephens, Frank Mir,
  Kimbo Slice, Darren Till, Mike Perry and more. Bare-knuckle-only names
  (Junior dos Santos, Fabricio Werdum, Mirko Cro Cop, Eddie Alvarez, Chad
  Mendes, Tim Sylvia, Dada 5000) enter at 0-0, ready to box. Florian
  Marku's record is updated after his Thessaloniki comeback win.
- Boxer icons: paste a direct image URL when creating a boxer or on any
  boxer's Career tab (custom and real boxers alike). The image is
  downloaded once, shrunk and embedded in your save, then shown on his
  profile, in your stable and in rankings. No icon means initials and flag.
- Export / Import Saves on the title screen: one file holding every save
  slot, custom boxers, fighter library, settings and icon images. Export
  to Downloads or clipboard, import from a file, from Downloads or by
  pasting, with validation and a confirmation before anything is
  overwritten.

## v3.6 — retirement comebacks and Real + Journeymen

- Boxers come out of retirement. Yours, CPU fighters and legends can
  return after at least six months away, pulled by money and unfinished
  business, pushed back by age, damage and a full bank account. They
  return older and slower, chin and timing dulled, fitness low, ranking
  points cut so the place is re-earned, and rusty for their first two
  fights. The first fight back is against a journeyman, a novice or a
  losing record, never straight into a contender. Invite your own
  retired fighter back from his Career tab (he may refuse), or accept a
  comeback offer in the inbox: a promoter wanting your retired man back,
  or a retired legend wanting your active fighter as the name on his
  comeback poster. Comeback press conferences, whispers in the news,
  and the occasional spontaneous return under a promoter keep the sport
  talking. A second retirement is final, and a life-changing-injury
  retirement never returns. Hall of Fame voting now waits three years
  after retirement; coming back stops that clock, and the next
  retirement restarts it. Already-inducted men who return stay inducted.
- Fourth roster option: **Real + Journeymen**. Every real boxer of the
  era, with a deep pool of generated club journeymen filling the lower
  ranks of every division (women included), so real prospects learn on
  journeymen instead of becoming champions in three fights. The
  journeymen are capped in attributes, potential, appeal and ranking
  points, carry losing records, stay unrated, and are marked
  "🧱 CLUB JOURNEYMAN" in rankings and signing lists. They can become
  known gatekeepers, never champions: the bodies will not sanction one
  for a world title, and they never start as champions or mandatories.
  The pool refills itself as journeymen retire, real debuts still turn
  pro in their real years, and world title shots still need 10 pro
  fights for everyone.

## v3.7 — fight activity

- New career setting: **Fight activity** — Rare, Low, Normal, Busy or
  Very Busy, chosen at career start and changeable any time in
  Gym & Business. It sets how often fighters fight, as probability
  rather than a fixture list: rest between fights, weekly card size,
  booking volume and lead time, tournament frequency and the rate of
  offers to your stable all bend with it. Measured over a simulated
  year, champions go from about 1 fight a year on Rare to about 3 on
  Very Busy, and the typical fighter from about 0.6 to about 2.9.
- Every man still chooses his own layoff inside that pace. Age,
  commitment, discipline, aggression, earnings, appeal, accumulated
  damage and style bend his personal target: rich stars pick their
  spots, poor hungry prospects stay busy, old warhorses slow down, and
  champions fight less than prospects at every level. A man who has
  sat out far past his interval always wants a date.
- Injuries, drug bans, medical and outside-life unavailability are
  never scaled by the setting — they take as long as they take. Your
  own fighters can always be booked manually, and offers can always
  be declined. Existing saves default to Normal, the old pace.

## v3.7h — Orobio and Benn

- Jhon Orobio (Colombian super lightweight, 20-0 with 18 knockouts,
  El Tigre) and Conor Benn (British welterweight, 25-2 with 14
  knockouts, The Destroyer) join the real database.

## v3.8 — mirrored records, personas, scouting and credibility

- **Records are mirrored.** Every bout now appears on both fighters'
  records with the result inverted and the same date, venue and rounds.
  Seeded histories are paired between real fighters in the world instead
  of borrowing a name one-sidedly, live bouts share one bout ID, imports
  are re-linked into the current career, sandbox record edits add greyed
  invented rows, and existing saves are repaired on load: missing mirror
  rows are written in once, without duplicates. Invented seeded opponents
  who cannot be paired stay greyed and non-clickable.
- Researched from Grey Dog's forum, the WMMA5 Developer's Journal and
  Leather's update history (Reddit was unreachable from the build
  environment), a batch of management systems lands:
  - **Organic biographies and career footnotes** that rewrite themselves
    as a career develops: rivalries, first titles, upsets, disputed
    decisions, comebacks, knockout milestones.
  - **Persona vs personality** (Aggressive, Braggart, Joker, Quiet,
    Respectful, Annoying, Troll), a **marketability split** (charisma,
    menace, interviews, aura), **heat**, and **regional popularity**:
    hometown heroes fill halls, travelling attractions sell everywhere.
  - **Hype gambles**: push your man and a win soars while a loss to a
    nobody craters in public. **Call-outs** are stored with a crowd
    interest rating and can be answered from your fighter's page.
  - **Scouting fog**: opponents' attributes are ranges that narrow as
    they fight in public and as your scout (new staff upgrade) watches
    them, with a plain-English scout report. Your own men stay exact.
  - **Walking weight and the cut**: a brutal cut costs stamina on the
    night, softened by cut skill and worsened by age.
  - **Talk to fighter**: your men ask for title shots, rematches, weight
    moves, bonuses and activity. Agree, promise with a deadline, or
    refuse. Kept promises build loyalty; broken ones are remembered.
  - **Gym credibility ledger**: real title fights and thrillers raise
    it, soft touches and broken promises sink it, and it moves your
    gates. Every change is listed with its reason.
  - **Fight excitement ratings**, Fight of the Night bonuses, and
    expanded yearly awards: Fight, Knockout and Upset of the Year join
    Boxer and Young Boxer of the Year.
  - **World narratives and eras**: broadcast booms, recessions, promoter
    bankruptcies dumping rosters into free agency, and golden
    generations change the conditions of the sport.
  - **Alumni second careers**: retired men become trainers, cutmen,
    judges, promoters or pundits, listed on the Legacy screen.

## v3.8h — GOAT means quality, not quantity

- **Legacy/GOAT scoring rebuilt.** Wins are priced by who was beaten:
  opponent rating and belt status are snapshotted on fight night, so
  beating a reigning champion counts far more than beating a club
  fighter, and stopping a quality man counts extra. Best wins count
  in full with diminishing returns after that, so piling up
  journeyman wins adds almost nothing and farming them can never
  make a GOAT. A 30-0 fighter who beat the best outranks a 70-win
  journeyman farmer; a padded 60-0 does not buy greatness either.
- Undisputed reigns, divisions conquered, world title wins and title
  defences carry heavy weight. Undefeated records only impress
  against quality opposition. Longevity, raw win count and knockouts
  still count, capped and secondary. Losing to a journeyman hurts far
  more than losing to the best.
- The Legacy screen shows the breakdown under every GOAT name:
  champion wins, elite wins, undisputed divisions, defences, best
  wins, and the quality/titles/longevity split. Seeded pre-career
  wins are capped below elite, since their opponents were paired
  after the fact rather than fought in your career.

## v3.9 — Fightplans and Ringside

- **Fight night now has a full flow:** Tale of the Tape, Bout Rules,
  The Corner, live Ringside playback and Bout Earnings.
- **Eight stock fightplans** plus fully custom plans: stance, preferred
  range, mentality, separate instructions for when hurt or ahead,
  clinching behaviour, and shot selection, work rate, targeting and
  responses for long, mid and close range.
- **Saved fightplans** live in the career save and can be loaded or
  deleted from the corner. Older saves load with an empty plan library.
- **Range is contested**, using reach, footwork, jab, strength,
  aggression and ring size. Clinching can smother damage and steal
  recovery, but strict referees tolerate less of it.
- **The opposing corner adapts.** It starts from style and reach, then
  changes plan when hurt, behind late, protecting a lead, or being
  outlanded. CPU bouts use the same adaptive corners.
- **Corner advice uses evidence** from the last round: range control,
  accuracy, body work, score, health and energy, with a one-tap
  suggested plan.
- **Live Ringside** shows the round clock, moving fighters in the ring,
  consciousness/core/energy, commentary events, total/jab/power punch
  stats, work rate, accuracy and range control. Pause, skip, or watch
  at 1x, 2x, 4x, 8x or 16x.
- **Named judges have tastes** for damage, aggression or clean
  punching. Referees have separate clinch and injury tolerances.
- **Throw in the towel** between rounds, then see the full earnings
  breakdown: gross purse, each share, gate, gym gate share and total
  paid to your gym. Draws now split the purse equally.

## v3.9h — Offer acceptance fix

- Accepted offers now book whichever way round the sanctioning bodies allow.
  A higher-ranked camp calling out your man no longer collapses just because
  your man could not challenge upward himself.
- Rest, injury, bans and outside-life unavailability are checked against the
  fight date. A man recovering now can accept a bout dated after he is clear.
- The Offers screen now shows the result of accepting, declining or a
  collapsed deal instead of leaving the reason buried in News.

## v4.0 — Local Scene

- Every division-region keeps a local scene: at least six men and four
  women in Generated, Mixed and Real + Journeymen careers. Thin scenes
  are topped up with club fighters on new careers, yearly intake and
  when an existing save loads.
- Offers come from local fighters first. Regional and National men are
  offered home opponents before neighbouring regions and the wider
  world, and their camps are contacted before World-level names.
- A Regional or National fighter can always take a home journeyman for
  rounds, even when the world rankings put them far apart.
- Pure Real stays all-real with no generated fill. Its Regional men may
  travel to neighbouring real scenes so a thin local division cannot
  stall their progression.

## v4.1 — Weight Reality

- Every fighter has a natural frame division. A normal career moves at
  most two divisions up and one down from it. Three up is reserved for
  rare tall elite fighters. Welterweights no longer bulk into
  heavyweights.
- CPU camps manage diet around the frame instead of bulking or cutting
  forever. Weight drift mean-reverts toward the division limit and is
  clamped to a realistic band.
- Division moves need 78 weeks between them, and CPU weight moves are
  much rarer.
- Existing generated fighters who already drifted far beyond their
  height frame are repaired to a division their body can carry when a
  save loads. Real fighters keep their real division. Sandbox decree
  can still override the frame.

## v4.2 — Ranking Reality

- Unrated fighters are ordered by record evidence and rating below rated
  men. A winless club fighter can no longer sit at #1 in a thin
  division because everyone has zero BoxRec points.
- Tier labels need proof. Elite Contender requires a top-five rank,
  78+ overall and at least ten wins. A losing record is a journeyman
  record whatever the division size.
- Circuit level is capped by proven level, so low-rated losing fighters
  are not World-circuit men. Existing saves repair inflated circuits.
- GOAT title legacy scales with opposition quality actually beaten, and
  early careers carry a maturity discount. A 5-0 or 12-0 undisputed
  champion is promising, not an all-time great yet. A proven 30-0
  elite-slayer still builds a real GOAT case.

## v4.2h — Rivalry discount

- GOAT quality no longer pays full value twice for beating the same
  man. The best win over an opponent counts in full, a rematch win
  pays 40 percent, and further wins over him pay 15 percent. Repeat
  draws fade the same way.
- Title and unbeaten bonuses count unique elite opponents and unique
  champions beaten. The displayed champion-win and elite-win counts
  still report the actual wins.

## v4.3 — Earnings out of legacy

- Career earnings no longer add GOAT points. Purses track appeal,
  heat and marketability, so money was paying a popular fighter up
  to 40 legacy points, nearly a full elite win, for selling tickets.
- Awards, tournament wins and legacy bonuses still count in honours.
