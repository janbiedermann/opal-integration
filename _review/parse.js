// Only data from the patch itself is used. In particular, never run scripts
// to discover their output or treat their contents as a generated diff.
function header(source, name) {
  const unfolded = source.replace(/\n[ \t]+/g, ' ')
  const value = unfolded.match(new RegExp(`^${name}: (.*)$`, 'mi'))?.[1] || ''
  return value.replace(/\?= +=\?UTF-8\?q\?/gi, '')
    .replace(/=\?UTF-8\?q\?(.*?)\?=/gi, (_, text) =>
      Buffer.from(text.replaceAll('_', ' ').replace(/=([0-9a-f]{2})/gi,
        (_, hex) => String.fromCharCode(parseInt(hex, 16))), 'binary').toString())
}

export function parse(source, name) {
  const script = name.endsWith('.sh')
  const [intro, ...parts] = script ? [source] : source.split(/^diff --git /m)
  const mail = script ? intro : intro.split('\n\n')[0]
  const files = script ? [{
    path: name, status: 'Bash source', meta: [], hunks: [{
      label: 'Script source · not executed', lines: source.replace(/\n$/, '').split('\n').map(line => ' ' + line),
      start: 1, end: 1
    }]
  }] : parts.map(parseFile)
  if (!files.length) throw Error(`Missing Git diff: ${name}`)
  return {
    subject: header(mail, 'Subject').replace(/^\[PATCH[^\]]*\]\s*/, '') || name,
    author: (header(mail, 'From') || header(mail, 'Author')).replace(/\s*<.*>$/, ''),
    date: header(mail, 'Date'),
    original: intro.match(/^From ([0-9a-f]{40}) /)?.[1],
    script, files
  }
}

function parseFile(part) {
  const [paths, ...lines] = part.split('\n')
  const match = paths.match(/^[ab]\/(\S+) [ab]\/(\S+)$/)
  if (!match) throw Error(`Unsupported Git paths: ${paths}`)
  const [, before, path] = match
  const file = {path, status: 'Modified', meta: [], hunks: [], added: 0, removed: 0}
  if (before !== path) file.before = before
  let hunk, old = 0, next = 0
  for (const line of lines) {
    if (line.startsWith('\\ No newline') && hunk) {
      hunk.lines.push(line)
    } else if (old || next) {
      if (!/^[ +\-]/.test(line)) throw Error(`Bad hunk in ${path}: ${line}`)
      hunk.lines.push(line)
      if (line[0] !== '+') old--
      if (line[0] !== '-') next--
      if (line[0] === '+') file.added++
      if (line[0] === '-') file.removed++
    } else if (line.startsWith('@@')) {
      const [, start, a = '1', end, b = '1', label] = line.match(/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@(.*)$/)
      old = Number(a)
      next = Number(b)
      hunk = {start: Number(start), end: Number(end), label, range: line.slice(0, line.length - label.length), lines: []}
      file.hunks.push(hunk)
    } else if (!hunk && /^index [0-9a-f]+\.\.[0-9a-f]+/.test(line)) {
      ;[file.pre, file.post] = line.split(' ')[1].split('..')
    } else if (/^(GIT binary patch|Binary files )/.test(line)) {
      file.binary = true
      file.meta.push('Binary content · see original patch')
      break
    } else if (!hunk && /^(new file|deleted file|old mode|new mode|similarity|rename from|copy from)/.test(line)) {
      if (line.startsWith('new file')) file.status = 'Added'
      if (line.startsWith('deleted file')) file.status = 'Deleted'
      if (line.startsWith('rename')) file.status = 'Renamed'
      if (line.startsWith('copy')) file.status = 'Copied'
      if (!/^(rename|copy)/.test(line)) file.meta.push(line)
    }
  }
  if (old || next) throw Error(`Truncated hunk in ${path}`)
  return file
}
