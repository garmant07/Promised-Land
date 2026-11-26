"""Builds VerseMenu and HlPicker boards (Cream, Clay, Night) with the shared highlight logic."""
import json, os, sys

OUT = sys.argv[1]

THEMES = {
    '': dict(name='Cream', bg='#F7EEDD', fg='#3B2417', muted='#7A5A45', dim='#A8957E', card='#FFF9EE',
             chip='#EFE2C9', accent='#A84A28', menuBg='#3B2417', menuFg='#FBEFE2', sheet='#FFF9EE',
             line='#E6D6BC', tipFg='#5C4434', ring='#3B2417', btnFg='#FFF9EE', scrim='rgba(59,36,23,0.35)'),
    '-Clay': dict(name='Clay', bg='#8C5847', fg='#FBEFE2', muted='#EAD3C2', dim='#D9B8A6', card='#7E4D3E',
                  chip='#7A4A3B', accent='#FFD0B5', menuBg='#3B2417', menuFg='#FBEFE2', sheet='#7E4D3E',
                  line='#94604F', tipFg='#F3E2D3', ring='#FBEFE2', btnFg='#3B2417', scrim='rgba(40,20,10,0.4)'),
    '-Night': dict(name='Night', bg='#211710', fg='#F1E3CC', muted='#BFA88E', dim='#8C7864', card='#2E2118',
                   chip='#3A2A1F', accent='#EBA07D', menuBg='#F1E3CC', menuFg='#2B1A10', sheet='#2E2118',
                   line='#45342A', tipFg='#D6C3AA', ring='#F1E3CC', btnFg='#2B1A10', scrim='rgba(0,0,0,0.5)'),
}

# Each preset is stored as one base colour; the reader shows a hand-tuned version per theme.
LOGIC = r"""
const PRESETS = [
 { id: 'wheat', name: 'Wheat', base: '#E9B949', cream: '#F7D96B', clay: '#FBEBCB', night: '#FBEBCB' },
 { id: 'sage', name: 'Sage', base: '#9DB36A', cream: '#BFD88C', clay: '#DCE6C2', night: '#DCE6C2' },
 { id: 'sky', name: 'Sky', base: '#6FB2C2', cream: '#A9D4DE', clay: '#D2E5EA', night: '#D2E5EA' },
 { id: 'rose', name: 'Rose', base: '#E08A74', cream: '#F2B3A6', clay: '#F6D2C6', night: '#F6D2C6' },
 { id: 'lavender', name: 'Lavender', base: '#A98BD1', cream: '#D2BEEB', clay: '#E3D8F2', night: '#E3D8F2' }
];
const TEXT = { cream: '#2B1A10', clay: '#2B1A10', night: '#2B1A10' };
const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const hex = (c) => '#' + c.map((v) => Math.round(v).toString(16).padStart(2, '0')).join('').toUpperCase();
const mix = (a, b, t) => { const x = rgb(a), y = rgb(b); return hex(x.map((v, i) => v + (y[i] - v) * t)); };
const lum = (h) => { const c = rgb(h).map((v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }); return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]; };
const contrast = (a, b) => { const x = lum(a), y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); };
// Custom colours are lightened toward white: a marker brightness on Cream, a soft cream-like tint on Clay and Night.
const tune = (base, theme) => {
 const target = '#FFFFFF';
 let t = theme === 'cream' ? 0.3 : 0.7;
 let c = mix(base, target, t);
 while (contrast(c, TEXT[theme]) < 7 && t < 0.95) { t += 0.03; c = mix(base, target, t); }
 return c;
};
const show = (base, theme) => { const p = PRESETS.find((x) => x.base === base); return p ? p[theme] : tune(base, theme); };
"""

HEAD = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,400;12..96,600;12..96,800&amp;family=Literata:opsz,wght@7..72,400;7..72,600&amp;display=swap" rel="stylesheet">
<style>
body{{margin:0}}
button{{cursor:pointer}}
</style>
</helmet>
"""

TAIL = """</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":390,"height":844}}}}'>
{logic}
class Component extends DCLogic {{
{body}
}}
</script>
</body>
</html>
"""

SUP = "font-family: 'Bricolage Grotesque', sans-serif; font-size: 11px; font-weight: 800"


def verse_menu(sfx, t):
    th = t['name'].lower()
    html = HEAD.format(title='Press and hold a verse') + f"""<div style="width: 390px; height: 844px; position: relative; overflow: hidden; background: {t['bg']}; color: {t['fg']}; font-family: 'Bricolage Grotesque', system-ui, sans-serif">
<div style="display: flex; justify-content: center; align-items: center; padding: 50px 14px 0; color: {t['muted']}">
<span style="font-size: 15px; font-weight: 600">Genesis 1</span>
</div>
<div style="padding: 14px 28px 0; font-family: Literata, Georgia, serif; font-size: 19px; line-height: 1.7">
<p style="margin: 0; color: {t['dim']}"><sup style="{SUP}">1</sup> In the beginning God created the heavens and the earth. <sup style="{SUP}">2</sup> And the earth was waste and void; and darkness was upon the face of the deep: and the Spirit of God moved upon the face of the waters.</p>
<p style="margin: 14px -10px; padding: 10px; border-radius: 16px; background: {t['card']}; box-shadow: 0 8px 24px rgba(40,20,10,0.18); color: {t['fg']}"><sup style="{SUP}; color: {t['accent']}">3</sup> <span style="background: {{{{verseBg}}}}; color: {{{{verseFg}}}}; border-radius: 4px; padding: 1px 2px">And God said, Let there be light: and there was light.</span></p>
<p style="margin: 0; color: {t['dim']}"><sup style="{SUP}">4</sup> And God saw the light, that it was good: and God divided the light from the darkness.</p>
</div>
<div role="menu" aria-label="Verse actions for Genesis 1:3" style="position: absolute; left: 16px; right: 16px; top: 372px; border-radius: 28px; background: {t['menuBg']}; color: {t['menuFg']}; padding: 14px 12px 8px; box-shadow: 0 10px 30px rgba(40,20,10,0.3)">
<div role="group" aria-label="Highlight colour" style="display: flex; align-items: center; gap: 8px; padding: 0 2px 12px">
<sc-for list="{{{{swatches}}}}" as="s" hint-placeholder-count="6">
<button aria-label="{{{{s.label}}}}" aria-pressed="{{{{s.on}}}}" onClick="{{{{s.tap}}}}" style="width: 40px; height: 40px; flex: none; border-radius: 20px; border: 0; padding: 0; background: {{{{s.color}}}}; box-shadow: {{{{s.ring}}}}; display: flex; align-items: center; justify-content: center; color: {{{{s.xFg}}}}">
<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3.2" stroke-linecap="round" aria-hidden="true" style="display: {{{{s.xShow}}}}"><path d="M6 6l12 12M18 6L6 18"></path></svg>
</button>
</sc-for>
<span style="flex: 1"></span>
<a href="HlPicker{sfx}.dc.html" aria-label="Manage highlight colours" style="width: 40px; height: 40px; flex: none; border-radius: 20px; border: 1.5px solid {t['menuFg']}55; color: {t['menuFg']}; display: flex; align-items: center; justify-content: center; box-sizing: border-box">
<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" aria-hidden="true"><path d="M4 7h10M18 7h2M4 17h4M12 17h8"></path><circle cx="16" cy="7" r="2"></circle><circle cx="10" cy="17" r="2"></circle></svg>
</a>
</div>
<div style="height: 1px; background: {t['menuFg']}22; margin: 0 4px 6px"></div>
<div style="display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 4px">
<sc-for list="{{{{actions}}}}" as="a" hint-placeholder-count="4">
<button role="menuitem" style="height: 64px; border: 0; border-radius: 18px; background: transparent; color: {t['menuFg']}; font-family: inherit; font-size: 13px; font-weight: 600; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px">
<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="{{{{a.icon}}}}"></path></svg>{{{{a.label}}}}</button>
</sc-for>
</div>
</div>
<div style="position: absolute; left: 20px; right: 20px; bottom: 30px; border-radius: 20px; background: {t['chip']}; padding: 14px 16px; font-size: 14px; line-height: 1.4; color: {t['tipFg']}">Tap a colour to highlight. Tap it again to remove. The sliders button lets you add your own colours.</div>
</div>
"""
    body = f"""renderVals() {{
const theme = '{th}';
const s = this.state || {{}};
const picked = s.picked === undefined ? null : s.picked;
const list = PRESETS.map((p) => ({{ base: p.base, name: p.name }})).concat([{{ base: '#2C7F8A', name: 'Your colour, teal' }}]);
const verseBg = picked ? show(picked, theme) : 'transparent';
return {{
verseBg, verseFg: picked ? TEXT[theme] : 'inherit',
swatches: list.map((c) => {{
 const on = picked === c.base;
 return {{
  label: (on ? 'Remove ' : 'Highlight ') + c.name,
  on: on ? 'true' : 'false',
  color: show(c.base, theme),
  ring: on ? '0 0 0 2px {t['menuBg']}, 0 0 0 4px {t['menuFg']}' : 'inset 0 0 0 1px rgba(0,0,0,0.12)',
  xShow: on ? 'block' : 'none', xFg: TEXT[theme],
  tap: () => this.setState({{ picked: on ? null : c.base }})
 }};
}}),
actions: [
{{ label: 'Copy', icon: 'M9 9h10v11H9zM5 15V4h10' }},
{{ label: 'Share', icon: 'M12 3v12M7 8l5-5 5 5M5 14v6h14v-6' }},
{{ label: 'Note', icon: 'M5 4h10l4 4v12H5zM9 12h6M9 16h4' }},
{{ label: 'Search', icon: 'M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M20 20l-3.5-3.5' }}
]
}};
}}"""
    return html + TAIL.format(logic='', body=body.replace('renderVals() {', 'renderVals() {' + LOGIC, 1))


GRID = ['#F2C94C', '#F2994A', '#EB6F5C', '#E57BA6', '#A77BD6', '#5B8DEF', '#4FB3BF', '#6FBF73', '#A3A651',
        '#B8860B', '#C0612B', '#A63D32', '#A84B78', '#6E4BA6', '#2F5FB3', '#2C7F8A', '#3F8A4A', '#6E6F2A']


def picker(sfx, t):
    th = t['name'].lower()
    lbl = f"font-size: 12px; font-weight: 800; letter-spacing: 1.4px; color: {t['muted']}"
    html = HEAD.format(title='Highlight colours') + f"""<div style="width: 390px; height: 844px; position: relative; overflow: hidden; background: {t['bg']}; color: {t['fg']}; font-family: 'Bricolage Grotesque', system-ui, sans-serif">
<div style="position: absolute; inset: 0; background: {t['scrim']}"></div>
<div role="dialog" aria-label="Highlight colours" style="position: absolute; left: 0; right: 0; top: 54px; bottom: 0; border-radius: 32px 32px 0 0; background: {t['sheet']}; padding: 10px 20px 0; box-sizing: border-box">
<div style="width: 40px; height: 5px; border-radius: 3px; background: {t['line']}; margin: 0 auto"></div>
<div style="display: flex; align-items: center; justify-content: space-between; margin-top: 10px">
<h2 style="margin: 0; font-size: 24px; font-weight: 800">Highlight colours</h2>
<a href="VerseMenu{sfx}.dc.html" style="height: 40px; padding: 0 18px; border-radius: 20px; background: {t['fg']}; color: {t['bg']}; font-size: 15px; font-weight: 700; display: flex; align-items: center; text-decoration: none">Done</a>
</div>
<div style="margin-top: 14px; border-radius: 20px; background: {t['bg']}; padding: 12px 14px; font-family: Literata, Georgia, serif; font-size: 17px; line-height: 1.6">
<div style="font-family: 'Bricolage Grotesque', sans-serif; font-size: 12px; font-weight: 700; color: {t['muted']}">Preview · {{{{selName}}}}</div>
<sup style="{SUP}; color: {t['accent']}">3</sup> <span style="background: {{{{selShow}}}}; color: {{{{selText}}}}; border-radius: 4px; padding: 1px 2px">And God said, Let there be light: and there was light.</span>
</div>
<div style="margin-top: 16px; display: flex; justify-content: space-between; align-items: baseline"><span style="{lbl}">IN YOUR MENU</span><span style="font-size: 12px; color: {t['muted']}">Tap to show or hide</span></div>
<div style="margin-top: 10px; display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); row-gap: 10px">
<sc-for list="{{{{menu}}}}" as="m" hint-placeholder-count="6">
<div style="display: flex; flex-direction: column; align-items: center; gap: 4px; position: relative">
<button aria-label="{{{{m.label}}}}" aria-pressed="{{{{m.on}}}}" onClick="{{{{m.tap}}}}" style="width: 44px; height: 44px; border-radius: 22px; border: 0; padding: 0; background: {{{{m.color}}}}; opacity: {{{{m.opacity}}}}; box-shadow: inset 0 0 0 1px rgba(0,0,0,0.12); display: flex; align-items: center; justify-content: center; color: {{{{m.mark}}}}">
<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="{{{{m.icon}}}}"></path></svg>
</button>
<button aria-label="{{{{m.delLabel}}}}" onClick="{{{{m.del}}}}" style="display: {{{{m.delShow}}}}; position: absolute; top: -4px; right: 2px; width: 22px; height: 22px; border-radius: 11px; border: 2px solid {t['sheet']}; padding: 0; background: {t['fg']}; color: {t['sheet']}; align-items: center; justify-content: center">
<svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="4" stroke-linecap="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"></path></svg>
</button>
<span style="font-size: 11px; color: {t['muted']}; white-space: nowrap">{{{{m.name}}}}</span>
</div>
</sc-for>
</div>
<div style="margin-top: 16px; display: flex; justify-content: space-between; align-items: baseline"><span style="{lbl}">MAKE YOUR OWN</span><span style="font-size: 12px; color: {t['muted']}">{{{{countText}}}}</span></div>
<div role="radiogroup" aria-label="Pick a colour" style="margin-top: 10px; display: grid; grid-template-columns: repeat(9, minmax(0, 1fr)); gap: 8px 0; justify-items: center">
<sc-for list="{{{{grid}}}}" as="g" hint-placeholder-count="18">
<button role="radio" aria-label="{{{{g.label}}}}" aria-checked="{{{{g.on}}}}" onClick="{{{{g.tap}}}}" style="width: 32px; height: 32px; border-radius: 16px; border: 0; padding: 0; background: {{{{g.color}}}}; box-shadow: {{{{g.ring}}}}"></button>
</sc-for>
</div>
<div style="margin-top: 14px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px">
<sc-for list="{{{{looks}}}}" as="l" hint-placeholder-count="3">
<div style="border-radius: 14px; background: {{{{l.page}}}}; padding: 8px 10px; display: flex; align-items: center; justify-content: space-between">
<span style="font-size: 12px; font-weight: 700; color: {{{{l.label}}}}">{{{{l.name}}}}</span>
<span style="font-family: Literata, Georgia, serif; font-size: 15px; padding: 0 6px; border-radius: 4px; background: {{{{l.hl}}}}; color: {{{{l.fg}}}}">light</span>
</div>
</sc-for>
</div>
<button onClick="{{{{add}}}}" aria-disabled="{{{{addOff}}}}" style="margin-top: 14px; width: 100%; height: 52px; border-radius: 26px; border: 0; background: {t['accent']}; color: {t['btnFg']}; opacity: {{{{addOpacity}}}}; font-family: inherit; font-size: 17px; font-weight: 700">{{{{addText}}}}</button>
<p style="margin: 10px 4px 0; font-size: 12.5px; line-height: 1.4; color: {t['muted']}; text-align: center">Highlighted words are always dark ink. Colours are softened on Clay and Night so they don’t glare.</p>
</div>
</div>
"""
    body = f"""renderVals() {{
const theme = '{th}';
const s = this.state || {{}};
const hidden = s.hidden || [];
const custom = s.custom || ['#2C7F8A'];
const sel = s.sel || '#5B8DEF';
const GRIDC = {json.dumps(GRID)};
const NAMES = ['Gold','Orange','Coral','Pink','Violet','Blue','Teal','Green','Olive','Deep gold','Rust','Brick','Plum','Purple','Navy','Deep teal','Forest','Moss'];
const nameOf = (h) => {{ const i = GRIDC.indexOf(h); return i >= 0 ? NAMES[i] : 'Custom'; }};
const full = custom.length >= 6;
const already = custom.includes(sel);
const menu = PRESETS.map((p) => {{
 const off = hidden.includes(p.id);
 return {{ name: p.name, color: p[theme], opacity: off ? 0.35 : 1, on: off ? 'false' : 'true',
  label: (off ? 'Show ' : 'Hide ') + p.name, mark: TEXT[theme], icon: off ? 'M5 5l14 14' : 'M5 12l5 5 9-10',
  tap: () => this.setState({{ hidden: off ? hidden.filter((x) => x !== p.id) : hidden.concat([p.id]) }}),
  delShow: 'none', delLabel: '', del: () => {{}} }};
}}).concat(custom.map((c) => ({{ name: nameOf(c), color: show(c, theme), opacity: 1, on: 'true',
  label: 'Preview ' + nameOf(c), mark: TEXT[theme], icon: 'M5 12l5 5 9-10',
  tap: () => this.setState({{ sel: c }}),
  delShow: 'flex', delLabel: 'Delete ' + nameOf(c), del: () => this.setState({{ custom: custom.filter((x) => x !== c) }}) }})));
return {{
selName: nameOf(sel), selShow: show(sel, theme), selText: TEXT[theme],
menu,
countText: custom.length + ' of 6 added',
grid: GRIDC.map((c, i) => ({{ color: c, label: NAMES[i], on: c === sel ? 'true' : 'false',
 ring: c === sel ? '0 0 0 3px {t['sheet']}, 0 0 0 5px {t['ring']}' : 'none',
 tap: () => this.setState({{ sel: c }}) }})),
looks: [['Cream','#F7EEDD','#7A5A45','cream'],['Clay','#8C5847','#EAD3C2','clay'],['Night','#211710','#BFA88E','night']].map((x) => ({{
 name: x[0], page: x[1], label: x[2], hl: show(sel, x[3]), fg: TEXT[x[3]] }})),
addText: already ? 'Added to your menu' : full ? 'Delete one to add more' : 'Add ' + nameOf(sel) + ' to my colours',
addOff: (already || full) ? 'true' : 'false', addOpacity: (already || full) ? 0.5 : 1,
add: () => {{ if (!already && !full) this.setState({{ custom: custom.concat([sel]) }}); }}
}};
}}"""
    return html + TAIL.format(logic='', body=body.replace('renderVals() {', 'renderVals() {' + LOGIC, 1))


for sfx, t in THEMES.items():
    open(os.path.join(OUT, f'VerseMenu{sfx}.dc.html'), 'w').write(verse_menu(sfx, t))
    open(os.path.join(OUT, f'HlPicker{sfx}.dc.html'), 'w').write(picker(sfx, t))
print('ok')
