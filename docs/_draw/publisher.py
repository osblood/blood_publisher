"""All drawings of the two books on Publisher. Run: python3 docs/_draw/publisher.py
The pieces are those of ../blood_finder/docs/_draw, the icons those of ../poraui: both repositories beside this one."""
import os, sys, shutil
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '../../../blood_finder/docs/_draw'))
import kit
from kit import *
kit.OUT = os.path.join(HERE, '../blood_publisher_specs/svg')

# ── the screens ──
TABS = ['Overview', 'Sites', 'Secret links', 'Brands', 'Sources', 'All books', 'Problems (3)', 'Settings']
TAB_END = 46 + sum(wide(t, 12.5, 500) + 30 for t in TABS) + 24
def app(p, title, sub, buttons, tab=None):
    """The app in its window. Gives where the content begins: x, y, width."""
    p.box(0, 0, p.w, p.h, 'desk', 14); p.shadow(20, 20, p.w - 40, p.h - 40, 12, 6); p.box(20, 20, p.w - 40, p.h - 40, 'bg', 12, 'line')
    p.box(21, 21, p.w - 42, 37, 'card', 11); p.box(21, 45, p.w - 42, 13, 'card'); p.line(21, 58, p.w - 21, 58)
    for i, c in enumerate(['#ff5f57', '#febc2e', '#28c840']): p.add(f'<circle cx="{40 + i * 18}" cy="40" r="5.5" fill="{c}"/>')
    p.icon('server', 100, 32, 15); p.text(122, 44.5, 'This Hero', 12.5, 'mute')
    x, w = 46, p.w - 92
    p.text(x, 96, title, 22, 'ink', 700); p.text(x, 117, sub, 13, 'mute')
    bx = x + w
    for t, k, ic in reversed(buttons): bw = wide(t, 13, 500) + 28 + (20 if ic else 0); bx -= bw; p.button(bx, 80, t, k, ic, 32, bw); bx -= 10
    if tab is None: return x, 140, w
    tx = x + 4; tw = sum(wide(t, 12.5, 500) + 30 for t in TABS) + 8; p.box(x, 136, tw, 36, 'line', 18, op=.55)
    for t in TABS:
        q = wide(t, 12.5, 500) + 30
        if t == tab: p.box(tx, 140, q, 28, 'card', 14)
        p.text(tx + q / 2, 158.5, t, 12.5, 'ink' if t == tab else 'mute', 500, 'middle'); tx += q
    return x, 190, w
def table(p, x, y, w, cols, rows, row=36, on=None):
    """cols: (title, width, right). A cell: text, or (text, tone) for a pill, or ('mono', text)."""
    p.box(x, y, w, 28, 'line', 8, op=.5); cx = x + 12
    for t, cw, r in cols: p.text(cx + cw - 16 if r else cx, y + 18.5, t, 12, 'mute', 500, 'end' if r else 'start'); cx += cw
    y += 28
    for n, q in enumerate(rows):
        if n == on: p.box(x, y + 1, w, row - 1, 'tint', 7)
        cx = x + 12
        for (t, cw, r), v in zip(cols, q):
            if isinstance(v, tuple) and v[0] == 'mono': p.text(cx, y + row / 2 + 4.5, v[1], 12, 'ink', mono=True)
            elif isinstance(v, tuple): p.chip(cx - 2, y + row / 2 - 10, v[0], v[1], v[1] + '_t' if v[1] in ('green', 'amber', 'blue', 'purple') else 'soft')
            else: p.text(cx + cw - 16 if r else cx, y + row / 2 + 4.5, v, 13.5 if cx == x + 12 else 13, 'ink', 500 if cx == x + 12 else 400, 'end' if r else 'start', room=cw - 18)
            cx += cw
        y += row; p.line(x, y, x + w, y)
    return y
def field(p, x, y, w, label, value, hint=None, mono=False, drop=False, empty=False):
    p.text(x, y + 12, label, 12.5, 'mute', 500); p.box(x, y + 20, w, 34, 'soft', 8, 'line'); p.text(x + 12, y + 41.5, value, 13, 'faint' if empty else 'ink', mono=mono)
    if drop: p.icon('chevron-down', x + w - 26, y + 30, 14)
    if hint: p.text(x, y + 71, hint, 12, 'mute')
    return y + (84 if hint else 66)
def code(p, x, y, w, lines, size=12.5):
    h = len(lines) * 19 + 22; p.box(x, y, w, h, 'soft', 9, 'line')
    for i, l in enumerate(lines): p.text(x + 14, y + 25 + i * 19, l, size, 'mute' if l.startswith('#') else 'ink', mono=True)
    return y + h
def note_row(p, all):
    for n, a, b in all: p.note(a, b, n)

def s_sites():
    p = Pic(1180, 560, 'The tab Sites'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', [('Check for new versions', 'line', None), ('Who read what', 'line', 'chart-column'), ('New link', 'main', 'link'), ('New site', 'line', 'plus')], 'Sites')
    table(p, x, y, w, [('Site', 300, 0), ('Address', 250, 0), ('Books', 90, 1), ('Readers', 170, 0), ('Brand', 150, 0), ('State', 90, 0)], [
        ('Blood OS Manuals', ('mono', '/osblood/'), '44', 'Everybody', '', ('On', 'green')), ('Ledger & Router', ('mono', '/ledger/'), '13', 'Everybody', '', ('On', 'green')), ('Your Own Cloud', ('mono', '/cloud/'), '6', 'With a login', '', ('On', 'green')),
        ('Partner X', ('mono', '/partner-x/'), '6', 'With a login', 'partner_x', ('On', 'green')), ('Lhumina', ('mono', '/lhumina/'), '3', 'Everybody', '', ('On', 'green')), ('Spring offer', ('mono', '/spring/'), '2', 'With a login', '', ('Off', 'mute'))])
    p.text(x, 512, 'Every 5 minutes the repositories are checked, and books that changed are made again.', 12.5, 'mute'); note_row(p, ((1, TAB_END, 154), (2, 574, 96), (3, 30, 352))); p.save('screen_sites')

HEAD = [('Check for new versions', 'line', None), ('Who read what', 'line', 'chart-column'), ('New link', 'main', 'link'), ('New site', 'line', 'plus')]
WRONG = (('Book not made', 'red', 'Price list 2027', 'names that are used twice: image offer.png'), ('Link or picture', 'amber', 'SuperStack', 'picture that is not there: img/rack.png'), ('Source', 'red', '@scans', '/data/scans is not there'))
def s_overview():
    p = Pic(1180, 600, 'The tab Overview, where the app opens'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', HEAD, 'Overview'); q = (w - 36) / 4
    for i, (a, b, c, k) in enumerate((('Problems', '2', '1 warning', 'red'), ('Being made', '1', 'books in the line', 'ink'), ('Sites', '6', '3 for everybody', 'ink'), ('Read in 7 days', '134', '10 readers, 3 h 47 min', 'ink'))):
        X = x + i * (q + 12); p.box(X, y, q, 84, 'card', 12, 'line'); p.text(X + 16, y + 24, a, 12.5, 'mute'); p.text(X + 16, y + 51, b, 23, k, 700); p.text(X + 16, y + 71, c, 12, 'mute')
    y += 98; p.box(x, y, w, 166, 'card', 12, 'line'); p.text(x + 18, y + 28, 'What needs you', 14.5, 'ink', 600)
    for i, (k, c, t, l) in enumerate(WRONG):
        Y = y + 42 + i * 40; p.chip(x + 18, Y + 6, k, c if c == 'amber' else 'red', 'amber_t' if c == 'amber' else 'soft'); p.text(x + 150, Y + 15, t, 13.5, 'ink', 500); p.text(x + 150, Y + 31, l, 12, 'mute'); p.button(x + w - 76, Y + 5, 'Look', 'soft', h=27)
    y += 180; p.box(x, y, w, 62, 'card', 12, 'line'); p.text(x + 18, y + 26, 'Links that end soon', 14.5, 'ink', 600); p.text(x + 18, y + 47, 'Kim, Example Bank', 13, 'ink'); p.text(x + w - 92, y + 36, 'Until 10 January 2027', 12, 'mute', at='end'); p.button(x + w - 78, y + 18, 'Open', 'soft', h=27)
    p.text(x, y + 84, 'Last checked for new versions: today 05:12. Again every 5 minutes.', 12.5, 'mute'); note_row(p, ((1, 30, 232), (2, 30, 330), (3, 30, 508))); p.save('screen_overview')

def s_problems():
    p = Pic(1180, 470, 'The tab Problems'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', HEAD, 'Problems (3)')
    p.text(x, y + 20, 'Sites, brands and sources are looked at every minute. What is right again goes by itself.', 12.5, 'mute'); p.button(x + w - 90, y, 'Look now', 'line', None, 32, 90); p.switch(x + w - 290, y + 5, False); p.text(x + w - 244, y + 20, 'Also what is solved', 13)
    table(p, x, y + 46, w, [('Problem', 440, 0), ('Kind', 160, 0), ('On', 190, 0), ('Since', 160, 0), ('State', 110, 0)], [(t, k, o, s, ('Error', 'amber') if c == 'red' else ('Warning', 'mute')) for (k, c, t, l), o, s in zip(WRONG, ('spring', 'cloud, partner-x', ''), ('Today 05:10', 'Yesterday 16:42', '30 Dec 2026'))], 40)
    note_row(p, ((1, x + w - 306, 205), (2, 30, 324))); p.save('screen_problems')

def s_problem():
    p = Pic(1180, 546, 'One problem: what was said, since when, and what to do'); x, y, w = app(p, 'Price list 2027', 'sales/prod_info/price_list', [('All problems', 'line', 'arrow-left'), ('Make it again', 'main', None)])
    p.box(x, y, w, 46, 'amber_t', 10); p.text(x + 18, y + 28, 'This book cannot be made. Readers keep the last page that was good.', 13.5, 'ink', 500); y += 60
    p.box(x, y, w, 124, 'card', 12, 'line'); p.text(x + 18, y + 28, 'What was said', 14.5, 'ink', 600); code(p, x + 18, y + 42, w - 36, ['hdocs: names that are used twice:', 'image offer.png: 02_prices.md, 05_offer.md']); y += 138
    p.box(x, y, w, 118, 'card', 12, 'line'); p.text(x + 18, y + 28, 'About it', 14.5, 'ink', 600)
    for i, (a, b) in enumerate((('Since', 'Today 05:10'), ('How often', '4'), ('On the sites', 'spring'))): p.text(x + 18, y + 52 + i * 22, a, 13, 'mute'); p.text(x + 170, y + 52 + i * 22, b, 13)
    y += 130; q = x + p.button(x, y, 'Open the site spring', 'line') + 10; p.button(q, y, 'Take it off the list', 'line'); note_row(p, ((1, 1150, 96), (2, 30, 262))); p.save('screen_problem')

def s_settings():
    p = Pic(1180, 590, 'The tab Settings'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', HEAD, 'Settings')
    for h, t, d, a, b in ((96, 'Address', 'Where people reach this publisher. Links start with it.', 'https://publisher.example.com', (('Change', 27),)), (96, 'New versions', 'The Forge and the sources are checked by themselves. A book that changed is made again.', 'Every 5 minutes. Last checked today 05:12: all was up to date.', (('Save', 27),)), (134, 'Temp space', 'All pages and PDFs. They are made again when they are lost, and removed when nobody needs them.', '1,351 files, 1,062 MB. 12 are not used any more.', (('Clean up now', 27), ('Make all again', 69)))):
        p.box(x, y, w, h, 'card', 12, 'line'); p.text(x + 18, y + 28, t, 14.5, 'ink', 600); p.text(x + 18, y + 48, d, 12.5, 'mute'); p.text(x + 18, y + 76, a, 13, 'ink', mono=t == 'Address')
        for n, dy in b: q = wide(n, 13, 500) + 28; p.button(x + w - 18 - q, y + dy, n, 'line', None, 32, q)
        y += h + 12
    p.save('screen_settings')

def s_site():
    p = Pic(1180, 872, 'One site: its page, its brand, its books, its files and its readers'); x, y, w = app(p, 'Partner X', '/partner-x/', [('All sites', 'line', 'arrow-left'), ('Open the site', 'line', 'globe'), ('Who read it', 'line', 'chart-column'), ('Save', 'main', None)])
    p.box(x, y, w, 312, 'card', 12, 'line'); i = x + 20; iw = w - 40; p.text(i, y + 30, 'The page', 15, 'ink', 600)
    field(p, i, y + 42, iw / 2 - 10, 'Title', 'Your Own Cloud'); field(p, i + iw / 2 + 10, y + 42, iw / 2 - 10, 'Address', 'partner-x', mono=True)
    p.switch(i, y + 116, True); p.text(i + 46, y + 131, 'On: readers can open it', 13); p.switch(i + iw / 2 + 10, y + 116, False); p.text(i + iw / 2 + 56, y + 131, 'Everybody may read, without a login', 13)
    field(p, i, y + 148, iw, 'Brand', 'Partner X  (partner_x)', 'Other words, colours and pictures, without a change in the books. Empty: the books as they are.', drop=True); field(p, i, y + 232, iw, 'Look like', 'Type a title or a repository', drop=True, empty=True)
    yy = y + 326; p.box(x, yy, w, 148, 'card', 12, 'line'); p.text(i, yy + 30, 'What we offer', 15, 'ink', 600)
    for k, (t, d) in enumerate((('What We Offer, and Why', 'sales/prod_info/what_we_offer  →  what-we-offer/'), ('SuperStack', 'sales/prod_info/superstack  →  superstack/'))):
        p.text(i, yy + 56 + k * 44, t, 13.5, 'ink', 500); p.text(i, yy + 73 + k * 44, d, 11.5, 'mute', mono=True); p.chip(x + w - 320, yy + 52 + k * 44, 'Page and PDF'); q = x + w - 218
        for b in ('Up', 'Change', 'Remove'): q += p.button(q, yy + 48 + k * 44, b, 'soft', h=27) + 6
    yy += 160; p.box(x, yy, w, 100, 'card', 12, 'line'); p.text(i, yy + 28, 'Files', 15, 'ink', 600)
    for k, (t, s, m, d) in enumerate((('What We Offer, and Why', '1.2 MB', '3.0 MB', 'Today 05:12'), ('SuperStack', '1.4 MB', '3.1 MB', 'Today 05:12'))): Y = yy + 57 + k * 28; p.text(i, Y, t, 13.5, 'ink', 500); p.text(i + 400, Y, 'Page ' + s, 12.5, 'mute'); p.text(i + 510, Y, 'PDF ' + m, 12.5, 'mute'); p.text(i + 620, Y, d, 12.5, 'mute'); p.chip(i + 740, Y - 14, 'Ready', 'green', 'green_t'); p.button(x + w - 150, Y - 17, 'Page', 'soft', h=25); p.button(x + w - 74, Y - 17, 'PDF', 'soft', h=25)
    yy += 112; p.box(x, yy, w, 84, 'card', 12, 'line'); p.text(i, yy + 28, 'Readers', 15, 'ink', 600); p.text(i, yy + 48, 'Who may read when the site is not for everybody.', 12.5, 'mute'); p.chip(i, yy + 56, 'partner_team', 'ink', 'soft', 'user'); p.button(x + w - 130, yy + 27, 'Set login', 'line')
    note_row(p, ((1, 30, 306), (2, 30, 500), (3, 30, 660), (4, 30, 772))); p.save('screen_site')

def s_brands():
    p = Pic(1180, 420, 'The tab Brands'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', [('Who read what', 'line', 'chart-column'), ('New link', 'main', 'link'), ('New site', 'line', 'plus')], 'Brands')
    p.text(x, y + 20, 'A brand gives a site other words, colours and pictures. The books stay as they are.', 13, 'mute'); p.button(x + w - 122, y, 'New brand', 'line', 'plus', 32)
    table(p, x, y + 46, w, [('Brand', 220, 0), ('Title', 260, 0), ('Used by', 300, 0), ('Files', 100, 1), ('State', 140, 0)], [(('mono', 'partner_x'), 'Partner X', 'partner-x', '7', ('Good', 'green')), (('mono', 'ourworld_dark'), 'OurWorld', 'evening, press', '6', ('Good', 'green')), (('mono', 'city_y'), 'City Y', 'No site', '5', ('Look at it', 'amber'))]); p.save('screen_brands')

def s_brand():
    p = Pic(1180, 960, 'One brand: how it looks, its files, its rules, and a place to try them'); x, y, w = app(p, 'Partner X', 'Used by partner-x', [('All brands', 'line', 'arrow-left'), ('Add a file', 'line', 'plus')])
    p.box(x, y, w, 124, 'card', 12, 'line'); p.text(x + 18, y + 27, 'How it looks', 14.5, 'ink', 600); p.box(x + 18, y + 38, 140, 72, '#16324f', 8); p.text(x + 88, y + 79, 'Picture', 12, '#d3e0ef', at='middle'); p.box(x + 178, y + 40, 26, 26, '#0f766e', 6); p.text(x + 214, y + 59, 'Partner X', 17, 'ink', 700); p.button(x + 178, y + 78, 'Picture behind the page', 'line', 'upload', 30); p.button(x + 384, y + 78, 'Logo', 'line', 'upload', 30); y += 136
    e = table(p, x, y, w, [('File', 360, 0), ('What it does', 520, 0), ('Size', 190, 1)], [(('mono', f), d, s) for f, d, s in (('brand.toml', 'Title, words, and what is left out', '612 B'), ('site.css', 'Colours and sizes of the page', '2 KB'), ('book.css', 'Colours of every book', '309 B'), ('logo.svg', 'Logo above the title', '3 KB'), ('background.jpg', 'Picture behind the page', '177 KB'), ('pages/superstack/images/cover.svg', 'In place of a file of a book', '8 KB'))], 31, on=0)
    y = e + 14; p.box(x, y, w, 284, 'card', 12, 'line'); p.text(x + 18, y + 28, 'brand.toml', 14.5, 'ink', 600)
    code(p, x + 18, y + 40, w - 36, ['title = "Partner X"', 'line  = "Your own cloud, in your own building"', '', '[[replace]]                       # words', 'find = "OurWorld Venture"', 'with = "Partner X"', '', '[[leave_out]]                     # a part with its heading', 'heading = "Sold Through*"']); p.button(x + w - 92, y + 246, 'Save', 'main', h=28)
    y += 298; p.box(x, y, w, 104, 'card', 12, 'line'); p.text(x + 18, y + 27, 'Try the words', 14.5, 'ink', 600); p.box(x + 18, y + 40, w / 2 - 70, 46, 'soft', 8, 'line'); p.text(x + 32, y + 68, 'OurWorld Venture builds your cloud.', 13); p.icon('arrow-right', x + w / 2 - 36, y + 55, 17); p.text(x + w / 2, y + 68, 'Partner X builds your cloud.', 14, 'ink', 600); p.button(x + w - 74, y + 48, 'Try', 'line')
    note_row(p, ((1, 30, 200), (2, 30, 308), (3, 30, 586), (4, 30, 848))); p.save('screen_brand')

def s_sources():
    p = Pic(1180, 410, 'The tab Sources'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', [('Who read what', 'line', 'chart-column'), ('New link', 'main', 'link'), ('New site', 'line', 'plus')], 'Sources')
    p.text(x, y + 20, 'Books of the repositories in the code folder are always there. Here stand the other places.', 13, 'mute'); p.button(x + w - 126, y, 'New source', 'line', 'plus', 32); p.button(x + w - 284, y, 'Take what is new', 'line', None, 32, 148)
    table(p, x, y + 46, w, [('Source', 200, 0), ('Kind', 110, 0), ('Where', 440, 0), ('Books', 90, 1), ('State', 240, 0)], [(('mono', '@partner_books'), 'Git', ('mono', 'https://git.example.com/books.git'), '4', ('Good', 'green')), (('mono', '@notes'), 'Foundry', ('mono', 'company_notes'), '2', ('Good', 'green')), (('mono', '@scans'), 'Folder', ('mono', '/data/scans'), '0', ('/data/scans is not there', 'amber'))])
    p.save('screen_sources')

def s_links():
    p = Pic(1180, 560, 'The tab Secret links, with a new link'); x, y, w = app(p, 'Publisher', 'Pages with your books, for people outside', [('Who read what', 'line', 'chart-column'), ('New link', 'main', 'link'), ('New site', 'line', 'plus')], 'Secret links')
    p.add('<g opacity=".4">'); table(p, x, y + 8, w, [('For', 250, 0), ('Opens', 280, 0), ('Tags', 150, 0), ('Views', 90, 1), ('Read', 110, 1), ('State', 120, 0)], [('Kim, Example Bank', 'Your Own Cloud', 'offer', '12', '48 min', ('On', 'green')), ('Board', 'Budget 2027 (PDF)', 'board', '5', '', ('On', 'green')), ('Press', 'Spring offer', 'press', '0', '', ('Over', 'mute'))]); p.add('</g>')
    X, Y, W = 330, 180, 520; p.panel(X, Y, W, 340, 14); p.text(X + 24, Y + 36, 'New link', 17, 'ink', 600); q = field(p, X + 24, Y + 48, W - 48, 'Opens', 'A whole site: Partner X', 'All its books, without its login.', drop=True); q = field(p, X + 24, q, W - 48, 'Name', 'Kim, Example Bank'); field(p, X + 24, q, W / 2 - 34, 'How many', '1'); field(p, X + W / 2 + 10, q, W / 2 - 34, 'Works until', '31 January 2027'); p.button(X + W - 118, Y + 292, 'Make link', 'main', h=32); p.button(X + W - 206, Y + 292, 'Cancel', 'soft', h=32); p.save('screen_links')

def s_rebrand():
    p = Pic(1180, 470, 'The same books, without a brand and in one'); p.box(0, 0, 1180, 470, 'bg', 14)
    for k, (addr, bg, head, sub, acc, t, line, a, b) in enumerate((('/cloud/', '#071226', 'Your Own Cloud', '', '#8fc1f2', '#d3e0ef', '#1b3352', 'OurWorld Venture', 'Sold through the local channel'), ('/partner-x/', '#fbf7f0', 'Partner X', 'Your own cloud, in your own building', '#0f766e', '#57534e', '#e3dccf', 'Partner X', None))):
        x = 24 + k * 578; p.shadow(x, 50, 554, 396, 10); p.box(x, 50, 554, 396, bg, 10, 'line'); p.box(x, 50, 554, 30, 'card', 10); p.box(x, 68, 554, 12, 'card'); p.box(x + 90, 56, 374, 18, 'soft', 9); p.text(x + 277, 69, 'publisher.example.com' + addr, 11, 'mute', at='middle')
        p.text(x, 34, ('Without a brand', 'With the brand partner_x')[k], 14, 'ink', 600); ink = '#ffffff' if k == 0 else '#1c1917'; y = 124
        if k: p.box(x + 30, 98, 24, 24, acc, 6); p.text(x + 62, 115, 'PARTNER X', 12, acc, 700); y = 152
        p.text(x + 30, y, head, 25, ink, 700)
        if sub: p.text(x + 30, y + 23, sub, 13, t); y += 22
        for n, (ti, li) in enumerate((('What We Offer', f'By {a}'), ('SuperStack', 'One machine for all your apps'))):
            bx = x + 30 + n * 252; p.box(bx, y + 24, 240, 92, '#0d1f3c' if k == 0 else '#ffffff', 8, line); p.text(bx + 14, y + 50, ti, 14, ink, 600); p.text(bx + 14, y + 69, li, 11.5, t, room=216); p.text(bx + 14, y + 99, 'Read', 12.5, acc, 600); p.text(bx + 60, y + 99, 'PDF', 12.5, acc, 600)
        y += 142; p.text(x + 30, y, 'In the book', 11.5, acc, 600); p.text(x + 30, y + 21, f'{a} delivers and installs.', 13.5, ink)
        if b: p.text(x + 30, y + 44, b, 13.5, ink, 600); p.text(x + 30, y + 64, 'A local company sells it, and …', 13, t)
        else: p.text(x + 30, y + 44, 'The next part follows at once.', 13.5, ink)
    p.save('rebrand')

def s_finder():
    import parts
    p = Pic(1180, 560, 'A site of Publisher as a drive in the finder'); D = [('Size', 84, 1), ('Modified', 132, 0), ('Kind', 104, 0)]
    old = parts.SIDE; parts.SIDE = [('Publisher', [('book-open', 'osblood', 'red'), ('book-open', 'partner-x', 'red'), ('book-open', 'ledger', 'red')]), ('Foundry', [('database', 'publisher', 'purple'), ('database', 'contracts', 'purple')]), ('This computer', [('house', 'Home', 'mute')]), ('Code', [('code', 'Repositories', 'blue')]), ('Builds', [('package', 'blood_code', 'green')])]
    x, y, w, h = parts.frame(p, 20, 20, 1140, 520, 'Publisher', sel='partner-x'); parts.SIDE = old; a = (w - 8) / 2
    r = parts.pane(p, x, y, a, h, [('publisher', 'partner-x', 1, 0)], 'publisher', 'partner-x', ['books', 'superstack'], on='focus', status='2 items', right='only to read'); parts.lines(p, r, D[:2], [('superstack.html', 0, '1.4 MB', 'Today 05:12'), ('superstack.pdf', 0, '3.1 MB', 'Today 05:12')], (1,), 1)
    r = parts.pane(p, x + a + 8, y, a, h, [('foundry', 'publisher', 1, 0)], 'foundry', 'publisher', ['brands', 'partner_x'], status='6 items', right='can be changed'); parts.lines(p, r, D[:2], [('pages', 1, '—', 'Yesterday'), ('background.jpg', 0, '177 KB', '30 Dec 2026'), ('book.css', 0, '309 B', 'Today 04:55'), ('brand.toml', 0, '612 B', 'Today 05:10'), ('logo.svg', 0, '3 KB', '30 Dec 2026'), ('site.css', 0, '2 KB', 'Today 04:58')]); p.save('screen_finder')

# ── the drawings that explain ──
from figures import start, card
def f_parts():
    p = start(1100, 430, 'From the source of a book to its reader')
    for i, (ic, c, t, a) in enumerate((('code', 'blue', 'Code folder', 'every repository'), ('git-branch', 'blue', 'Git', 'also of others'), ('database', 'purple', 'Foundry', 'a repository'), ('folder', 'amber', 'A folder', 'on this Hero'))): y = 30 + i * 74; card(p, 24, y, 190, 62, t, (a,), ic, c); p.path([(214, y + 31), (244, y + 31), (244, 172), (284, 172)], arrow=i == 0)
    card(p, 290, 112, 220, 122, 'hpub', ('finds the books, puts on', 'the brand, asks hdocs', 'for page and PDF'), 'book-open', 'red', line='red'); p.path([(512, 172), (572, 172)])
    card(p, 576, 112, 230, 122, 'Temp space', ('pages, PDFs, copies.', 'Made again when lost,', 'removed when not used'), 'refresh-cw', 'mute'); p.path([(808, 172), (846, 172)], arrow=False)
    for i, (t, a, ic) in enumerate((('A site', 'open, or with a login', 'layout-dashboard'), ('A secret link', 'for one person', 'link'), ('A drive', 'for you, in the finder', 'hard-drive'))): y = 50 + i * 86; card(p, 876, y, 200, 72, t, (a,), ic, 'red'); p.path([(846, 172), (846, y + 36), (874, y + 36)])
    p.box(290, 306, 516, 100, 'purple_t', 12, 'purple', 1.4); p.icon('database', 310, 324, 20, 'purple'); p.text(340, 340, 'Foundry repository  publisher', 15, 'ink', 600); p.text(310, 366, 'Sites, links, logins, sources and brands: all that you choose', 12.5, 'mute', room=480); p.text(310, 386, 'Nothing that is made is in it. Two publishers can share it', 12.5, 'mute'); p.path([(400, 306), (400, 238)], 'purple'); p.text(414, 276, 'what to make, and how it looks', 12.5, 'mute')
    p.save('parts')

def f_where():
    p = start(1100, 430, 'What is kept where')
    for i, (ic, c, t, s, rows) in enumerate((('database', 'purple', 'In Foundry', 'Kept, with all versions. Goes along to another publisher', ('Sites, and their sections', 'Secret links', 'Logins: only a hash of the password', 'Sources', 'Which books stand on the first page', 'Brands: words, colours, pictures')), ('chart-column', 'blue', 'Statistics', 'A file of their own on this Hero. May be lost', ('Who read what, and how long', 'For 13 months at most', '', 'stats.sqlite')), ('refresh-cw', 'amber', 'Temp space', 'Made again by itself. Never in version control', ('Pages and PDFs', 'Copies of git and Foundry sources', 'The brands, as they are worked with', '', 'temp/')))):
        x = 24 + i * 356; p.box(x, 24, 340, 330, 'card', 12, c, 1.5); p.icon(ic, x + 20, 44, 22, c); p.text(x + 52, 61, t, 17, 'ink', 600)
        words = s.split('. '); p.text(x + 20, 92, words[0] + '.', 12.5, 'mute'); p.text(x + 20, 110, '. '.join(words[1:]) + '.', 12.5, 'mute'); p.line(x + 20, 126, x + 320, 126)
        for k, r in enumerate(rows):
            if r: (p.text(x + 20, 156 + k * 30, r, 12.5, c, mono=True) if r.endswith(('/', '.sqlite')) else (p.add(f'<circle cx="{x + 24}" cy="{151 + k * 30}" r="2.6" fill="{p.col(c)}"/>'), p.text(x + 36, 156 + k * 30, r, 13.5)))
    p.text(24, 388, 'Only on this Hero, and not shared: its web address, and how often it looks for new versions.', 13.5, 'ink', 500); p.text(24, 409, 'They say something about the machine, not about what you publish.', 13, 'mute'); p.save('what_is_where')

def f_sync():
    p = start(1100, 400, 'Two publishers with one set of settings')
    for i, (t, a) in enumerate((('Publisher in Brussels', 'books.example.com'), ('Publisher in Cairo', 'books.example.org'))):
        x = 24 + i * 752; p.box(x, 24, 300, 352, 'card', 12, 'line', 1.3); p.icon('server', x + 18, 42, 18); p.text(x + 46, 57, t, 15, 'ink', 600); p.text(x + 18, 80, a, 12, 'mute', mono=True)
        for k, (n, d, c, ic) in enumerate((('hpub', 'works with its own copy', 'red', 'book-open'), ('hfoundry', 'the repository publisher', 'purple', 'database'), ('Temp space and statistics', 'its own, never shared', 'mute', 'refresh-cw'))): y = 98 + k * 88; card(p, x + 18, y, 264, 72, n, (d,), ic, c, 'bg')
        p.path([(x + 110, 170), (x + 110, 184)], 'mute'); p.path([(x + 180, 186), (x + 180, 172)], 'mute')
    p.path([(326, 212), (774, 212)], 'purple', 2); p.path([(774, 232), (326, 232)], 'purple', 2); p.text(550, 196, 'Foundry syncs the repository', 14, 'ink', 600, 'middle'); p.text(550, 258, 'a site made in Brussels is in Cairo too', 13, 'mute', at='middle'); p.text(550, 278, 'a changed brand also, and a login', 13, 'mute', at='middle')
    p.text(550, 90, 'A change is in Foundry after 1 second.', 13, 'ink', at='middle'); p.text(550, 110, 'What comes in is used within 10 seconds.', 13, 'ink', at='middle'); p.text(550, 342, 'Each one makes its own pages,', 13, 'mute', at='middle'); p.text(550, 360, 'so each one needs the sources of the books.', 13, 'mute', at='middle'); p.save('sync')

def f_brand():
    p = start(1100, 430, 'What a brand has, and where it shows')
    L = (('brand.toml', 'title, words, what is left out', 'The page, and every book'), ('site.html', 'how the page is built', 'The page'), ('site.css', 'its colours and sizes', 'The page'), ('background.jpg', 'behind the page', 'The page'), ('logo.svg', 'above the title, also .png', 'The page'), ('book.css', 'colours of the books', 'Every book'), ('template.toml', 'template of hdocs', 'Every book, and its PDF'), ('pages/…', 'in place of a file of a book', 'One book'))
    p.box(24, 24, 470, 382, 'card', 12, 'purple', 1.4); p.icon('folder', 42, 42, 20, 'amber', inside='amber_t'); p.text(72, 57, 'brands / partner_x', 15, 'ink', 600)
    for i, (f, d, t) in enumerate(L):
        y = 74 + i * 41; p.line(25, y, 493, y); p.text(42, y + 25, f, 13, 'ink', mono=True); p.text(210, y + 25, d, 12.5, 'mute'); c = 'red' if t.startswith('The page') and 'book' not in t else 'blue' if 'book' in t and 'page' not in t else 'purple'
        x2 = 620; p.path([(494, y + 21), (560, y + 21)], c, 1.4); p.text(572, y + 25.5, t, 13, c, 600)
    x = 800; p.box(x, 40, 276, 158, '#fbf7f0', 10, 'red', 1.4); p.box(x + 20, 58, 20, 20, '#0f766e', 5); p.text(x + 20, 106, 'Partner X', 18, '#1c1917', 700); p.box(x + 20, 122, 112, 56, '#ffffff', 6, '#e3dccf'); p.box(x + 144, 122, 112, 56, '#ffffff', 6, '#e3dccf'); p.text(x + 138, 222, 'the page of the site', 12.5, 'red', 500, 'middle')
    p.box(x, 244, 276, 132, 'card', 10, 'blue', 1.4); p.box(x + 1, 245, 70, 130, 'soft', 9); [p.box(x + 12, 264 + k * 16, 44, 5, 'line', 2) for k in range(5)]; p.text(x + 90, 278, 'SuperStack', 15, '#0f766e', 700); [p.box(x + 90, 294 + k * 15, 160 - (k % 3) * 24, 5, 'line', 2) for k in range(5)]; p.text(x + 138, 400, 'every book on it', 12.5, 'blue', 500, 'middle'); p.save('brand_parts')

def f_dress():
    p = start(1100, 300, 'How a book gets a brand: in a copy')
    S = (('1', 'Copy', ('The book goes to', 'the temp space.', 'Its source is only read')), ('2', 'Leave out', ('Whole pages, or a', 'part with its heading')), ('3', 'Other words', ('In text, drawings and', 'title. Not in a link, or', 'in the name of a file')), ('4', 'Own files', ('A page or picture of', 'the brand goes before', 'that of the book')), ('5', 'Make', ('hdocs makes page', 'and PDF, in the', 'colours of the brand')), ('6', 'Look again', ('Words that may not', 'be left are told', 'to you')))
    for i, (n, t, l) in enumerate(S):
        x = 18 + i * 180; p.box(x, 60, 164, 148, 'card', 10, 'red' if n == '3' else 'line', 1.4); p.add(f'<circle cx="{x + 24}" cy="86" r="12" fill="{p.col("red")}"/>'); p.text(x + 24, 90.5, n, 13, '#ffffff', 700, 'middle'); p.text(x + 44, 91, t, 14.5, 'ink', 600)
        for k, q in enumerate(l): p.text(x + 14, 122 + k * 19, q, 12.5, 'mute')
        if i < 5: p.head(x + 168, 134, x + 177, 134, 'mute', 9)
    p.text(18, 36, 'The source of the book never changes. So one book can be on ten sites, in ten brands.', 14, 'ink', 500); p.text(18, 250, 'Does the book change, or the brand? Then the copy is made again, within a few seconds for a brand and five minutes for a repository.', 13, 'mute'); p.text(18, 272, 'Does it fail? Then the last good page stays.', 13, 'mute'); p.save('dress')

def f_words():
    p = start(1100, 330, 'Where words are replaced, and where not')
    for i, (t, src, out) in enumerate((('A page', ['# OurWorld Venture', 'See [our site](https://ourworld.tf/a).', '![OurWorld Venture](img/ourworld.svg)'], ['# Partner X', 'See [our site](https://ourworld.tf/a).', '![Partner X](img/ourworld.svg)']), ('A drawing', ['<text id="ourworld">OurWorld Venture</text>'], ['<text id="ourworld">Partner X</text>']))):
        y = 48 + i * 142; p.text(24, y - 10, t, 14, 'ink', 600)
        for k, l in enumerate((src, out)):
            x = 24 + k * 540; p.box(x, y, 512, 30 + len(l) * 22, 'card', 9, 'line' if k == 0 else 'green', 1.3)
            for j, q in enumerate(l): p.text(x + 14, y + 29 + j * 22, q, 12.5, 'ink', mono=True)
        p.icon('arrow-right', 542, y + 15 + len(src) * 10, 15)
    p.text(24, 276, 'An address, the name of a file, and all between < and > stay as they are. So no link and no picture breaks.', 13.5, 'ink', 500); p.text(24, 298, 'A name that a drawing splits over two lines of text is two words for Publisher: give a rule for each, or a drawing of the brand.', 13, 'mute'); p.save('words')

def f_temp():
    p = start(1100, 300, 'The life of a page in the temp space')
    card(p, 24, 96, 200, 96, 'It is needed', ('a site, a link, or', 'the first page'), 'user', 'red', line='red'); p.path([(226, 144), (286, 144)]); p.text(256, 132, '5 s', 12, 'mute', at='middle')
    card(p, 290, 96, 200, 96, 'It is made', ('by hdocs, three', 'books at a time'), 'refresh-cw', 'amber'); p.path([(492, 144), (552, 144)])
    card(p, 556, 96, 220, 96, 'It is read', ('made again when its source', 'or its brand changes'), 'book-open', 'green', line='green'); p.path([(778, 144), (878, 144)]); p.text(828, 132, 'not needed', 11.5, 'mute', at='middle')
    card(p, 882, 96, 194, 96, 'It is removed', ('within the hour, or', 'with Clean up now'), 'trash-2', 'mute'); p.path([(666, 94), (666, 56), (390, 56), (390, 92)], 'amber', dash='5 4'); p.text(528, 46, 'lost? made again by itself', 12.5, 'amber', 500, 'middle'); p.path([(974, 194), (974, 232), (124, 232), (124, 196)], 'faint', dash='5 4'); p.text(550, 252, 'needed again later: it starts over. Nothing in here is the only copy of anything.', 13, 'mute', at='middle'); p.save('temp')

def f_drive():
    p = start(1100, 340, 'A site as a drive, and where each part comes from')
    T = ((0, 'folder', 'partner-x', '', 'the site'), (1, 'file-code', 'site.toml', 'made from the settings', 'to read what it is'), (1, 'folder', 'books', '', ''), (2, 'folder', 'superstack', '', 'the address of the book'), (3, 'file', 'superstack.html', 'from the temp space', 'the page'), (3, 'file-text', 'superstack.pdf', 'from the temp space', 'the PDF'), (1, 'folder', 'brand', 'from Foundry', 'brands / partner_x'), (2, 'file-code', 'brand.toml', 'from Foundry', ''))
    p.box(24, 24, 700, 292, 'card', 12, 'line')
    for i, (d, ic, n, s, a) in enumerate(T): y = 40 + i * 33; x = 44 + d * 28; p.icon(ic, x, y + 4, 17, 'amber' if ic == 'folder' else 'mute', inside='amber_t' if ic == 'folder' else None); p.text(x + 26, y + 17, n, 13.5, 'ink', 500 if ic == 'folder' else 400); p.text(330, y + 17, a, 12.5, 'mute'); p.text(706, y + 17, s, 12.5, 'purple' if 'Foundry' in s else 'amber' if 'temp' in s else 'mute', at='end')
    card(p, 752, 24, 324, 128, 'Only to read', ('What readers get cannot be changed here.', 'A book is changed in its source,', 'a site in the app Publisher,', 'a brand in Foundry.'), 'lock', 'mute'); card(p, 752, 172, 324, 144, 'For you, not for visitors', ('You need to be an admin of this Hero, or', 'have been let in by hero_router.', 'Every site is there, also one that is off.', 'Readers use the web address.'), 'user', 'red'); p.save('drive')

def f_who():
    p = start(1100, 320, 'Who may do what')
    cols = ('Read a site', 'Use the drives', 'Change sites and brands', 'See who read what'); rows = (('A visitor', 'from the web', ('open sites only', 0, 0, 0)), ('A reader with a login', 'of one site', ('that site', 0, 0, 0)), ('Who has a secret link', 'until its last day', ('what the link opens', 0, 0, 0)), ('Who hero_router lets in', 'a colleague, another Hero', (1, 1, 1, 1)), ('An admin of this Hero', 'you', (1, 1, 1, 1)))
    p.box(20, 20, 1060, 280, 'card', 12, 'line')
    for i, c in enumerate(cols): p.text(420 + i * 190, 48, c, 13, 'ink', 600, 'middle')
    for r, (a, b, v) in enumerate(rows):
        y = 64 + r * 46; p.line(21, y, 1079, y); p.text(40, y + 21, a, 13.5, 'ink', 500); p.text(40, y + 37, b, 11.5, 'mute')
        for i, k in enumerate(v):
            x = 420 + i * 190
            if k == 1: p.add(f'<circle cx="{x}" cy="{y + 23}" r="11" fill="{p.col("green_t")}"/>'); p.icon('check', x - 7, y + 16, 14, 'green', 2.6)
            elif k: p.text(x, y + 27, k, 12.5, 'green', 500, 'middle')
            else: p.line(x - 5, y + 23, x + 5, y + 23, 'faint', 1.6)
    p.save('who_may')

if __name__ == '__main__':
    for n, f in sorted(globals().items()):
        if re.fullmatch(r'[sf]_\w+', n): f()
    to = os.path.join(HERE, '../blood_publisher_manual/svg'); names = os.listdir(kit.OUT)
    for n in names: shutil.copy(os.path.join(kit.OUT, n), os.path.join(to, n))
    print(len(names), 'drawings')
