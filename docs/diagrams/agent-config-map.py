#!/usr/bin/env python3
"""Render the README architecture map. Run: python3 agent-config-map.py > agent-config-map.svg"""
from html import escape

W, H = 1200, 716
BG, PANEL, CARD, LINE = "#0d1117", "#151b24", "#1f2733", "#3b4656"
INK, MUTE = "#f2f5f9", "#b4bfcc"
GOLD, GOLDBG, DARK = "#f2c14e", "#2c2515", "#1a1405"
CYAN, CYANBG = "#5cd6e0", "#0f262b"
TRY, TRYBG = "#ff9fb8", "#231a22"
IDEA, IDEABG = "#b9a6ff", "#1b1a2b"
STY = {"run": (LINE, "", PANEL), "try": (TRY, "9 5", TRYBG), "idea": (IDEA, "2 5", IDEABG)}
o = []

def box(x, y, w, h, fill, stroke="none", dash="", r=9, sw=1.8):
	cap = ' stroke-linecap="round"' if dash == "2 5" else ""
	d = f' stroke-dasharray="{dash}"{cap}' if dash else ""
	o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')

def t(x, y, s, size=15, fill=INK, bold=False, anchor="start"):
	b = ' font-weight="700"' if bold else ""
	a = f' text-anchor="{anchor}"' if anchor != "start" else ""
	o.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}"{b}{a}>{escape(s)}</text>')

def lines(x, y, rows, size=15, fill=MUTE, step=19, anchor="start"):
	for i, s in enumerate(rows):
		t(x, y + i * step, s, size, fill, anchor=anchor)

def seg(x1, x2, y, kind):
	c, dash, sw = {"run": (CYAN, "", 6), "idea": (IDEA, "1 11", 6)}[kind]
	d = f' stroke-dasharray="{dash}"' if dash else ""
	o.append(f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"{d}/>')

def badge(x, y, n):
	o.append(f'<circle cx="{x}" cy="{y}" r="13" fill="{IDEA}"/>')
	t(x, y + 5.5, str(n), 16, DARK, True, "middle")

def bot(x, y, c=INK):
	o.append(f'<path d="M{x} {y-15}v-6" stroke="{c}" stroke-width="2.4" stroke-linecap="round"/><circle cx="{x}" cy="{y-22}" r="2.6" fill="{c}"/>'
		f'<rect x="{x-14}" y="{y-15}" width="28" height="22" rx="7" fill="none" stroke="{c}" stroke-width="2.4"/>'
		f'<circle cx="{x-5.5}" cy="{y-4}" r="2.4" fill="{c}"/><circle cx="{x+5.5}" cy="{y-4}" r="2.4" fill="{c}"/>')

L, M, S, C, R = (20, 470), (498, 140), (646, 218), (872, 162), (1042, 138)

# title and legend
t(20, 45, "Where my agents live, and what connects them", 29, INK, True)
t(20, 70, "agent-config equips them. Entwurf lets them talk. The gaps are what I might build next.", 17, MUTE)
for x, kind, label in ((824, "run", "in use"), (955, "try", "tried"), (1061, "idea", "possible")):
	c, dash, fill = STY[kind]
	box(x, 38, 34, 22, fill, MUTE if kind == "run" else c, dash, 5, 2.2)
	t(x + 42, 55, label, 16, INK)

# 1 how I reach them
y = 84
box(20, y, 618, 58, CARD, LINE)
t(34, y + 25, "Herdr App", 19, INK, True)
t(150, y + 25, "one view of linked machines", 16, INK)
t(34, y + 46, "Local Core · remote Core over SSH · tmux work sessions", 15, MUTE)
for (x, w), k, a, b in ((S, "run", "Telegram and web", "where I talk to the bots"), (C, "try", "Browser, CLI", "one shared chat"), (R, "idea", "Browser", "docs and canvas")):
	c, dash, fill = STY[k]
	box(x, y, w, 58, CARD if k == "run" else fill, c, dash)
	t(x + 12, y + 25, a, 17, INK, True)
	t(x + 12, y + 46, b, 15, MUTE)

# 2 who lives where
y = 150
box(L[0], y, L[1], 252, PANEL, LINE)
t(32, y + 23, "Workstation · supported harnesses", 16, INK, True)
box(M[0], y, M[1], 252, PANEL, LINE)
t(M[0] + 10, y + 23, "More machines", 16, INK, True)
cards, x = [], 28
for w, g, name, rows in ((94, "π", "Pi", ("native TUI", "extensions")), (114, "π", "pi-durable", ("native TUI", "durable module")), (122, "*", "Claude Code", ("native CLI", "skill links")), (100, ">_", "Codex CLI", ("native CLI", "skill links"))):
	box(x, y + 34, w, 138, CARD, LINE)
	cx = x + w / 2
	o.append(f'<circle cx="{cx}" cy="{y+66}" r="20" fill="{BG}" stroke="{INK}" stroke-width="2"/>')
	if name == "pi-durable":
		o.append(f'<circle cx="{cx}" cy="{y+66}" r="25" fill="none" stroke="{CYAN}" stroke-width="2.4" stroke-dasharray="118 40" stroke-linecap="round"/>')
	if g == "*":
		o.append(f'<path d="M{cx} {y+56}v20M{cx-8.7} {y+61}l17.4 10M{cx-8.7} {y+71}l17.4 -10" stroke="{INK}" stroke-width="2.8" stroke-linecap="round"/>')
	else:
		t(cx, y + 73, g, 22 if g == "π" else 17, INK, True, "middle")
	t(cx, y + 117, name, 17, INK, True, "middle")
	lines(cx, y + 139, rows, 15, MUTE, 19, "middle")
	cards.append((x, w, cx)); x += w + 8
for i, name in enumerate(("Remote PTYs", "Herdr Core", "tmux", "Native agents")):
	box(M[0] + 8, y + 34 + i * 35.4, M[1] - 16, 31.8, CARD, LINE, r=7)
	t(M[0] + M[1] / 2, y + 55.5 + i * 35.4, name, 16, INK, False, "middle")

# extensions and settings: only where the harness takes them
y3 = y + 180
box(28, y3, 216, 64, GOLDBG, GOLD)
t(40, y3 + 26, "Two runtime hooks", 18, GOLD, True)
t(40, y3 + 49, "Classic Pi ≠ durable module", 14, INK)
box(252, y3, 230, 64, GOLDBG, GOLD)
t(264, y3 + 26, "Settings", 18, GOLD, True)
t(264, y3 + 49, "merged, not overwritten", 15, INK)
box(M[0] + 8, y3, M[1] - 16, 64, GOLDBG, GOLD)
t(M[0] + 20, y3 + 26, "Per host", 16, GOLD, True)
t(M[0] + 20, y3 + 49, "scoped setup", 14, INK)

# the server house, Cloudflare, Roam
x, w = S
box(x, y, w, 252, PANEL, LINE)
t(x + 12, y + 23, "Oracle Cloud · Linux", 16, INK, True)
bot(x + 29, y + 66)
t(x + 54, y + 67, "Persistent bot homes", 15, MUTE)
t(x + 12, y + 109, "OpenClaw bots", 22, INK, True)
lines(x + 12, y + 134, ("Telegram conversations", "and Entwurf addressing.", "Backend example:", "Claude CLI · Fable"), 15, MUTE, 20)
box(x + 8, y3 + 26, w - 16, 38, CARD, LINE)
t(x + 18, y3 + 50, "Scheduled wake-ups", 15, INK)
x, w = C
box(x, y, w, 252, TRYBG, TRY, "9 5")
t(x + 12, y + 23, "Cloudflare", 16, INK, True)
o.append(f'<path d="M{x+38} {y+78}a15 15 0 0 1 3 -30a22 22 0 0 1 42 -4a17 17 0 0 1 24 16a9.500 9.500 0 0 1 -4 18z" fill="none" stroke="{TRY}" stroke-width="2.4" stroke-linejoin="round"/>')
t(x + 75, y + 71, "π", 21, INK, True, "middle")
t(x + 12, y + 109, "pi-durable", 22, INK, True)
lines(x + 12, y + 134, ("in a Durable", "Object. It gave", "real answers in", "October 2026."), 15, MUTE, 20)
box(x + 8, y3 + 26, w - 16, 38, BG, TRY, "9 5")
t(x + 18, y3 + 50, "Trial, not a rollout", 14, INK)
x, w = R
box(x, y, w, 252, IDEABG, IDEA, "2 5")
t(x + 12, y + 23, "A candidate", 16, INK, True)
o.append(f'<rect x="{x+30}" y="{y+36}" width="76" height="42" rx="6" fill="none" stroke="{IDEA}" stroke-width="2.4"/><path d="M{x+30} {y+47}h76" stroke="{IDEA}" stroke-width="2.4"/><path d="M{x+42} {y+58}h26M{x+42} {y+67}h16" stroke="{IDEA}" stroke-width="2.4" stroke-linecap="round"/><path d="M{x+80} {y+56}l13 5 -6 3 -2 6z" fill="{INK}"/>')
t(x + 12, y + 109, "Pi Roam", 22, INK, True)
lines(x + 12, y + 134, ("A person and", "an agent edit", "the same page.", "Still an alpha."), 15, MUTE, 20)
box(x + 8, y3 + 26, w - 16, 38, BG, IDEA, "2 5")
t(x + 18, y3 + 50, "Not installed", 15, INK)

# the slab this repository owns
y = 410
box(20, y, 844, 70, GOLD)
t(36, y + 45, "agent-config", 30, DARK, True)
t(262, y + 30, "Shared skills, one source of truth", 19, DARK, True)
t(262, y + 54, "memory search · notes · commits · mail and Teams · web search · DMs to me", 15.5, DARK)
for (x, w), k, a in ((C, "try", ("Shared skills:", "not verified")), (R, "idea", ("Shared skills:", "not verified"))):
	c, dash, fill = STY[k]
	box(x, y, w, 70, BG, c, dash)
	lines(x + 14, y + 30, a, 16, INK, 22)

# Entwurf: one line under everything
y = 488
box(20, y, 1160, 104, CYANBG, "#23535a")
ly = y + 28
mx, sx, cx_, rx = 568, 755, 953, 1111
seg(cards[0][2], mx, ly, "run")
seg(mx + 18, sx - 18, ly, "idea"); seg(sx + 18, cx_ - 18, ly, "idea"); seg(cx_ + 18, rx - 18, ly, "idea")
for x in [c[2] for c in cards] + [mx, sx]:
	o.append(f'<circle cx="{x}" cy="{ly}" r="9" fill="{BG}" stroke="{CYAN}" stroke-width="5"/>')
badge((mx + sx) / 2, ly, 1); badge((sx + cx_) / 2, ly, 2); badge(cx_, ly, 3); badge(rx, ly, 4)
t(36, y + 78, "Entwurf", 26, CYAN, True)
t(162, y + 66, "Garden IDs and addressed delivery for supported agents.", 16, INK)
t(162, y + 88, "Cross-host pair is a separate route, not a Herdr connection.", 15, MUTE)
t(sx, y + 66, "Bot addresses", 15, INK, anchor="middle")
t(sx, y + 88, "pair unverified", 15, MUTE, anchor="middle")
t(cx_, y + 66, "No link shown", 15, INK, anchor="middle")
t(rx, y + 66, "Not integrated", 15, INK, anchor="middle")

# what the missing links would open
y = 600
cw = 284
for i, (a, aw, b, rows) in enumerate((
	("bot", 31, "pi-durable", ("Pair a bot with the workstation", "agent and prove a round trip.")),
	("cloud agent", 100, "bot", ("The Cloudflare agent asks", "a bot at home for help.")),
	("cloud agent", 100, "others", ("I send a Cloudflare agent", "to work for another person.")),
	("Pi Roam", 76, "Entwurf", ("After testing, Roam could", "become one more sibling.")),
)):
	x = 20 + i * (cw + 8)
	box(x, y, cw, 96, IDEABG, IDEA, "2 5")
	badge(x + 24, y + 26, i + 1)
	t(x + 46, y + 32, a, 17, INK, True)
	ax = x + 46 + aw + 9
	o.append(f'<path d="M{ax} {y+26}h28" stroke="{IDEA}" stroke-width="3" stroke-dasharray="1 7" stroke-linecap="round"/><path d="M{ax+30} {y+20}l9 6 -9 6z" fill="{IDEA}"/>')
	t(ax + 47, y + 32, b, 17, INK, True)
	lines(x + 14, y + 60, rows, 16, MUTE, 21)

alt = ("agent-config shares skills across supported harnesses, with classic Pi extensions and distinct pi-durable native modules. "
	"Herdr and tmux are terminal surfaces; Entwurf addresses supported agents, including OpenClaw bots. "
	"Cloudflare Pi Durable is a past trial; Roam and cross-host routes shown here are possibilities.")
print(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" role="img" aria-labelledby="t d" font-family="Inter, \'Segoe UI\', \'Helvetica Neue\', Arial, \'Noto Sans\', sans-serif">')
print(f'<title id="t">Where my agents live, and what connects them</title><desc id="d">{escape(alt)}</desc>')
print(f'<rect width="{W}" height="{H}" rx="14" fill="{BG}"/>')
print("\n".join(o)); print("</svg>")
