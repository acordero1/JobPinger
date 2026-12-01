# Job Pinger

A tool that notifies users about upcoming internship application due dates.

## The Problem

Users that apply to a myriad of internships may lose track of where they applied to and by when they should receive an answer. They may also forget that an internship application is due on a specific date and may end up forgetting to apply in time.

## Demo
[Video Drive Link](https://drive.google.com/drive/folders/12YIao_exNDNx61w1NCNTHqVrymIh2Zys?usp=drive_link)

## How It Works

JobPinger is a single script in Bash with five commands that reside in `main.sh`. JobPinger also makes use of an interactive menu `menu.sh` for user ease-of-use that runs off those commands. Exact usage (e.g. actual parameters needed for each command) will be under the Usage section of this README.
- **`add`** saves a new application (company/organization, position, deadline) as one line in `apps.txt`. New applications automatically start with the status `researched` because that is the first step that prospective interns must do to find opportunities in the first place.
- **`list`** shows all applications that the user has added up to this point. The applications are indexed and sorted by deadline.
- **`update`** changes the application's status.
- **`due`** shows all applications due within X days, where X is the number you specify. Due also includes entries with passed deadlines so users can be aware.
- **`notify`** runs the `due` command and pushes its result to one's mobile device, making use of ntfy.

cron runs `notify` every morning so that users get reminded about pending internships upon waking up.

![System diagram](docs/JobPinger-Flowchart.png)
![Eisenhower Matrix](docs/JobPinger-Eisenhower-Matrix.pdf)

## Data Storage

All applications are saved in **`apps.txt`**, with one entry per line and each entry's parts separated by `|`.

```
company|role|deadline|status
```

## How does ntfy work?
[ntfy](https://ntfy.sh) is a service that allows for the pushing of notifications. It uses topics which work like channels, in the same way Discord webhooks post messages to channels. Users are to download the ntfy app, create a topic name, and subscribe to it. So basically, when the notify command runs, the script reads the topic name from the link.txt file and sends the output of due to ntfy.sh/yourtopicname through curl, and then the ntfy app sends it to every phone with subscription to that topic.

## Tech Stack

- **Language:** Bash.
- **Tools:** grep (date format check, numbering lines), sort (ordering by deadline), sed (reading/changing lines), awk (pulling out the deadlines), wc (counting apps), curl (sending notifs), read (user menu input), date (datetime conversion), cron (for running the deadline check every day).
- **Data storage:** txt file called apps.txt which is in the main JobPinger folder
- **External tools:** ntfy for push notifications.

## Setup

**Requirements:** macOS, since JobPinger uses the macOS version of the date command
**Estimated Time:** Nowhere near 5 minutes (much less).

**1. Clone & CD into project folder**

```bash
git clone https://github.com/acordero1/JobPinger.git
cd JobPinger
```

**2. Enable scripts to be runnable**
```bash
chmod +x main.sh menu.sh
```

**3. Test its runnability**
```bash
./main.sh add "SIG" "Janitor" 2026-12-01
# etc.
```

**4. Set up phone notifs (not required)**
1. Install the ntfy app from the App Store
2. In the app, hit the plus (+) button in the top right and invent a niche topic name.
3. Paste that exact name into link.txt, or use `echo "topic name" > link.txt`
4. Test functionality with `./main.sh notify 14`

**5. Get a notification every morning (or whatever time) with cron (not required)**
1. Double check that cron has access to run scripts by going into Mac System Settings, then Privacy and Security, then Full Disk Access, then hit the plus button, then use keystroke Command + Shift + G, locate cron by typing /usr/sbin/cron, and add it.
2. Copy path after running pwd in terminal
3. Open your computer's cron schedule in a text editor like nano
```bash
EDITOR=nano crontab -e
```
4. Add the following line:
```
0 9 * * * cd THE_PATH_YOU_COPIED && ./main.sh notify 14
```
- (0 being the minute, 9 being the hour, so 9:00am or however desired. Uses 24-hour clock, so 10:00pm is 0 22)

5. Save with Control + O keystroke, then hit enter, then exit with keystroke Control + X. Computer must be awake at this time for the push to work, so if you want you can keep your computer on always with `caffeinate -d` in terminal

## Limitations of JobPinger

- This program has only been tested on macOS and is expected to ONLY work on macOS due to the date command.
- `due` shows past deadlines expressed as negative time, which is intentional.
- `update` only changes status, so thus if there are typos there is not currently a way implemented to amend them.
- cron only works if the computer is on

## Usage

```bash
./main.sh add ["company/organization"] ["position"] YYYY-MM-DD
./main.sh list
./main.sh update [number_index] ["status"]
./main.sh due [number_in_days]
./main.sh notify [number_in_days]
```

## Example of Usage
```bash
./main.sh add "SIG" "Quant Trader" 2026-12-02
./main.sh add "Optiver" "SWE" 2026-12-03
./main.sh list
./main.sh update 2 applied
./main.sh due 10
```
```
Quant Trader @ SIG (due 2026-12-02)
SWE @ Optiver (due 2026-12-03)
1:SIG|Quant Trader|2026-12-02|researched
2:Optiver|SWE|2026-12-03|researched
the status of #2 has been updated to: applied
SIG|Quant Trader|2026-12-02|researched (2d1h15m remaining)
Optiver|SWE|2026-12-03|applied (3d1h15m remaining)
```
The time shown depends on when you run it, of course.

## Roadmap

- [x] Add applications
- [x] List all apps sorted by deadline
- [x] update status of app
- [x] Show all upcoming and past deadlines within X days
- [x] Daily deadline check through cron
- [x] ntfy push notifications
- [x] Interactive menus (e.g. choose 1 for Option 1, 2 for Option 2, etc.) instead of typing everything in one long command
- [ ] Pull new internship opportunities from an API
- [ ] Tracking OA dates separately from internship due dates

## Author

Alejandro Cordero, https://github.com/acordero1/