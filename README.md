# CabLife

Your calendar, in [Cabby](https://github.com/cabby-lang/cabby): a month, a week, or what's coming. Events have their times, or the whole day, and repeat as lessons and birthdays do. They're kept in calendars of their own colours, with a reminder as each comes up. Where Cabweb syncs, they're the same on each of your computers, through your own sync server. It's in the desktop's look: cards apart, in Cabpatch's Cabby style.

```sh
cablife              # the window
cablife --remind     # no window: reminders only, for the desktop's autostart
```

## Using it

| | |
|---|---|
| **a**, or the bar's box | add quickly: "Lesson with Ada tue 4pm", "Dentist 3 Jan 10:30", "Holiday 28 Dec" (no time: the whole day). The day and time are read as people write them: tomorrow, next friday, in 3 days, 25/12. |
| **n**, New event, a double click on a day (or an hour, in the week) | an event's card: what; **All day** (a switch: one whole day, so it has no End); its **Start** and **End**, each a button with its day and time that opens wheels to choose them (the day, the hour, the minutes five at a time, am or pm: a finger turns them, or the mouse wheel, or a tap above or below; **Ctrl+D** and **Ctrl+E**, then the arrows, Enter); what it is (an event, a special day, or one in the background), how it repeats and until when, its reminder, whose it is (in a household: one or more of you, each tapped on or off), its calendar, where, and notes. Its End stays an hour after its Start until it's chosen itself. A whole day's **Over several days…** chooses its last day (a visit, a trip). An End on a later day makes it go over several days: from its start on the first, the whole of those between, and until its end on the last. What it is, Repeats and Reminder are menus that pop up. **Save** says if it clashes with another of the same people's at the same time (up to three, with their day and time, however far off, and a year of one that repeats); saved again as it is, it's kept anyway. A whole day's reminder is from 9am: on the day, the day before, two days before, or a week before. The card scrolls when it's taller than shows (above a phone's keyboard), keeping the field typed in in sight. **Tab** goes from field to field, **Enter** saves, **Escape** leaves it. |
| A click on an event | its card, to change or remove it (Remove asks once more) |
| **m**, **w**, **g** | the month, the week, what's coming (the next 90 days) |
| **Left**, **Right**, the wheel | the month (or week) before, the one after; in the week, the wheel scrolls the hours |
| **t** | today |
| The side | the little month (a dot under a day with something on), the calendars and the people (a click shows or hides one's), and the holidays shown (a click chooses where's) |
| A finger (a phone's, a touch screen's) | drawn up or down: the week's hours scroll, the month moves to the next (or last), what's coming moves on a day at a time; drawn across, the week or month before or after |
| ☰ (on a phone) | People…, the holidays shown, a new special day, sync now; the views are a menu too |
| **Ctrl+S** | sync now |

Repeats can be every day, every weekday, every week, every fortnight, every month (the 31st falls on a shorter month's last day), or every year, until a day or for ever. Reminders can be as it starts, or 5 minutes up to a day before. A whole day's reminder counts from 9am.

The calendars are Personal, Teaching and Family to begin with. They're kept in `~/.config/cablife/settings` as `calendar NAME COLOUR yes` lines, so you can add your own, or rename and recolour these. The events are kept in `~/.local/share/cablife/events.json`.

### In the background

An event **in the background** (What it is: *In the background*) is shown, as an outlined band across its days, but you're free: nothing clashes with it, and it clashes with nothing. For a visit, a trip, a week someone's staying: you'll still have other things on. (Other calendars call it *show as free*.) An ordinary all-day event is busy: it clashes with what's on that day.

### Special days and holidays

A **special day** (a birthday, an anniversary) is the whole day, every year to begin with, and red: it's in nobody's way, as an event with a time is. The holidays are New South Wales's to begin with (and Australia's), the days off in red, with Easter's, those on a Monday, and Christmas and Boxing Day on a weekend worked out each year; Christmas Eve, New Year's Eve, Mother's and Father's Day and Valentine's Day are marked, not days off. The side (or ☰ on a phone) chooses where's, or none. Kept as `holidays AU-NSW` in its settings.

### People, and a household

Each event is someone's: yours to begin with, by your first name, in a colour of your own (People, at the side or in ☰, changes them). With a household, everyone's events are in one calendar, each in their colour, and each can be shown or hidden.

People, **Invite someone** makes a household (if there isn't one) and a code, like `K7QM-4XPA-9TRD`, which works once, for two days. On their computer or phone, they type it into People, **Or join theirs**, and **Join**. Each person syncs with their own account on the same sync server (Cabweb's), so it's the server's owner's to make the accounts (`cabweb-sync new-account`). The household's events are locked with a key of its own, which the invitation carries locked with the code: the server never sees the code or the key, so it can't read them. An event can be **Private** (the switch on its card): kept in your own account, not the household's, so only you see it, on each of your own computers and phones. **Leave the household** keeps what's here, as your own.

### Alarms

An event's **Alarm** switch (on its card) rings an alarm, not only a notification: at its reminder's time, or as it starts with no reminder (a whole day's from 9am). On a phone it's Android's own alarm clock: the alarm icon in the status bar, the phone woken and CabLife opened over the lock screen with your alarm tone, **Stop** or **Snooze** (five minutes). On a computer, Cabpatch's bar (cabbar) rings it, with a card over everything and a beep, Stop or Snooze; the card says if cabbar isn't running. The next week's are set as CabLife starts (and by `cablife --remind`), and again as events change; only your own, in a household. An event with an alarm doesn't also send its notification where alarms ring.

### Reminders with CabLife closed

`cablife --remind` has no window. It says each reminder as a notification as it comes up, reading the events again each minute. To run it as you log in, add it to Cabpatch's autostart (`cabpatch.spawn_once "cablife --remind"` in config.cby, as cabbar is). The window says reminders too, and the two keep track together of what's been said, so none is said twice.

### On each of your computers

Where Cabweb syncs, CabLife does too, with the same server, account and sync key, so there's nothing more to set up. Events are locked with the sync key before they leave the computer, so the server keeps only what it can't read. It syncs as it starts, every five minutes, and a few seconds after a change; the one changed last wins. An event removed stays removed on your other computers. The server needs to be a `cabweb-sync` that knows CabLife (Cabweb's pull request that adds `cablife`), and, for a household, one that knows households (Cabweb's that adds them).

## Building it

```sh
make                # cablife
make test           # its tests (tests/run.sh; CABWEB_SYNC=path/to/cabweb-sync for a household's)
sudo make install   # with a .desktop file (sudo make uninstall takes it out again)
```

### On Android

`make apk` makes `cablife.apk`: CabLife on a phone, laid out for it (no side; the week as three days; a round + at the foot for a new event; the event's card fitting the screen), syncing with your
server as it does on your computers (sign in to Cabweb's sync from it as
you would there). Its typing brings up the phone's keyboard. Reminders
come while it's open; with it closed, a phone has nothing to run
`cablife --remind` for it yet. It needs Cabby with Android's runtime built
(Cabby's `android/README.md`). CI builds it and adds an event in
Android's emulator.

## Still to come

- calendars added and coloured in the window (for now, in its settings);
- an event moved by dragging it;
- importing a `.ics` (Google Calendar's export);
- CabLife on the phone, with Cabby for Android.
