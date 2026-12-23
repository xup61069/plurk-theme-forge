import re, sys

def tokenize(src):
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == '/' and i + 1 < n and src[i+1] == '*':
            j = src.find('*/', i + 2)
            if j == -1: j = n - 2
            yield ('comment', src[i:j+2]); i = j + 2; continue
        if c in "'\"":
            q = c; j = i + 1
            while j < n:
                if src[j] == '\\': j += 2; continue
                if src[j] == q: j += 1; break
                j += 1
            yield ('str', src[i:j]); i = j; continue
        if c.isspace():
            j = i + 1
            while j < n and src[j].isspace(): j += 1
            yield ('ws', src[i:j]); i = j; continue
        yield ('ch', c); i += 1

PUNCT = set('{};,')

def minify_css(src, keep_markers=True):
    toks = []
    markers = []
    for kind, text in tokenize(src):
        if kind == 'comment':
            body = text[2:-2]
            if keep_markers and body.startswith(' === '):
                markers.append(body.strip())
                toks.append(('marker', f'\x00M{len(markers)-1}\x00'))
            else:
                toks.append(('ws', ' '))
            continue
        toks.append((kind, text))
    c = []
    for k, t in toks:
        if k == 'ws' and c and c[-1][0] == 'ws': continue
        c.append((k, t))
    # drop trailing ';' before '}' (outside strings)
    out = []
    for i, (k, t) in enumerate(c):
        if k == 'ch' and t == ';':
            j = i + 1
            while j < len(c) and c[j][0] == 'ws': j += 1
            if j < len(c) and c[j][0] == 'ch' and c[j][1] == '}':
                continue
        if k == 'ws':
            prev = c[i-1] if i > 0 else None
            nxt = c[i+1] if i + 1 < len(c) else None
            if prev is None or nxt is None: continue
            if prev[0] == 'ch' and prev[1] in PUNCT: continue
            if nxt[0] == 'ch' and nxt[1] in PUNCT: continue
            if prev[0] == 'ch' and prev[1] == ':' and nxt[0] in ('ch', 'str'): continue
            if prev[0] == 'ch' and prev[1] in '>~': continue
            if nxt[0] == 'ch' and nxt[1] in '>~': continue
            out.append((k, t))
        else:
            out.append((k, t))
    buf = []
    for k, t in out:
        if k == 'marker':
            buf.append('\n' + t + '\n')
        else:
            buf.append(t)
    s = ''.join(buf)
    pieces = re.split(r"('(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\")", s)
    for pi in range(0, len(pieces), 2):
        t = pieces[pi]
        t = re.sub(r'(?<![\w.])0\.(?=\d)', '.', t)
        t = re.sub(r'(?<![\w.])0px\b', '0', t)
        t = re.sub(r'#([0-9a-fA-F])\1([0-9a-fA-F])\2([0-9a-fA-F])\3(?![0-9a-fA-F])', r'#\1\2\3', t)
        pieces[pi] = t
    s = ''.join(pieces)
    def _mk(m):
        body = markers[int(m.group(1))]
        mm = re.match(r'===\s*([^:]+?)\s*:', body)
        return '/*' + (mm.group(1).strip() if mm else body) + '*/'
    s = re.sub(r'\x00M(\d+)\x00', _mk, s)
    s = re.sub(r' *\n *', '\n', s)
    s = re.sub(r'\n{2,}', '\n', s)
    return s.strip() + '\n'

if __name__ == '__main__':
    src = open(sys.argv[1], encoding='utf-8').read()
    res = minify_css(src)
    open(sys.argv[2], 'w', encoding='utf-8', newline='\n').write(res)
    print('in', len(src.encode()), 'out', len(res.encode()), 'braces', res.count('{'), res.count('}'), 'lines', res.count('\n'))
