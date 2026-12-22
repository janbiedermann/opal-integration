import {plan, root} from './moves.js'
import {discussions, commentCommand} from './comments.js'

const $ = id => document.getElementById(id)
const main = document.querySelector('main')
const mobile = matchMedia('(max-width: 860px)')
const repo = 'https://github.com/janbiedermann/opal-integration'
const iconPaths = {
  chat:'M3 4H21V17H10L5 21V17H3ZM7 9H17M7 12H13',
  panel:'M3 4H21V20H3ZM10 4V20', search:'M17 10a7 7 0 1 1-14 0 7 7 0 1 1 14 0M15 15l6 6',
  folder:'M2 6V4H10L12 7H22V20H2ZM2 10H22', branch:'M6 3V15M9 15Q18 15 18 9M9 18a3 3 0 1 1-6 0 3 3 0 1 1 6 0M21 6a3 3 0 1 1-6 0 3 3 0 1 1 6 0',
  sun:'M17 12a5 5 0 1 1-10 0 5 5 0 1 1 10 0M12 2V4M12 20V22M2 12H4M20 12H22M5 5l1 1M18 18l1 1M19 5l-1 1M6 18l-1 1',
  moon:'M21 14A9 9 0 0 1 10 3A9 9 0 1 0 21 14Z', move:'M2 8V5H10L12 8H22V20H2ZM7 14H17M14 11L17 14 14 17',
  book:'M12 6Q7 3 2 5V19Q7 17 12 20Q17 17 22 19V5Q17 3 12 6V20',
  copy:'M9 9H21V21H9ZM15 6V3H3V15H6', close:'M5 5L19 19M19 5L5 19',
  up:'M6 15L12 9 18 15', down:'M6 9L12 15 18 9', left:'M15 6L9 12 15 18', right:'M9 6L15 12 9 18',
  file:'M5 2H14L19 7V22H5ZM14 2V7H19M9 13H15M9 17H14',
  wrap:'M3 6H21M3 12H17A3 3 0 0 1 17 18H11M14 15L11 18 14 21M3 18H6',
  link:'M10 14L14 10M12 6L14 4A4 4 0 0 1 20 10L16 14M8 10L4 14A4 4 0 0 0 10 20L12 18',
  external:'M14 3H21V10M21 3L11 13M10 5H4V20H19V14',
  unified:'M3 4H21V20H3ZM3 12H21', split:'M3 4H21V20H3ZM12 4V20'
}
function icon(name) {
  const ns = 'http://www.w3.org/2000/svg'
  const svg = document.createElementNS(ns, 'svg')
  svg.setAttribute('viewBox', '0 0 24 24')
  svg.setAttribute('aria-hidden', true)
  const path = document.createElementNS(ns, 'path')
  path.setAttribute('d', iconPaths[name])
  svg.append(path)
  return svg
}
function el(tag, cls, ...children) {
  const node = document.createElement(tag)
  node.className = cls
  node.append(...children)
  return node
}
function button(name, title, action, text = '') {
  const node = el('button', text ? '' : 'icon', icon(name))
  if (text) node.append(el('span', '', text))
  node.title = title
  node.setAttribute('aria-label', title)
  node.onclick = action
  return node
}
function link(text, href, cls = '') {
  const node = el('a', cls, text)
  node.href = href
  return node
}
function stats(p) {
  return el('span', 'stats', el('b', 'plus', `+${p.added}`), el('b', 'minus', `−${p.removed}`))
}
function theme(dark) {
  document.documentElement.dataset.theme = dark ? 'dark' : 'light'
  $('theme').replaceChildren(icon(dark ? 'sun' : 'moon'))
}
for (const node of document.querySelectorAll('[data-icon]')) node.prepend(icon(node.dataset.icon))
theme((localStorage.theme || (matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light')) === 'dark')
$('theme').onclick = () => {
  theme(document.documentElement.dataset.theme !== 'dark')
  localStorage.theme = document.documentElement.dataset.theme
}
$('browse').onclick = () => $('layout').classList.toggle('toggle')
mobile.onchange = () => $('layout').classList.remove('toggle')

let revision, entries, current, files, filtered, diff, threads, generation = 0, fileIndex = 0
let split = localStorage.split === 'true', wrap = localStorage.wrap !== 'false'
let base = 'patches/'
const selected = new Set()
const group = p => p.path.slice(root(p.path).length).split('/').slice(0, -1).join('/')
const route = (id, index = 0, hunk = 0) => `#${id}/${index + 1}/${hunk + 1}`
async function load(path) {
  const response = await fetch(path)
  if (!response.ok) throw Error(`${path}: HTTP ${response.status}`)
  return response.json()
}
function report(err) {
  files = current = null
  $('intro').replaceChildren(el('h2', '', 'Could not load this review'), el('p', '', err.message))
  $('viewer').replaceChildren()
}
function groups() {
  const topics = new Set()
  for (const p of entries) if (root(p.path) === base && group(p)) {
    const parts = group(p).split('/')
    while (parts.length) {
      topics.add(parts.join('/'))
      parts.pop()
    }
  }
  return [...topics].sort()
}
function chooseBase(value) {
  base = value
  $('series').setAttribute('aria-pressed', base === 'patches/')
  $('follow').setAttribute('aria-pressed', base !== 'patches/')
  $('topic').replaceChildren(new Option('All PR groups & topics', ''), ...groups().map(t => {
    const n = threads.directories.get(base + t).length
    return new Option(n ? `${t} · ${n} comments` : t, t)
  }))
  $('query').value = ''
  renderList()
}
function showBase(value) {
  chooseBase(value)
  if (filtered.length) location.hash = route(filtered[0].id)
}
$('series').onclick = () => showBase('patches/')
$('follow').onclick = () => showBase('patches/FOLLOWUP/')
$('topic').onchange = $('query').oninput = () => renderList()
function renderList() {
  const q = $('query').value.trim().toLowerCase().split(/\s+/)
  const topic = $('topic').value
  filtered = entries.filter(p => root(p.path) === base && (!topic || (group(p) + '/').startsWith(topic + '/')) &&
    q.every(term => p.search.includes(term)))
  $('results').textContent = `${filtered.length} patch${filtered.length === 1 ? '' : 'es'}`
  const items = document.createDocumentFragment()
  for (const p of filtered) {
    const check = el('input', '')
    check.type = 'checkbox'
    check.checked = selected.has(p.path)
    check.setAttribute('aria-label', `Select ${p.id} for move`)
    check.onchange = () => {
      if (check.checked) selected.add(p.path)
      else selected.delete(p.path)
      $('count').textContent = selected.size
    }
    const a = link('', route(p.id))
    a.append(el('div', 'row', el('b', 'id', p.id), el('span', 'group', group(p) || 'FOLLOWUP')),
      el('div', 'subject', p.subject))
    const n = threads.patches.get(p.id).comments.length
    if (n) a.firstElementChild.append(el('span', 'bubble', icon('chat'), String(n)))
    a.title = `${p.path}\n${p.subject}`
    a.onclick = () => { if (mobile.matches) $('layout').classList.remove('toggle') }
    const item = el('div', 'item', check, a)
    item.id = `p-${p.id}`
    if (p === current) item.setAttribute('aria-current', 'true')
    items.append(item)
  }
  if (!filtered.length) items.append(el('p', 'empty', 'No matching patches in this series.'))
  $('list').replaceChildren(items)
  $('list').scrollTop = 0
  if (current) renderIntro()
}
function neighbor(delta) {
  const pos = filtered.indexOf(current)
  const p = filtered[pos + delta]
  const btn = button(delta < 0 ? 'left' : 'right', delta < 0 ? 'Previous patch' : 'Next patch', () => location.hash = route(p.id))
  btn.disabled = pos < 0 || !p
  return btn
}
function renderIntro() {
  const p = current
  const source = link('Source', `${repo}/blob/${revision}/${p.path.split('/').map(encodeURIComponent).join('/')}`, 'source')
  source.append(icon('external'))
  const crumb = el('div', 'row crumb', el('b', 'id', p.id), el('span', 'place', p.path.slice(8, p.path.lastIndexOf('/'))),
    el('span', 'grow'), neighbor(-1), neighbor(1))
  const meta = el('div', 'row meta')
  if (p.author) meta.append(el('strong', '', p.author))
  if (p.date && !isNaN(Date.parse(p.date))) meta.append(el('span', '', new Date(p.date).toLocaleDateString('en-GB', {dateStyle:'medium', timeZone:'UTC'})))
  if (p.original) {
    const sha = el('span', 'sha', icon('branch'), p.original.slice(0, 9))
    sha.title = `Patch header: ${p.original}`
    meta.append(sha)
  }
  meta.append(source)
  meta.append(button('chat', 'Patch comments', () => discuss('Patch'), `Patch ${threads.patches.get(p.id).comments.length}`),
    button('folder', 'Directory comments', () => discuss('Directory'), `Directory ${threads.directories.get(parent(p)).length}`))
  if (!p.script) meta.append(el('span', 'grow'), stats(p))
  $('intro').replaceChildren(crumb, el('h1', '', p.subject), meta)
  if (root(p.path) !== 'patches/') $('intro').append(el('p', 'notice', 'FOLLOWUP · Separate from the applied series'))
  if (p.script) $('intro').append(el('p', 'notice', '.patch.sh · Bash source only. The generated changes are not shown.'))
  if (p.encodingWarning) $('intro').append(el('p', 'notice', 'Contains non-UTF-8 bytes. See Source for the original.'))
}

async function navigate() {
  const token = ++generation
  const [id, file, hunk] = location.hash.slice(1).split('/')
  // Open a compact replacement diff on first visit, with the list in series order.
  const p = entries.find(p => p.id === (id || '0005')) || (!id && entries[0])
  if (!p) return report(Error('Unknown patch ID. Choose another patch from the browser.'))
  if (p !== current || !files) {
    current = p
    files = null
    if (base !== root(p.path)) chooseBase(root(p.path))
    $('list').querySelector('[aria-current]')?.removeAttribute('aria-current')
    const active = $('p-' + p.id)
    active?.setAttribute('aria-current', 'true')
    active?.scrollIntoView({block:'nearest'})
    renderIntro()
    main.scrollTop = 0
    $('viewer').replaceChildren(el('p', '', 'Loading…'))
    try {
      const [data, module] = await Promise.all([load(`patch/${p.blob}.json`), import('./diff.js')])
      if (token !== generation) return
      files = data
      diff = module
    } catch (e) {
      if (token === generation) report(e)
      return
    }
  }
  if (!files[Number(file || 1) - 1]) return report(Error('File not found in this patch.'))
  fileIndex = Number(file || 1) - 1
  renderFile(Number(hunk || 1) - 1)
}

function renderFile(start = 0) {
  const file = files[fileIndex]
  const side = split && !current.script
  const lang = diff.language(file.path)
  const bar = el('div', 'toolbar')
  const select = el('select', '')
  select.setAttribute('aria-label', 'Changed file')
  files.forEach((f, index) => select.add(new Option(`${index + 1} / ${files.length}   ${f.path}`, index)))
  select.value = fileIndex
  select.title = file.path
  select.onchange = () => location.hash = route(current.id, Number(select.value))
  const controls = el('div', 'row controls')
  const reveal = block => {
    if (!block) return
    // Wrapped rows may grow above the target as lazy chunks enter the viewport.
    // Keep the requested heading anchored until the reader scrolls away.
    anchor = block
    block.scrollIntoView()
  }
  let anchor
  const boundary = () => main.getBoundingClientRect().top + bar.offsetHeight
  main.onscroll = () => {
    if (anchor && Math.abs(anchor.getBoundingClientRect().top - boundary()) > 3) anchor = null
  }
  const jump = delta => {
    const headings = [...$('viewer').querySelectorAll('.block')]
    const top = boundary() + 3
    const i = Math.max(0, headings.findLastIndex(h => h.getBoundingClientRect().top <= top))
    const next = Math.max(0, Math.min(headings.length - 1, i + delta))
    reveal(headings[next])
    history.replaceState(null, '', route(current.id, fileIndex, next))
  }
  if (file.hunks.length > 1) controls.append(button('up', 'Previous hunk', () => jump(-1)), button('down', 'Next hunk', () => jump(1)))
  if (!current.script) {
    const modes = el('div', 'modes')
    for (const name of ['Unified', 'Split']) {
      const mode = button(name.toLowerCase(), name, () => {
        split = name === 'Split'
        localStorage.split = split
        refreshView()
      }, name)
      mode.setAttribute('aria-pressed', split === (name === 'Split'))
      modes.append(mode)
    }
    controls.append(modes)
  }
  const toggle = button('wrap', 'Wrap lines', () => {
    wrap = !wrap
    localStorage.wrap = wrap
    refreshView()
  })
  toggle.setAttribute('aria-pressed', wrap)
  controls.append(toggle)
  bar.append(el('label', 'select', icon('file'), select), controls)
  const body = el('div', 'file')
  const url = link(icon('link'), route(current.id, fileIndex), 'permalink')
  url.title = 'Link to this file'
  const label = el('div', 'file-title', el('span', 'status', file.status), el('span', 'path', file.path), url)
  if (!current.script) label.append(stats(file))
  body.append(label)
  if (file.before) body.append(el('div', 'info', `From ${file.before}`))
  if (file.meta.length) body.append(el('div', 'info', file.meta.join(' · ')))
  const observer = new IntersectionObserver(items => {
    if (!bar.isConnected) return
    for (const item of items) if (item.isIntersecting) {
      observer.unobserve(item.target)
      item.target.paint()
    }
    if (anchor) anchor.scrollIntoView()
  }, {root: main, rootMargin:'700px'})
  renderFile.observer?.disconnect()
  renderFile.observer = observer
  const code = el('div', `code${side ? ' side' : ''}${wrap ? ' wrap' : ''}${current.script ? ' script' : ''}`)
  if (!wrap) {
    // Both halves share the same width, even across lazy chunks and hunks.
    let columns = 0
    for (const hunk of file.hunks) for (const line of hunk.lines) {
      columns = Math.max(columns, line.replaceAll('\t', '    ').length)
    }
    code.style.setProperty('--width', `${(columns + 16) * (side ? 2 : 1)}ch`)
  }
  for (const [i, hunk] of file.hunks.entries()) {
    const head = link('', route(current.id, fileIndex, i), 'hunk')
    head.append(el('b', '', hunk.range || ''), el('span', '', hunk.label.trim()))
    head.title = `Hunk ${i + 1} of ${file.hunks.length} · ${hunk.label}`
    const block = el('div', 'block', head)
    code.append(block)
    const rows = diff.rows(hunk, side)
    for (let j = 0; j < rows.length; j += 80) {
      const chunk = el('div', 'chunk')
      const batch = rows.slice(j, j + 80)
      chunk.style.minHeight = `${batch.length * 22}px`
      chunk.paint = () => {
        for (const row of batch) {
          const pair = el('div', 'line')
          row.forEach((line, col) => pair.append(cell(line, lang, side, col)))
          chunk.append(pair)
        }
        chunk.paint = null
      }
      block.append(chunk)
      observer.observe(chunk)
    }
  }
  body.append(code)
  const footer = el('div', 'row footer')
  for (const delta of [-1, 1]) {
    const index = fileIndex + delta
    const next = button(delta < 0 ? 'left' : 'right', delta < 0 ? 'Previous file' : 'Next file',
      () => location.hash = route(current.id, index), delta < 0 ? 'Previous file' : 'Next file')
    next.disabled = !files[index]
    footer.append(next)
  }
  $('viewer').replaceChildren(bar, body, footer)
  main.scrollTop = 0
  if (start > 0) reveal(code.querySelectorAll('.block')[start])
}
function refreshView() {
  const top = main.scrollTop
  const lines = [...$('viewer').querySelectorAll('.chunk')]
  const index = lines.findIndex(chunk => chunk.getBoundingClientRect().bottom > document.querySelector('.toolbar').getBoundingClientRect().bottom)
  const offset = index < 0 ? 0 : lines[index].getBoundingClientRect().top
  renderFile()
  const chunk = $('viewer').querySelectorAll('.chunk')[index]
  main.scrollTop = index > 0 ? chunk.getBoundingClientRect().top - offset : top
}
function cell(line, lang, side, col) {
  if (!line) return el('div', 'cell blank')
  const {sign, text, marks} = line
  const cell = el('div', 'cell ' + ({'+':'add', '-':'del', '\\':'note'}[sign] || 'context'))
  if (!current.script && (!side || !col)) cell.append(el('span', 'num', line.old ?? ''))
  if (!side || col) cell.append(el('span', 'num', line.next ?? ''))
  cell.append(el('span', 'sign', sign))
  const code = el('code', '')
  let pos = 0
  for (const [value, scope] of diff.tokens(text, lang)) {
    const span = scope ? el('span', scope) : code
    const end = pos + value.length
    for (const [a, b] of marks) {
      if (a >= end || b <= pos) continue
      if (a > pos) span.append(text.slice(pos, a))
      span.append(el('mark', '', text.slice(Math.max(pos, a), Math.min(end, b))))
      pos = Math.min(end, b)
    }
    if (pos < end) span.append(text.slice(pos, end))
    if (scope) code.append(span)
    pos = end
  }
  cell.append(code)
  return cell
}

const parent = p => p.path.slice(0, p.path.lastIndexOf('/'))
const discussion = $('discussion')
let target
const drafts = new Map()
function card(c) {
  const {kind, path, id, subject} = c.target
  const node = el('article', '')
  const title = kind === 'patch' ? `${id} · ${subject}` : path
  if (c.reason) {
    node.append(el('strong', 'minus', c.reason), el('div', 'context-title', title))
    for (const p of c.candidates || []) node.append(link(`Same content at ${p.id} ↗`, route(p.id), 'source'))
  } else if (!target) {
    if (kind === 'patch') node.append(link(title, route(id), 'source'))
    else node.append(button('folder', path, () => discuss('Directory', path), path))
  }
  const original = link(`Original · ${c.revision.slice(0, 9)}`,
    `${repo}/${kind === 'patch' ? 'blob' : 'tree'}/${c.revision}/${path}`, 'source')
  original.title = path
  node.append(el('div', 'byline', el('strong', '', c.author), new Date(c.created).toLocaleString()),
    el('div', 'comment-body', c.body),
    el('div', 'row', original, link('JSON ↗', `${repo}/blob/${revision}/${c.file}`, 'source')))
  if (kind === 'patch' && (c.reason || threads.patches.get(id).path !== path)) node.append(el('div', 'was', path))
  for (const a of node.querySelectorAll('a[href^="#"]')) a.onclick = () => {
    discussion.close()
    if (mobile.matches) $('layout').classList.remove('toggle')
  }
  return node
}
function discardPreview() {
  $('draft').hidden = true
  $('generate').hidden = false
  $('feedback').textContent = $('comment-command').value = ''
}
function discuss(scope, directory = current ? parent(current) : 'patches') {
  if (target) drafts.set(target.path, $('body').value)
  const thread = $('thread')
  thread.replaceChildren()
  discardPreview()
  const patch = current && threads.patches.get(current.id)
  const lists = {Patch:patch?.comments, Directory:threads.directories.get(directory),
    Current:threads.active, Outdated:threads.outdated}
  $('scopes').replaceChildren()
  for (const [label, list] of Object.entries(lists)) {
    if (!list) continue
    const tab = el('button', '', label, el('span', '', String(list.length)))
    tab.setAttribute('aria-pressed', label === scope)
    tab.onclick = () => discuss(label, directory)
    $('scopes').append(tab)
  }
  target = null
  if (scope === 'Directory') {
    target = {kind:'directory', path:directory}
    const select = el('select', '')
    select.setAttribute('aria-label', 'Comment directory')
    for (const path of [...threads.directories.keys()].sort()) {
      select.add(new Option(`${path} · ${threads.directories.get(path).length}`, path))
    }
    select.value = directory
    select.onchange = () => discuss(scope, select.value)
    thread.append(el('label', 'select', icon('folder'), select), el('div', 'was', directory))
  } else if (scope === 'Patch') {
    const {id, path, blob, subject} = patch
    target = {kind:'patch', id, path, blob, subject}
    thread.append(el('div', 'context-title', el('b', 'id', id), '  ', subject))
  } else if (scope === 'Outdated') {
    thread.append(el('p', '', 'Missing directories and patches with changed IDs or content. Review the original before commenting again.'))
  }
  $('compose').hidden = !target
  $('body').value = drafts.get(target?.path) || ''
  thread.append(...lists[scope].map(card))
  if (!lists[scope].length) thread.append(el('p', 'empty', scope === 'Outdated' ? 'No outdated comments.' :
    target ? 'No comments yet.' : 'No current comments. Choose Patch or Directory to start a discussion.'))
  if (!discussion.open) discussion.showModal()
  discussion.scrollTop = 0
}
$('comments').onclick = () => discuss('Current')
$('close-discussion').onclick = () => discussion.close()
$('author').oninput = $('body').oninput = discardPreview
$('generate').onclick = () => {
  try {
    const record = {revision, created:new Date().toISOString(), author:$('author').value, body:$('body').value, target}
    $('comment-command').value = commentCommand(record, crypto.randomUUID())
    $('feedback').textContent = ''
    $('draft').hidden = false
    $('generate').hidden = true
    $('copy-comment').scrollIntoView({block:'nearest'})
  } catch (e) {
    $('feedback').textContent = e.message
  }
}

function preview() {
  $('validation').textContent = ''
  $('copy').disabled = true
  $('command').value = ''
  $('preview').replaceChildren()
  try {
    const {moves, command} = plan(revision, [...selected], $('target').value)
    for (const {path, dest} of moves) $('preview').append(el('div', '', path, el('strong', '', ` → ${dest}`)))
    $('command').value = command
    $('copy').disabled = false
  } catch (err) {
    $('validation').textContent = err.message
  }
}
$('organize').onclick = () => {
  if (!selected.size && current) {
    selected.add(current.path)
    $('count').textContent = selected.size
    const box = $('p-' + current.id)?.querySelector('input')
    if (box) box.checked = true
  }
  if (!selected.size) return
  const prefix = root([...selected][0])
  $('selection').textContent = `${selected.size} selected · ${revision.slice(0, 10)}`
  $('target-label').textContent = `Destination under ${prefix}`
  $('target').value = ''
  $('suggestions').replaceChildren(...[...new Set(entries.filter(p => root(p.path) === prefix).map(group))].sort().map(t => new Option(t, t)))
  preview()
  $('moves').showModal()
  $('target').focus()
}
$('clear').onclick = () => {
  selected.clear()
  $('count').textContent = '0'
  $('list').querySelectorAll('input:checked').forEach(box => box.checked = false)
  $('moves').close()
}
$('target').oninput = preview
$('dismiss').onclick = () => $('moves').close()
async function copy(command, status) {
  try {
    await navigator.clipboard.writeText(command.value)
    status.textContent = 'Copied. Review before running.'
  } catch {
    command.select()
    status.textContent = 'Copy the selected command manually.'
  }
}
$('copy').onclick = () => copy($('command'), $('validation'))
$('copy-comment').onclick = () => copy($('comment-command'), $('feedback'))
document.addEventListener('keydown', e => {
  if (e.key === '/' && !$('moves').open && !discussion.open && document.activeElement !== $('query')) {
    e.preventDefault()
    $('layout').classList.toggle('toggle', mobile.matches)
    $('query').focus()
  }
  if (e.key === 'Escape' && mobile.matches) $('layout').classList.remove('toggle')
})
async function start() {
  const data = await load('series.json')
  ;({revision, entries} = data)
  threads = discussions(entries, data.comments || [])
  $('comments').querySelector('b').textContent = threads.active.length + threads.outdated.length
  for (const p of entries) p.search = [p.path, p.subject, ...p.paths].join('\n').toLowerCase()
  $('revision').href = `${repo}/tree/${revision}`
  $('revision').append('master', el('span', 'grow'), revision.slice(0, 10), icon('external'))
  $('series').append(el('span', '', entries.filter(p => root(p.path) === base).length))
  $('follow').append(el('span', '', entries.filter(p => root(p.path) !== base).length))
  chooseBase(base)
  window.onhashchange = navigate
  await navigate()
}
start().catch(report)
