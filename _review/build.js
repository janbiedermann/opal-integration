import {execFileSync} from 'node:child_process'
import {isUtf8} from 'node:buffer'
import {createHash} from 'node:crypto'
import {mkdirSync, writeFileSync, copyFileSync, readFileSync} from 'node:fs'
import {resolve, basename} from 'node:path'
import {build} from 'esbuild'
import {parse} from './parse.js'
import {history} from './context.js'
import {validate, matchesLine} from './comments.js'

const git = (...args) => execFileSync('git', args, {maxBuffer: 128 * 1024 ** 2})
const revision = git('rev-parse', 'HEAD').toString().trim()
const tree = git('ls-tree', '--full-tree', '-r', '-z', revision, '--', 'patches', 'metadata/comments').toString().split('\0').filter(Boolean)
const entries = [], comments = [], ids = new Set()
for (const record of tree) {
  const [info, path] = record.split('\t')
  const [mode, , blob] = info.split(' ')
  if (path.startsWith('metadata/comments/')) {
    if (mode !== '100644' || !/^metadata\/comments\/[\w-]+\.json$/.test(path)) throw Error(`Invalid comment: ${path}`)
    try {
      comments.push({...validate(JSON.parse(git('cat-file', 'blob', blob))), file:path})
    } catch (error) {
      throw Error(`${path}: ${error.message}`)
    }
    continue
  }
  const name = basename(path)
  const id = name.match(/^(\d+)/)?.[1]
  if (id && ids.has(id)) throw Error(`Duplicate ID ${id}`)
  if (id) ids.add(id)
  if (!/\.patch(\.sh)?$/.test(name)) continue
  if (!/^100(644|755)$/.test(mode) || !/^\d{4,}-/.test(name)) throw Error(`Invalid patch: ${path}`)
  entries.push({id, path, blob})
}
entries.sort((a, b) => a.id < b.id ? -1 : 1)
if (!entries.length) throw Error('Empty series')

// Use the objects at the named revision, excluding local edits and untracked files.
const bytes = execFileSync('git', ['cat-file', '--batch'], {
  input: entries.map(entry => entry.blob + '\n').join(''), maxBuffer: 128 * 1024 ** 2
})
const out = resolve(process.argv[2] || 'dist')
mkdirSync(`${out}/patch`, {recursive: true})
const context = history()
let offset = 0, count = 0
const patches = []
for (const entry of entries) {
  const end = bytes.indexOf(10, offset)
  const size = Number(bytes.toString('ascii', offset, end).split(' ')[2])
  const data = bytes.subarray(end + 1, end + 1 + size)
  offset = end + 2 + size
  const source = data.toString()
  const {files, ...meta} = parse(source, basename(entry.path))
  if (!meta.script && !Buffer.from(source).equals(data)) {
    const raw = data.toString('latin1').split(/^diff --git /m).slice(1)
    files.forEach((f,i) => { f.invalidEncoding = !isUtf8(Buffer.from(raw[i], 'latin1')) })
  }
  count += files.length
  Object.assign(entry, meta, {
    paths: [...new Set(files.flatMap(f => f.before ? [f.before, f.path] : [f.path]))],
    added: files.reduce((total, f) => total + (f.added || 0), 0),
    removed: files.reduce((total, f) => total + (f.removed || 0), 0),
    encodingWarning: !Buffer.from(source).equals(data)
  })
  patches.push({entry, files, source})
}
for (const follow of [false, true]) for (const {entry, files, source} of patches) {
  if (entry.path.startsWith('patches/FOLLOWUP/') !== follow) continue
  context.patch(entry, files, source)
  for (const c of comments) {
    if (c.target.kind === 'line' && c.target.id === entry.id && !matchesLine(files, c.target, entry.script)) c.unmatched = true
  }
  // Keep old tabs usable across unrelated pushes. The patch blob alone is
  // insufficient: a preceding patch can change the expanded context.
  const json = JSON.stringify(files)
  entry.data = `${createHash('sha256').update(json).digest('hex')}.json`
  writeFileSync(`${out}/patch/${entry.data}`, json)
}
console.log(context.summary())
writeFileSync(`${out}/series.json`, JSON.stringify({revision, entries, comments}))
for (const file of ['style.css', 'opal.svg']) copyFileSync(file, `${out}/${file}`)
for (const [family, weight] of [['@fontsource-variable/inter', 'wght'], ['@fontsource/jetbrains-mono', '400']]) {
  const name = basename(family)
  copyFileSync(`node_modules/${family}/files/${name}-latin-${weight}-normal.woff2`, `${out}/${name}.woff2`)
  copyFileSync(`node_modules/${family}/LICENSE`, `${out}/${name}-license.txt`)
}
await build({entryPoints: ['app.js'], bundle: true, minify: true, legalComments: 'linked',
  format: 'esm', splitting: true, outdir: out})
const html = readFileSync('index.html', 'utf8').replace(/"(app\.js|style\.css)"/g, (_, name) => {
  const version = createHash('sha256').update(readFileSync(`${out}/${name}`)).digest('hex')
  return `"${name}?v=${version}"`
})
writeFileSync(`${out}/index.html`, html)
writeFileSync(`${out}/licenses.txt`, ['diff/LICENSE', 'highlight.js/LICENSE', 'lowlight/license',
  'devlop/license', 'dequal/license'].map(file => file + '\n' + readFileSync(`node_modules/${file}`)).join('\n\n'))
console.log(`${revision}: ${entries.length} patches (${entries.filter(p => p.script).length} scripts), ${count} files including sources`)
