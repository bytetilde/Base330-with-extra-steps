import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SPEC = ROOT / 'templates/buffers.txt'
GLSL = ROOT / 'shaders/lib/buffers.glsl'
PROPERTIES = ROOT / 'shaders/shaders.properties'
START = '# generated start'
END = '# generated end'
IDENT = r'[A-Za-z_][A-Za-z0-9_]*'
SIZE = r'(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)'
NUMBER = r'[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?'
# i got better at python :)

def fail(line, msg): raise SystemExit(f'{SPEC.relative_to(ROOT)}:{line}: {msg}')
def parse():
  buffers, targets, stack, blends = {}, {}, [], []
  current = None
  for line, raw in enumerate(SPEC.read_text().splitlines(), 1):
    s = raw.split('#', 1)[0].strip()
    if(not s): continue
    key, *args = s.split()
    if(key in ('!if', '!ifdef', '!ifndef')):
      expr = ' '.join(args)
      if(key != '!if'):
        if(len(args) != 1 or not re.fullmatch(IDENT, expr)): fail(line, 'expected a macro')
        expr = ('!' if key == '!ifndef' else '') + f'defined({expr})'
      elif(not expr or not re.fullmatch(r'[\w\s()!<>=&|+\-*/%.]+', expr)): fail(line, 'invalid condition')
      stack.append(expr)
    elif(key == '!endif'):
      if(args or not stack): fail(line, 'unmatched !endif')
      stack.pop()
    elif(key == '!blend'):
      if(len(args) < 3 or args[1] not in ('off', 'alpha')): fail(line, 'expected !blend buffer off|alpha program...')
      blends.append((line, args[0], args[1], args[2:], ' && '.join(f'({expr})' for expr in stack)))
    elif(key == '!targets'):
      if(len(args) < 2 or not re.fullmatch(IDENT, args[0])): fail(line, 'expected !targets program buffer...')
      cond = ' && '.join(f'({expr})' for expr in stack)
      variants = targets.setdefault(args[0].upper(), [])
      if(any(not c or c == cond for _, c, _ in variants) or len(set(args[1:])) != len(args[1:])): fail(line, 'duplicate pass or target')
      variants.append((line, cond, args[1:]))
    elif(raw[0].isspace()):
      if(current is None): fail(line, 'property outside a buffer')
      fields = current[2]
      if(key in fields): fail(line, f'duplicate {key}')
      if(key == 'format'):
        if(len(args) != 1 or not re.fullmatch(r'[A-Z][A-Z0-9_]*', args[0])): fail(line, 'expected a texture format')
      elif(key == 'size'):
        valid = len(args) == 2 and all(re.fullmatch(IDENT, a) or (re.fullmatch(SIZE, a) and float(a) > 0) for a in args)
        if(not valid and args != ['full']): fail(line, 'invalid size')
      elif(key == 'clear'):
        if(args not in (['true'], ['false'])): fail(line, 'expected true or false')
      elif(key == 'clearColor'):
        if(len(args) not in (3, 4) or not all(re.fullmatch(NUMBER, a) for a in args)): fail(line, 'expected three or four components')
        args = [a if re.search(r'[.eE]', a) else a + '.0' for a in args]
        if(len(args) == 3): args.append('1.0')
      else: fail(line, f'unknown property {key}')
      fields[key] = args
      continue
    else:
      if(args or not re.fullmatch(r'colortex[A-Z][A-Za-z0-9_]*', key)): fail(line, 'expected a named colortex buffer')
      if(key in buffers): fail(line, 'duplicate buffer')
      if(len(buffers) == 32): fail(line, 'Iris buffer limit exceeded lol')
      current = (line, ' && '.join(f'({expr})' for expr in stack), {})
      buffers[key] = current
      continue
    current = None
  if(stack): fail(line, 'missing !endif')
  if(not buffers): fail(1, 'no buffers')
  for at, _, fields in buffers.values():
    if('format' not in fields): fail(at, 'missing format')
  for variants in targets.values():
    for at, _, names in variants:
      for name in names:
        if(name not in buffers): fail(at, f'unknown target {name}')
  for at, name, _, programs, _ in blends:
    if(name not in buffers): fail(at, f'unknown blend buffer {name}')
    if(any(not re.fullmatch(IDENT, program) for program in programs)): fail(at, 'invalid blend program')
  return buffers, targets, blends
def block(out, condition, lines):
  if(condition): out.append(f'#if {condition}')
  out.extend(lines)
  if(condition): out.append('#endif')
def pass_targets(out, names, slots, buffers, choice):
  for name in names:
    cond = buffers[name][1]
    if(cond and cond not in choice):
      out.append(f'#if {cond}')
      choice[cond] = True
      pass_targets(out, names, slots, buffers, choice)
      choice[cond] = False
      other = []
      pass_targets(other, names, slots, buffers, choice)
      if(other): out.extend(['#else', *other])
      del choice[cond]
      out.append('#endif')
      return
  active = [str(slots[name]) for name in names if(choice.get(buffers[name][1], True))]
  if(active): out.append('/* RENDERTARGETS: ' + ','.join(active) + ' */')
def generate(buffers, targets, blends):
  glsl = ['#ifndef LIB_BUFFERS', '#define LIB_BUFFERS', '// generated file', '']
  props = []
  slots = {name: i for i, name in enumerate(buffers)}
  for name, (_, cond, fields) in buffers.items():
    slot = f'colortex{slots[name]}'
    fmt = fields['format'][0]
    prefix = 'u' if(fmt.endswith('UI')) else 'i' if(fmt.endswith('I')) else ''
    sampler = prefix + 'sampler2D'
    clear = fields.get('clear', ['true'])[0]
    decl = ['/*', f'const int {slot}Format = {fmt};', f'const bool {slot}Clear = {clear};']
    if('clearColor' in fields):
      values = ', '.join(fields['clearColor'])
      decl.append(f'const vec4 {slot}ClearColor = vec4({values});')
    block(glsl, cond, decl + ['*/', f'uniform {sampler} {slot};', f'#define {name} {slot}'])
    size = fields.get('size', ['full'])
    if(size != ['full']): block(props, cond, [f'size.buffer.{slot}=' + ' '.join(size)])
  for _, name, mode, programs, cond in blends: block(props, cond, [f'blend.{program}.colortex{slots[name]}={mode}' for program in programs])
  glsl.append('')
  for program, variants in targets.items():
    out, active = [], []
    for _, cond, names in variants:
      if(cond): out.append(f'#{"if" if(not out) else "elif"} {cond}')
      elif(out): out.append('#else')
      pass_targets(out, names, slots, buffers, {})
      guards = list(dict.fromkeys(buffers[name][1] for name in names))
      available = ('' if('' in guards) else guards[0] if(len(guards) == 1) else '(' + ' || '.join(guards) + ')')
      active.append(' && '.join(part for part in (cond, available) if(part)))
    if(variants[0][1]): out.append('#endif')
    block(glsl, f'defined(FSH) && defined(PROGRAM_{program})', out)
    if('' in active): continue
    root = GLSL.parents[1]
    filename = program.lower() + '.fsh'
    paths = sorted(root.glob(f'world*/{filename}'))
    if((root / filename).is_file()): paths.insert(0, root / filename)
    lines = [f'program.{path.relative_to(root).with_suffix("")}.enabled=false' for path in paths]
    guard = active[0] if(len(active) == 1) else ' || '.join(f'({cond})' for cond in active)
    if(lines): block(props, '!(' + guard + ')', lines)
  glsl.append('#endif')
  constants = dict(pair for path in (SPEC.parent / 'lib/settings').glob('*.txt') for pair in re.findall(r'^#define ([A-Z][A-Z_0-9]*) (-?\d+)$', path.read_text(), re.M))
  properties = re.sub(IDENT, lambda match: constants.get(match[0], match[0]), '\n'.join(props))
  return '\n'.join(glsl) + '\n', properties + '\n'
def main():
  glsl, props = generate(*parse())
  text = PROPERTIES.read_text()
  lines = text.splitlines(keepends=True)
  starts = [i for i, line in enumerate(lines) if(line.rstrip() == START)]
  ends = [i for i, line in enumerate(lines) if(line.rstrip() == END)]
  generated = START + '\n' + props + END + '\n'
  if(not starts and not ends): replacement = text.rstrip() + '\n\n' + generated
  elif(len(starts) == len(ends) == 1 and starts[0] < ends[0]): replacement = ''.join(lines[:starts[0]]) + generated + ''.join(lines[ends[0] + 1:])
  else: raise SystemExit('expected one ordered pair of generated properties markers')
  outputs = {GLSL: glsl, PROPERTIES: replacement}
  for path, out in outputs.items():
    if(path.exists() and path.read_text() == out): continue
    path.write_text(out)
if(__name__ == '__main__'): main()
