# Configuration

Settings live in one file, `~/.config/bhote/config` (`$XDG_CONFIG_HOME/bhote/config`, or `BHOTE_CONFIG`). It holds plain
`KEY=value` lines and is **never sourced**: bhote reads it line by line, so a value can never run as code. The panel's
settings screen (`,`) and `bhote config set` write it; both check every value against its type. Unknown keys are kept as they are.

Nothing that reaches another machine is on by default: bhote opens no ssh connection until `STORE=remote` or
`REMOTE_AGENTS=on` says so, and talks to kharka only with `STORE=kharka` or `AGENTS_VIA=kharka`.

| Key | Default | Settings screen | |
|---|---|---|---|
| `STORE` | `local` | Data location | `remote` keeps a replica of the tasks on `STORE_MACHINE`; `kharka` merges them with the local [kharka](https://github.com/jakobbeyer/kharka) daemon, which syncs every machine through its hub ([data and sync](data-and-sync.md)). |
| `STORE_MACHINE` | | Data location | The label of a saved herdr machine (`herdr machine list`). |
| `KHARKA` | | kharka binary (with `STORE=kharka` or `AGENTS_VIA=kharka`) | The kharka binary; empty: `kharka` on the `PATH`. The environment variable `KHARKA` comes first. |
| `SYNC_VIA` | `herdr` | Sync through (not with `STORE=kharka`) | How tasks travel to `STORE_MACHINE`: `herdr` (through herdr's own connection; each side pulls from the other) or `ssh` (bhote's own ssh; push and pull). See [data and sync](data-and-sync.md). |
| `PUSH_STATES` | `on` | Push agent states at once (not with `AGENTS_VIA=kharka`) | With `REMOTE_AGENTS` on: when an agent here changes its state, the other machines are told at once through herdr (the plugin action `changed`), so their panels show it within about a second instead of after `REMOTE_EVERY`. |
| `REMOTE_AGENTS` | `off` | Remote agents | List the agents of the other machines, too (`AGENTS_VIA`). |
| `AGENTS_VIA` | `herdr` | Agents through | Where they come from: `herdr` (its saved machines; herdr asks them over its ssh connection) or `kharka` (what [herdr-kharka](https://github.com/jakobbeyer/herdr-kharka) writes on every machine; no ssh between the machines). See [agents through kharka](data-and-sync.md#agents-through-kharka). |
| `MACHINES_OFF` | | one row per machine | Comma-separated labels that stay out even with `REMOTE_AGENTS=on`. |
| `BHOTED` | `auto` | Rust daemon | `auto`: the daemon `bhoted` keeps the task index current when the binary is found (next to the script in `daemon/target/release`, or on the PATH); `off`: bash only. |
| `PANEL_MIN_WIDTH` | `46` | Panel width min | The narrowest the panel's herdr pane may get; after a resize a narrower one is widened again (the agent next to it keeps at least 40 columns). The panels of all tabs and workspaces follow the width of the one you work in (a second after a resize), so they are always equally wide. |
| `PANEL_MAX_WIDTH` | `64` | Panel width max | The widest it may get; a wider one is narrowed again. Also the widest the panel draws. |
| `LOCAL_EVERY` | `3` | Local interval (s) | Seconds between two queries of this machine's agents. |
| `REMOTE_EVERY` | `5` | Remote interval (s) | Seconds between two queries of the other machines (and the regular sync). |
| `TESTS_BUSY` | `on` | Running tests = agent busy | While tests run in an agent's worktree (a live status file in `TEST_STATUS_DIR` named after the worktree folder, not finished, touched in the last 30 s; also a run in the background) the agent counts as busy, not free, and its task is in the status **testing**, whether the agent works or not. When the tests are done the task goes to `now` (the agent works) or to review (the agent is idle). |
| `AUTO_ASSIGN` | `off` | Auto-assign now tasks | A running (`now`) task without an agent goes to the next free agent **of its project** by itself, 20 s after its last change (time to add a description); the agent is checked live first and you get a notification. The project decides which agent comes into question: a task without one gets it from a project name in its title or description (whole words, the longest name wins, two different names of the same length: none; the task then carries `project_auto=1`). Without a project nothing starts: give the task one on its page (*Project*). Agents belong to a project by their repository or workspace (settings › Projects). It runs once per machine: with two machines sharing tasks, switch it on on one of them. |
| `AUTO_ASSIGN_MACHINE` | `any` | Prefer agents on | Whose free agents come first: `any` (this machine first) or a machine label; when none is free there, the others. |
| `AGENT_CAN_CLOSE` | `on` | Agents may close tasks | An agent may set its task to done itself; `off`: only to review, you close it. |
| `AGENT_TOPICS` | `on` | Agents may create tasks | An agent may create tasks with `bhote add` (the bhote skill tells it to when it hands work back or waits); `off`: `bhote add` run by an agent creates nothing (a note on stderr, `null` with `--json`, exit `0`), and the agent goes on without a task. Tasks you create, take or transfer are not affected; the “Question from” tasks are `AUTO_REVIEW`. |
| `AGENT_LISTEN` | `on` | Agents listen by default | Whether agents accept messages from other agents (text in kharka under `handoff/`, a one-line prompt through `herdr.commands`). The ear on an agent's card in the herdr-app switches one agent: the record `listen/<kharka node>/<name>` (the name of its space, letters and digits in lower case) holds `{"listening": false}`; without a record this setting counts. An agent that wants to message another reads the record first. |
| `STASH_LINK` | `off` | Ctrl+S stashes into bhote | Ctrl+S in the terminal of an agent in the herdr Mac app also puts the text of its prompt into the bhote stash (with the agent as a badge; a task made of it is queued on that agent) and passes the key on, so Claude Code stashes it, too. Switching it on binds `bhote.stash` to `ctrl-s` in `~/.config/herdr-app/keys.json`, off removes that binding; `bhote app install` sets it by the setting. |
| `PR_CHECKS_IGNORE` | `codecov/*` | Ignored checks | Checks of pull requests that are left out in the herdr-app (the PRs tab, the cards, the progress): names with `*` as a wildcard, comma-separated. They are not shown, not counted and never turn a pull request red. Meant for a status that the code cannot fix (Codecov says an author is not an activated member of the organization). Empty: none are left out. |
| `CLICK_FOCUS_AGENT` | `on` | A click on a task focuses its agent | A click on a task card shows its agent in herdr and leaves the focus on the agent, so that its grey bar stays in herdr's agent list; `off`: the focus goes back to the bhote panel of that tab (what ⏎ always does). |
| `FINISHED_MINUTES` | `30` | Recently finished: dismiss after (min) | A recently finished card (an agent that stopped without a question) is dismissed by itself after this many minutes; it comes back when the agent works again. `0`: never. |
| `AGENTS_COMPACT` | `off` | Agent overview: counts only | Shows only how many agents are active and how many are inactive instead of the list of agents. The `↕` button at the right end of the divider above the agents switches it. |
| `AGENT_CARDS` | `on` | Cards for agents without a task | A working agent of this machine that has no task gets a card on *Now* by itself (title: what it works on), after 15 s of work; the card goes when the agent stops or gets a task of its own. |
| `NOTIFY` | `on` | herdr notifications | herdr notifications when a task is ready for review or done, and when a waiting task waits too long. |
| `GITHUB_BRANCHES` | `on` | GitHub: agent branches | The git branch the agent of a task works on, as a line under the task (and inline in the search). Each machine reads it for its own agents from their working folder (`.git`, worktrees too) and writes it into the task when it changes. |
| `SLACK_WATCH` | `off` | Watch Slack pins (Claude) | This machine watches the Slack channels pinned to waiting tasks (`bhote slack`) through Claude Code and its Slack connector, and sets a task to review when someone else writes. One machine is enough. |
| `SLACK_EVERY` | `120` | Slack interval (s) | Seconds between two Slack checks; each is one short Claude call (Haiku), and only while a waiting task (or one Slack put under review) has a pin. |
| `CLAUDE_CONFIG_DIR` | | Claude profile | The Claude Code profile the Slack watch (and the wizard) runs in: its folder, e.g. `~/.claude2`. Empty: the one of this process, else `~/.claude`. Set it when the Slack connector lives in a second profile. |
| `API_CACHE_EVERY` | `15` | API cache (s) | Seconds an answer of GitHub or CircleCI is reused while something runs (a quiet answer: 6 times as long, at most 120 s); `bhote refresh` asks again at once ([API cache](monitors.md#api-cache)). |
| `TASK_SYNC` | `on` | Mirror Linear triage | The daemon and the panel run `bhote task sync` now and then (every `API_CACHE_EVERY` x 6 seconds, at most 120; the answers come from the API cache). A source without a key in the secret store is skipped. `bhote task sync` always runs. See [task sources](task-sources.md). |
| `TASK_WRITE` | `off` | Write status back | Marking a mirrored task done goes back to Linear (the issue moves to the Done state of its team). Other status changes stay local. Off: Linear alone decides. See [task sources](task-sources.md). |
| `LINEAR_TEAMS` | – | Linear teams | Team keys (`ENG,OPS`): only their issues **in triage** become tasks. Empty: every team the key sees. The key is the secret `LINEAR_API_KEY`. |
| `SECRET_BROKER_ALLOW` | `gh,git` | Broker policy | What the [secret broker](#secret-broker) runs for a process that cannot reach the keychain (a sandboxed agent): programs, their allowed subcommands and the secrets they get. Read when the broker is installed, not at run time. |
| `DEPLOY_MONITOR` | `off` | Deployment monitor | The last deployments of the projects above the agents ([monitors](monitors.md)). |
| `DEPLOY_EVERY` | `60` | Deploy interval (s) | Seconds between two deployment checks. |
| `DEPLOY_GITHUB` · `DEPLOY_CIRCLECI` | `on` | GitHub Actions · CircleCI | The deployment monitor's modules. |
| `TEST_MONITOR` | `off` | Test monitor | The last test runs above the agents: local runs, status files, CI test jobs. |
| `TEST_EVERY` | `60` | Test interval (s) | Seconds between two test checks. |
| `TEST_LOCAL` · `TEST_GITHUB` · `TEST_CIRCLECI` | `on` | Local runs · GitHub Actions · CircleCI | The test monitor's modules. |
| `TEST_STATUS_DIR` | `~/.cache/bhote/test-status` | Status files | Folder with live test status files (one JSON per suite, format in [Monitors](monitors.md)). |
| `UPDATE_CHECK` | `on` | Check for updates | The collector asks GitHub for the newest `vX.Y.Z` tag every 6 hours. A newer version shows in Settings and in the head of the panel with the command that updates it (`brew update && brew upgrade bhote`, `git -C <checkout> pull`, …). `bhote update` asks right now. |
| `AUTO_REVIEW` | `on` | Review task for a question | An agent that has no task and waits for an answer (herdr status *blocked*) or ends its turn with a question (its last line ends with “?”) gets a review task “Question from <agent>” with the question as its description; it goes when the agent works again. A plain “done, okay” hand-back makes no task. A task in work goes to review when its agent hands back and returns to now when it works again; this also holds for a task the agent put under review itself with `bhote review`. |
| `DEPLOY_PROJECTS_OFF` | | Projects off (deployments) | Comma-separated project names switched off in the Deployments block: the switches in the settings (Connections) write it. |
| `TEST_PROJECTS_OFF` | | Projects off (tests) | The same for the Tests block; the local runs of a project's worktrees (`IMS-wt1` is IMS) go with it. |
| `KHARKA_WATCH_STALE` | `90` | Restart after (s) | `bhote kharka watch` restarts `herdr-kharka` when its entry in kharka (`herdr/<node>`) is older than this. |
| `CLAUDE_MOD` | `on` | Claude Code mod (pane) | Whether the [Claude Code mod](claude-mod.md) shows the task of the agent: the pane (`/task pane`). Off: the mod stays installed but draws nothing and asks bhote for nothing (it asks as `bhote current --json --mod` and gets `{"disabled":true}`). |
| `FRIENDLY_REMINDER` | `on` | Show Friendly Reminder | The Claude Code mod shows now and then, in orange with a dog, a task that waits, is next or is parked, with its description, above the prompt: a reminder at random, not a status. Needs the mod (`bhote mod install`). |
| `MONITOR_ROWS` | `4` | Entries shown | Entries each monitor shows. |
| `CIRCLECI_TOKEN` | – | CircleCI token | CircleCI personal API token (a secret: `bhote config` prints `(set)`); else `$CIRCLECI_TOKEN`, else the secret `CIRCLECI_TOKEN` of the store; the value `secret:NAME` points at a stored secret. |
| `SECRET_BACKEND` | `auto` | Secret backend | Where new secrets are kept by `bhote secret`: `auto`, `keychain`, `secret-tool` or `file`. [Secrets](secrets.md) |
| `SECRET_GUARD` | `warn` | Chat guard | The hook `integrations/claude/hooks/secret-guard.sh`: `off`, `warn` or `block`. |
| `SECRET_CLIP_SECONDS` | `30` | Clear the clipboard after | Seconds a copied secret stays on the clipboard. |
| `ENV_DEFAULT` | `all` | Env run without an environment | `bhote env run` in a folder without a bound environment: `all` secrets with a name of their own, `match` only those the command names (`env run --all` gives all), or `off`. |
| `ENV_INJECT` | `off` | Environments for started services | Services and headless agents started by the panel get the environment of their folder (`bhote env`). |
| `WAIT_REMIND` | `24` | Remind waiting after (h) | Hours after which a waiting task is reminded once (`0` = never). |
| `THEME` | `terminal` | Colours | `terminal`: the terminal's own 16 colours, so bhote follows the terminal theme (and Omarchy's system theme) at once. `catppuccin` and `dracula`: exact truecolor values of that palette. |
| `COLOR_<ROLE>` | | | Overrides one role with `#rrggbb` in either theme. Roles: `TEXT`, `DIM`, `FRAME`, `SELECTION` (background), `ACCENT`, `NOW` (also busy agents), `WAITING`, `REVIEW`, `LATER`, `DONE` (also free agents), `ERROR`. Example: `bhote config set COLOR_NOW '#fab387'`. |
| `SPLASH_AUTOCLOSE` | `on` | Close welcome screen after 15 s | |
| `SPLASH_SECONDS` | `15` | | Seconds until the welcome screen closes itself. |
| `AUTOSTART` | `on` | Auto-start with herdr | The [herdr plugin](herdr-plugin.md) opens the panel when herdr starts. |
| `AGENT_ROWS` | automatic | settings file only | Height of the agent area in rows. |
| `TOPICS_SCOPE` | `all` | Tasks shown | `project`: the panel lists the tasks of its project (the project of the agent in its herdr tab) and those without one; `all`: every task. |
| `CARD_GROUPING` | `ungrouped` | Agent cards: grouping/sorting | `ungrouped`: all cards (review, now, testing, deploying, finished, and the idle agents without a card) in one list, without headings, in the order of the agents in herdr; cards without an agent come after them. `status`: grouped under NOW, TESTING, DEPLOYING, RECENTLY FINISHED and so on, the idle agents as the group IDLE at the end. |
| `DONE_MAX` | `4` | | The last done tasks, shown in their own area above the agents (newest first; `0`: none). |
| `ARCHIVE_DAYS` | `7` | Archive after days | Done, next, waiting and parked tasks untouched for this many days leave the panel (a line counts them); the search and the CLI still reach them (`0`: never). |
| `HOST_LABEL` | `Mac` on macOS, else the host name | | How this machine is called in agent lists. Should match the label other machines use for it in `herdr machine list`. |
| `HERDR_KEYS_MACHINE` | `any` | Keys of machine | The machine whose herdr you type into: the jump key and prefix shown in the panel are read from the `config.toml` of that machine (and shown as on its keyboard: Option on a Mac, Alt elsewhere). `any`: this machine. |
| `JUMP_KEY` | | Jump key (herdr) | The herdr key that jumps between the agent and the bhote panel of the tab (e.g. `prefix+t`; `off` removes it). bhote writes it into herdr's `config.toml` (a block between `# >>> bhote` and `# <<< bhote`) and reloads herdr; a key herdr refuses changes nothing. |
| `FIND_KEY` | | Find key (herdr) | The herdr key that opens `bhote find` as a popup (e.g. `ctrl+alt+t`; on macOS a terminal can send it for ⌘T). Written the same way. |
| `SETUP_DONE` | | | The date the [setup wizard](setup.md) ran on this machine. Empty: it opens at the next start (`bhote config unset SETUP_DONE` brings it back). |
| `PROJECT_COLORS` | – | | Colour of the project captions in the agent list: part-of-name=colour, first match wins (`red teal peach mauve blue green yellow pink orange grey`); other projects are grey. A working agent is orange as a whole, one that needs you red, an idle one grey. |
| `NAME_COLORS` | | | Colour agents by part of their name: `api=teal,web=mauve` (case-insensitive, first match wins). Colours: `red teal peach mauve blue green yellow`. |

Numbers that are not plain digits fall back to their default. Values never contain control characters (they are removed when
written).

## Services (herdr-app)

Dev servers that are not IMS are listed in `~/.config/bhote/servers.json` (Settings › Servers writes it; it is made with two entries the first time):
`[{"id": "marketing", "name": "Marketing", "machine": null, "port": 3002, "url": "http://localhost:3002", "start": "marketing-start", "stop": "marketing-stop"}]`.
`machine` is `null` for this computer, else the name of a herdr machine (shown by its alias, `MACHINE_LABELS`: `omarchy-flo=Omarchy`). A service belongs to one machine: Bilendo on the Mac and Bilendo on Omarchy are two entries, each under its machine in the Servers tab, the overview tile and Settings › Servers (`Copy to Omarchy` makes the second one). On Linux a service starts as a systemd user unit `bhote-svc-<id>` (a program started through `hc exec` does not outlive it); on macOS as a detached process group. The start command runs in the dev shell (`zsh -ic`), detached, with its output in
`~/.cache/bhote/svc/<id>.log` and its process group in `<id>.pid`; the service counts as running while its port answers. Stopping runs the stop command (if any),
then ends the process group and whatever still listens on the port.

A start that does not work shows as `failed` on the service's card, with the last lines of `<id>.log` (the shell's own noise left out): the start command ended and the port does not answer (checked after 6 s), or the port did not answer within 2 minutes. A task `<name> did not start on <machine>` is made in `review`, in the project of the same name, with the key line of the log as its description (140 characters). Start again, or dismiss the card, to clear it.

## Secret broker

On macOS a process outside your login session (a sandboxed agent, ssh, cron) cannot use the Keychain: `bhote secret`, `bhote env run` and `gh` then find nothing ("not readable", "token invalid"). The broker is a small loop in your login session that runs such commands for them: install it **once, in your own terminal** (`bhote secret broker install`, a LaunchAgent). From then on `bhote env run -- gh pr create …` in a process without the keychain hands the command to the broker and prints its output and exit code.

- **A policy, not a program list.** `SECRET_BROKER_ALLOW` is a list of `prog[:sub/sub][=VAR/VAR]`: `gh,git` means `gh pr|issue|run|api|repo|release|workflow|status|search` and `git push|fetch|pull|clone|ls-remote`, each with the secrets `GH_TOKEN` and `GITHUB_TOKEN` (when they are in the store). Another program has to say what it needs: `curl=MY_TOKEN` (no subcommand list: any subcommand; no `=`: no secrets). A variable that has another name than its secret is `VAR:SECRET`: `curl=IMS_PROD_API_KEY:IMS_PROD_READ_API_KEY`. The broker reads the policy **once, from the environment of its LaunchAgent**, which `bhote secret broker install [SPEC]` writes in your own terminal (SPEC, else the setting, else the default). Changing the setting later does nothing until you install again; a file or a request cannot widen it.
- **The caller chooses nothing but the command and the folder.** Not the environment, not the secrets (`env run NAME` and the folder bindings do not apply through the broker), and the subcommand has to stand right after the program name (no option before it). The folder must be below your home.
- **git and gh run in a clean setup.** A git configuration of the broker (your name, e-mail, pull and push settings, url rewrites; the token of `gh` as credential helper), no hooks, no fsmonitor, no pager, editor or browser. A repository whose own configuration sets something that runs a program (`core.sshCommand`, a credential helper, an alias, a filter, `uploadpack` ...) is refused, as are `--upload-pack`, `--receive-pack`, `--exec`, `--config`, `clone -c`, `ext::` URLs.
- A caller that stops (Ctrl-C) ends the command in the broker, process group included; a command that runs longer than ten minutes is ended. A request is claimed with a rename: it runs once.
- **What this does not do:** the broker still runs as you, outside the sandbox of the one who asks. `gh api` can do whatever the token can, and `gh pr checkout`/`git pull` bring in files of a remote. Allow more programs only on purpose; `bhote secret broker status` shows the installed policy.
- Requests are files in `~/.local/share/bhote/broker/` (0700, your user only).
- Every request is logged in `~/.local/share/bhote/secret-broker.log` (`bhote secret broker log`): time, the first words of the command, folder, refusals, the names of the variables it got (never a value), exit code, never the output.
- `bhote secret broker status | log | uninstall`.
