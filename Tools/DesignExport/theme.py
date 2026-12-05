"""Make Clay and Night versions of Cream design artboards.

Recolours inline styles by role (background, text, border, svg), tracking the
nearest background behind every element so text always keeps enough contrast.
"""
import re, sys, os

def hx(c):
    c = c.lstrip('#'); return tuple(int(c[i:i+2], 16) for i in (0, 2, 4))
def lum(c):
    def ch(v):
        v /= 255; return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = hx(c); return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)
def contrast(a, b):
    la, lb = lum(a), lum(b); hi, lo = max(la, lb), min(la, lb); return (hi + 0.05) / (lo + 0.05)

THEMES = {
 'Clay': dict(
  page='#8C5847', light='#FBEFE2', dark='#3B2417',
  bg={'#F7EEDD':'#8C5847','#FFF9EE':'#7E4D3E','#EFE2C9':'#7A4A3B','#F3E8D4':'#9A6352','#F0E6D4':'#7A4A3B',
      '#EADCC2':'#9A6352','#3B2417':'#FBEFE2','#5A3524':'#6E3F31','#43271A':'#5E3628','#2B170E':'#4E2C20',
      '#7A4A3B':'#6E3F31','#5A3E2E':'#6E3F31','#6A4A38':'#6E3F31','#3A2A1F':'#5E3628','#F6DFA0':'#6E4A1C',
      '#EEF2DC':'#EEF2DC','#FBE8DF':'#FBE8DF','#FBEFE2':'#FBEFE2','#211710':'#8C5847'},
  fg={'#3B2417':'#FBEFE2','#FFF9EE':'#3B2417','#F7EEDD':'#3B2417','#7A5A45':'#EAD3C2','#5C4434':'#F3E2D3',
      '#8A6A55':'#E6CDB4','#A8957E':'#D9B8A6','#9C8670':'#D9B8A6','#A84A28':'#FFD0B5','#CDB79C':'#E6CDB4',
      '#6E7F4A':'#DCE4BF','#C9A98A':'#D9B8A6'},
  line={'#E6D7BB':'#A87563','#E9DCC4':'#A87563','#E0D0B4':'#A87563','#DCCBAE':'#A87563','#E2D4BC':'#A87563',
        '#EDE2CE':'#A87563','#D9C7A6':'#A87563','#E2D2B4':'#A87563','#7A4F3B':'#A87563','#8A5E48':'#A87563',
        '#3B2417':'#FBEFE2','#C9A98A':'#A87563'},
 ),
 'Night': dict(
  page='#211710', light='#F1E3CC', dark='#2B1A10',
  bg={'#F7EEDD':'#211710','#FFF9EE':'#2E2118','#EFE2C9':'#3A2A1F','#F3E8D4':'#33251B','#F0E6D4':'#3A2A1F',
      '#EADCC2':'#33251B','#3B2417':'#F1E3CC','#5A3524':'#2A1D15','#43271A':'#3A2A1F','#2B170E':'#170F0A',
      '#7A4A3B':'#3A2A1F','#5A3E2E':'#4A3628','#6A4A38':'#4A3628','#8C5847':'#2A1D15','#F6DFA0':'#5A4520',
      '#EEF2DC':'#2F3A22','#FBE8DF':'#3E2218','#FBEFE2':'#F1E3CC','#3A2A1F':'#3A2A1F'},
  fg={'#3B2417':'#F1E3CC','#FFF9EE':'#2B1A10','#F7EEDD':'#2B1A10','#7A5A45':'#BFA88E','#5C4434':'#D6C3AA',
      '#8A6A55':'#A8937C','#A8957E':'#8C7864','#9C8670':'#8C7864','#A84A28':'#EBA07D','#F1DCC6':'#D6C3AA',
      '#FBEFE2':'#F1E3CC','#E6CDB4':'#BFA88E','#CDB79C':'#BFA88E','#6E7F4A':'#A9BE7E','#2E4A1E':'#CFE0A8',
      '#7A2E14':'#F2B79C','#C9A98A':'#8C7864'},
  line={'#E6D7BB':'#4A3628','#E9DCC4':'#4A3628','#E0D0B4':'#4A3628','#DCCBAE':'#4A3628','#E2D4BC':'#4A3628',
        '#EDE2CE':'#4A3628','#D9C7A6':'#4A3628','#E2D2B4':'#4A3628','#7A4F3B':'#4A3628','#8A5E48':'#4A3628',
        '#3B2417':'#F1E3CC','#5F8A4A':'#8FA866','#A84A28':'#EBA07D','#C9A98A':'#4A3628'},
 ),
}
SVG_FILL = {'#5A3524', '#43271A', '#4A2B1D', '#2B170E', '#3B2417'}
SVG_STROKE = {'#7A5A45', '#3B2417'}
HEX = re.compile(r'#[0-9A-Fa-f]{6}\b')
VOID = {'img', 'input', 'br', 'meta', 'link', 'hr'}

def up(c): return c.upper()

def best(bg, t):
    return t['dark'] if contrast(t['dark'], bg) >= contrast(t['light'], bg) else t['light']

def convert(src, theme, themed_stems, suffix):
    t = THEMES[theme]
    out, stack, pos = [], [t['page']], 0
    script = re.search(r'<script type="text/x-dc".*?</script>', src, re.S)
    sstart, send = (script.start(), script.end()) if script else (len(src), len(src))
    tag_re = re.compile(r'<(/?)([a-zA-Z][a-zA-Z0-9-]*)((?:[^>"\']|"[^"]*"|\'[^\']*\')*?)(/?)>')
    for m in tag_re.finditer(src):
        if sstart <= m.start() < send:
            continue
        out.append(src[pos:m.start()]); pos = m.end()
        close, name, attrs, selfc = m.group(1), m.group(2).lower(), m.group(3), m.group(4)
        if close:
            if len(stack) > 1: stack.pop()
            out.append(m.group(0)); continue
        parent = stack[-1]; own = None

        def fix_style(sm):
            nonlocal own
            decls = [d for d in sm.group(1).split(';')]
            parsed = []
            for d in decls:
                if ':' not in d: parsed.append(d); continue
                k, v = d.split(':', 1); parsed.append([k.strip(), v])
            # background first
            has_color = False
            for p in parsed:
                if isinstance(p, list) and p[0] in ('background', 'background-color'):
                    v = p[1]
                    if 'gradient' in v:
                        pr = hx(t['page'])
                        v = v.replace('rgba(247,238,221,', 'rgba(%d,%d,%d,' % pr).replace('rgba(33,23,16,', 'rgba(%d,%d,%d,' % pr)
                        gr = hx(t['bg']['#5A3524']); v = v.replace('rgba(90,53,36,', 'rgba(%d,%d,%d,' % gr)
                        v = HEX.sub(lambda h: t['bg'].get(up(h.group(0)), h.group(0)), v)
                    else:
                        hs = HEX.findall(v)
                        if hs and v.strip().upper() == up(hs[0]):
                            nv = t['bg'].get(up(hs[0]), hs[0]); v = ' ' + nv; own = nv
                    p[1] = v
                if isinstance(p, list) and p[0] == 'color': has_color = True
            eff = own or parent
            for p in parsed:
                if not isinstance(p, list): continue
                k, v = p
                if k == 'color':
                    hs = HEX.findall(v)
                    if hs and v.strip().upper() == up(hs[0]):
                        o = up(hs[0]); nv = t['fg'].get(o, hs[0])
                        if eff and '{' not in eff and contrast(nv, eff) < 3.0:
                            nv = best(eff, t)
                        p[1] = ' ' + nv
                elif k.startswith('border') or k == 'box-shadow':
                    p[1] = HEX.sub(lambda h: t['line'].get(up(h.group(0)), t['bg'].get(up(h.group(0)), h.group(0))), v)
            s = ';'.join(p if isinstance(p, str) else p[0] + ':' + p[1] for p in parsed)
            if own and not has_color:
                s = s.rstrip('; ') + '; color: ' + best(own, t)
            return 'style="' + s + '"'
        attrs2 = re.sub(r'style="([^"]*)"', fix_style, attrs)
        def svgattr(am):
            k, v = am.group(1), am.group(2)
            if k == 'fill' and up(v) in SVG_FILL: v = t['bg'].get(up(v), v)
            if k == 'stroke' and up(v) in SVG_STROKE: v = t['fg'].get(up(v), v)
            return '%s="%s"' % (k, v)
        attrs2 = re.sub(r'\b(fill|stroke)="(#[0-9A-Fa-f]{6})"', svgattr, attrs2)
        def link(lm):
            stem = lm.group(1)
            return 'href="%s%s.dc.html"' % (stem, '-' + suffix if stem in themed_stems else '')
        attrs2 = re.sub(r'href="([A-Za-z0-9_]+)\.dc\.html"', link, attrs2)
        out.append('<' + name + attrs2 + selfc + '>')
        if not selfc and name not in VOID:
            stack.append(own or parent)
    out.append(src[pos:])
    res = ''.join(out)
    res = re.sub(r'<title>(.*?)</title>', lambda mm: '<title>%s · %s</title>' % (mm.group(1), theme), res, 1)
    res = res.replace("s.theme || 'cream'", "s.theme || '%s'" % theme.lower())
    return res

if __name__ == '__main__':
    folder, stems = sys.argv[1], sys.argv[2].split(',')
    for stem in stems:
        src = open(os.path.join(folder, stem + '.dc.html'), encoding='utf-8').read()
        for theme in ('Clay', 'Night'):
            dst = os.path.join(folder, '%s-%s.dc.html' % (stem, theme))
            open(dst, 'w', encoding='utf-8').write(convert(src, theme, set(stems), theme))
    print('ok', len(stems) * 2)
