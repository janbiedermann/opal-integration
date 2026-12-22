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

let revision, entries, current, files, filtered, diff, threads, generation = 0, topic = ''
let split = localStorage.split === 'true', wrap = localStorage.wrap !== 'false'
let base = 'patches/'
const selected = new Set()
const route = (id, index, hunk) => `#${id}` + (index == null ? '' : `/${index + 1}` + (hunk == null ? '' : `/${hunk + 1}`))
const lineURL = t => route(t.id, t.index) + `/${t.side}-${t.number}`
async function load(path) {
  const response = await fetch(path, {cache:path === 'series.json' ? 'no-cache' : 'default'})
  if (response.status === 404 && path.startsWith('patch/')) {
    throw Error('This snapshot is no longer available. Save any drafts, then reload to review the latest series.')
  }
  if (!response.ok) throw Error(`${path}: HTTP ${response.status}`)
  return response.json()
}
function report(err) {
  files = current = null
  $('intro').replaceChildren(el('h2', '', 'Could not load this review'), el('p', '', err.message))
  $('viewer').replaceChildren()
}
const picker = $('picker'), choices = $('choices')
$('close-picker').onclick = () => picker.close()
function pick(title, hint, legend, draw) {
  $('pick-title').textContent = title
  $('legend').textContent = legend
  const field = $('find')
  field.placeholder = hint
  field.value = ''
  field.oninput = () => {
    choices.replaceChildren()
    draw(field.value.trim().toLowerCase())
    if (!choices.children.length) choices.append(el('p', 'empty', 'No results'))
  }
  picker.onkeydown = e => {
    const buttons = [...choices.querySelectorAll('.pick')]
    const i = buttons.indexOf(document.activeElement)
    if (e.key === 'Enter' && e.target === field) buttons[0]?.click()
    if (!['ArrowDown', 'ArrowUp'].includes(e.key)) return
    e.preventDefault()
    const next = i + (e.key === 'ArrowDown' ? 1 : -1)
    ;(buttons[next] || field).focus()
  }
  field.oninput()
  picker.showModal()
  field.focus()
}
function badge(path) {
  const n = threads.directories.get(path)?.length || 0
  const count = el('span', 'bubble' + (n ? ' positive' : ''), icon('chat'), String(n))
  count.title = `${n} comments directly on ${path}`
  count.setAttribute('aria-label', count.title)
  return count
}
function folders(selectedPath, choose, prefix = '', moving = false) {
  const all = [...threads.directories.keys()].sort().filter(path =>
    (!prefix || path + '/' === prefix || root(path + '/') === prefix) && (!moving || path + '/' !== prefix))
  const expanded = new Set(['patches', prefix.slice(0,-1)])
  for (const path of all) if (selectedPath.startsWith(path + '/')) expanded.add(path)
  pick('Directories', 'Find a group or topic…', 'Counts show comments directly on each directory. Patch, subdirectory and outdated comments are excluded.', query => {
    const matches = all.filter(t => t.toLowerCase().includes(query))
    for (const path of matches) {
      const parent = path.slice(0, path.lastIndexOf('/'))
      if (!query && all.includes(parent) && (!expanded.has(parent) || !choices.querySelector(`[data-path="${CSS.escape(parent)}"]`))) continue
      const row = el('div', 'directory')
      row.dataset.path = path
      row.style.paddingLeft = query ? 0 : `${Math.max(0,path.split('/').length - all[0].split('/').length) * 14}px`
      const open = expanded.has(path)
      const toggle = button(open ? 'down' : 'right', `${open ? 'Collapse' : 'Expand'} ${path}`, () => {
        if (open) expanded.delete(path)
        else expanded.add(path)
        $('find').oninput()
        choices.querySelector(`[data-path="${CSS.escape(path)}"] button`).focus()
      })
      toggle.setAttribute('aria-expanded', open)
      if (query || !all.some(t => t.startsWith(path + '/'))) toggle.style.visibility = 'hidden'
      const label = el('button', 'pick', icon('folder'), el('span','grow',query ? path : path.split('/').pop()), badge(path))
      label.setAttribute('aria-pressed',path === selectedPath)
      label.onclick = () => { picker.close(); choose(path) }
      label.onkeydown = e => {
        if (!toggle.style.visibility && ((e.key === 'ArrowRight' && !open) || (e.key === 'ArrowLeft' && open))) {
          toggle.click()
          choices.querySelector(`[data-path="${CSS.escape(path)}"] .pick`)?.focus()
        }
      }
      row.append(toggle, label)
      choices.append(row)
    }
  })
}
function chooseBase(value) {
  base = value
  $('series').setAttribute('aria-pressed', base === 'patches/')
  $('follow').setAttribute('aria-pressed', base !== 'patches/')
  topic = ''
  $('query').value = ''
  renderList()
}
function showBase(value) {
  chooseBase(value)
  if (filtered.length) location.hash = route(filtered[0].id)
}
$('series').onclick = () => showBase('patches/')
$('follow').onclick = () => showBase('patches/FOLLOWUP/')
$('topic').onclick = () => folders(topic || base.slice(0,-1), path => {
  topic = path + '/' === base ? '' : path
  renderList()
}, base)
$('query').oninput = () => renderList()
function renderList() {
  const q = $('query').value.trim().toLowerCase().split(/\s+/)
  $('topic').replaceChildren(icon('folder'), el('span', 'grow', topic || 'All directories'), badge(topic || base.slice(0,-1)), icon('down'))
  filtered = entries.filter(p => root(p.path) === base && (!topic || p.path.startsWith(topic + '/')) &&
    q.every(term => p.search.includes(term)))
  $('results').textContent = `${filtered.length} patch${filtered.length === 1 ? '' : 'es'}`
  const width = filtered.reduce((max, p) => Math.max(max, p.id.length), 4)
  $('list').style.setProperty('--id-width', `${Math.min(width, 14)}ch`)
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
    a.append(el('b', 'id', p.id), el('span', 'subject', p.subject))
    const n = threads.patches.get(p.id).comments.length
    if (n) a.append(el('span', 'bubble', icon('chat'), String(n)))
    a.title = `${p.path}\n${p.subject}`
    a.onclick = () => { if (mobile.matches) $('layout').classList.remove('toggle'); main.scrollTop = 0 }
    const item = el('div', 'item', check, a)
    item.id = `p-${p.id}`
    if (p === current) item.setAttribute('aria-current', 'true')
    items.append(item)
  }
  if (!filtered.length) items.append(el('p', 'empty', 'No matching patches in this series.'))
  $('list').replaceChildren(items)
  $('list').scrollTop = 0
  if (current) pager()
}
function pager() {
  const series = filtered.includes(current) ? filtered : entries.filter(p => root(current.path) === root(p.path))
  const pos = series.indexOf(current)
  function neighbor(delta) {
    const p = series[pos + delta]
    const name = delta < 0 ? 'Previous patch' : 'Next patch'
    const node = p ? link(name,route(p.id),'neighbor') : el('button','neighbor',name)
    if (!p) node.disabled = true
    node.title = p ? `${name} (${delta < 0 ? '[' : ']'}) · ${p.id} ${p.subject}` : name
    node.id = delta < 0 ? 'previous' : 'next'
    if (delta < 0) node.prepend(icon('left'))
    else node.append(icon('right'))
    return node
  }
  $('pager').replaceChildren(neighbor(-1), el('span','position',`${pos + 1} / ${series.length}`), neighbor(1))
}
function renderIntro() {
  const p = current
  const source = link('Source', `${repo}/blob/${revision}/${p.path.split('/').map(encodeURIComponent).join('/')}`, 'source')
  source.append(icon('external'))
  pager()
  const crumb = el('div', 'row crumb', el('b', 'id', p.id), el('span', 'place', parent(p).slice(8) || 'patches'))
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
  const p = entries.find(p => p.id === (id || '0404')) || (!id && entries[0])
  if (!p) return report(Error('Unknown patch ID. Choose another patch from the browser.'))
  if (p !== current || !files) {
    current = p
    closeEditor()
    expanded.clear()
    files = null
    if (base !== root(p.path)) chooseBase(root(p.path))
    $('list').querySelector('[aria-current]')?.removeAttribute('aria-current')
    const active = $('p-' + p.id)
    active?.setAttribute('aria-current', 'true')
    if (active && (active.offsetTop < $('list').scrollTop || active.offsetTop + active.offsetHeight > $('list').scrollTop + $('list').clientHeight)) {
      active.scrollIntoView({block:'center'})
    }
    renderIntro()
    main.scrollTop = 0
    $('viewer').replaceChildren(el('p', '', 'Loading…'))
    try {
      const [data, module] = await Promise.all([load(`patch/${p.data}`), import('./diff.js')])
      if (token !== generation) return
      files = data
      diff = module
      renderCommit()
    } catch (e) {
      if (token === generation) report(e)
      return
    }
  }
  if (!files[Number(file || 1) - 1]) return report(Error('File not found in this patch.'))
  if (!file) { main.scrollTop = 0; return }
  const index = Number(file) - 1
  const line = hunk?.match(/^(old|new)-(\d+)$/)
  if (line) {
    const key = `${index}-${hunk}`
    const chunk = byLine.get(key)
    if (!chunk) {
      const gap = files[index].gaps?.find(g => {
        const n = line[1] === 'old' ? g.start : g.end
        return n <= Number(line[2]) && Number(line[2]) < n + g.lines.length
      })
      if (gap && !expanded.has(gap)) {
        expanded.add(gap)
        renderCommit()
      }
    }
    byLine.get(key)?.paint?.()
    const node = $(key)
    if (node) {
      main.querySelector('.focused')?.classList.remove('focused')
      node.closest('.line').classList.add('focused')
      node.scrollIntoView({block:'center'})
      // Avoid clipping the patch ID when the linked line fits near the top.
      if (node.getBoundingClientRect().top + main.scrollTop < innerHeight * 0.7) main.scrollTop = 0
      return
    }
  }
  reveal($(hunk && !line ? `h${index}-${Number(hunk)-1}` : `f${index}`))
}

const expanded = new Set(), byLine = new Map()
let anchor, observer
function reveal(block) {
  if (!block) return
  if (block.classList.contains('block')) {
    block.style.scrollMarginTop = `${block.closest('.file').querySelector('.file-title').offsetHeight + 4}px`
  }
  anchor = block
  block.scrollIntoView()
}
function jumpTo(url) {
  if (location.hash === url) navigate()
  else location.hash = url
}
function filePicker() {
  pick('Changed files', 'Find a file…', `${files.length} files in patch ${current.id}`, q => {
    files.forEach((f,i) => {
      if (![f.path, f.before || ''].some(path => path.toLowerCase().includes(q))) return
      const a = el('button', 'pick', el('span','id', String(i+1)), el('span','grow path',f.path))
      if (!current.script) a.append(stats(f))
      a.onclick = () => { picker.close(); jumpTo(route(current.id, i)) }
      choices.append(a)
    })
  })
}
function renderCommit() {
  closeEditor()
  anchor = null
  observer?.disconnect()
  byLine.clear()
  const bar = el('div', 'toolbar')
  const controls = el('div', 'row controls')
  const boundary = () => main.getBoundingClientRect().top + bar.offsetHeight + $('pager').offsetHeight
  main.onscroll = () => {
    if (anchor && Math.abs(anchor.getBoundingClientRect().top - boundary() - parseFloat(getComputedStyle(anchor).scrollMarginTop)) > 3) anchor = null
  }
  const jump = delta => {
    const headings = [...$('viewer').querySelectorAll('.block:not(.extra)')]
    const top = boundary() + 7
    const i = Math.max(0, headings.findLastIndex(h =>
      h.getBoundingClientRect().top <= top + h.closest('.file').querySelector('.file-title').offsetHeight))
    const next = Math.max(0, Math.min(headings.length - 1, i + delta))
    jumpTo(headings[next].querySelector('a').hash)
  }
  if (files.reduce((n,f) => n + f.hunks.length, 0) > 1) controls.append(button('up', 'Previous hunk', () => jump(-1)), button('down', 'Next hunk', () => jump(1)))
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
  const index = button('file','Changed files',filePicker,`${files.length} file${files.length === 1 ? '' : 's'}`)
  index.append(icon('down'))
  bar.append(index, controls)
  observer = new IntersectionObserver(items => {
    if (!bar.isConnected) return
    for (const item of items) if (item.isIntersecting) item.target.paint?.()
    if (anchor) anchor.scrollIntoView()
  }, {root: main, rootMargin:'550px'})
  const viewer = $('viewer')
  viewer.replaceChildren(bar)
  const comments = threads.patches.get(current.id).comments.filter(c => c.target.kind === 'line')
  files.forEach((file, i) => viewer.append(renderFile(file,i,comments.filter(c => c.target.index === i))))
  main.scrollTop = 0
}
function renderFile(file, fileIndex, comments) {
  const side = split && !current.script
  const lang = diff.language(file.path)
  const body = el('section', 'file')
  body.id = `f${fileIndex}`
  const url = link(icon('link'), route(current.id, fileIndex), 'permalink')
  url.title = 'Link to this file'
  const label = el('div', 'file-title', el('span', 'status', file.status), el('strong', 'path', file.path), url)
  if (!current.script) label.append(stats(file))
  body.append(label)
  if (file.before) body.append(el('div', 'info', `From ${file.before}`))
  if (file.meta.length) body.append(el('div', 'info', file.meta.join(' · ')))
  if (file.unavailable) body.append(el('div', 'info', 'Omitted context unavailable · source could not be verified.'))
  const code = el('div', `code${side ? ' side' : ''}${wrap ? ' wrap' : ''}${current.script ? ' script' : ''}`)
  if (!wrap) {
    // Both halves share the same width, even across lazy chunks and hunks.
    let columns = 0
    for (const hunk of [...file.hunks, ...file.gaps || []]) for (const line of hunk.lines) {
      columns = Math.max(columns, line.replaceAll('\t', '    ').length)
    }
    code.style.setProperty('--width', `${(columns + 16) * (side ? 2 : 1)}ch`)
  }
  function chunks(block, hunk) {
    const rows = diff.rows(hunk, side)
    for (let j = 0; j < rows.length; j += 80) {
      const chunk = el('div', 'chunk')
      const batch = rows.slice(j, j + 80)
      chunk.style.minHeight = `${batch.length * 22}px`
      for (const pair of batch) for (const line of pair) {
        if (line?.old && !current.script) byLine.set(`${fileIndex}-old-${line.old}`, chunk)
        if (line?.next) byLine.set(`${fileIndex}-new-${line.next}`, chunk)
      }
      chunk.paint = () => {
        observer.unobserve(chunk)
        for (const row of batch) {
          const pair = el('div', 'line')
          row.forEach((line, col) => pair.append(cell(line, lang, side, col, fileIndex)))
          chunk.append(pair)
          for (const c of comments) {
            const t = c.target
            if (pair.querySelector(`[id="${fileIndex}-${t.side}-${t.number}"]`)) {
              const article = card(c, true)
              article.className = 'inline'
              chunk.append(article)
            }
          }
        }
        chunk.paint = null
      }
      block.append(chunk)
      observer.observe(chunk)
    }
  }
  function gap(i) {
    const g = file.gaps?.[i]
    if (!g?.lines.length) return
    const n = g.lines.length
    const pinned = comments.some(({target:t}) => {
      const start = t.side === 'old' ? g.start : g.end
      return t.number >= start && t.number < start + n
    })
    const block = el('div','block extra')
    const toggle = button(i ? 'down' : 'up','Expand unchanged lines', () => {
      if (expanded.has(g)) expanded.delete(g)
      else expanded.add(g)
      paint()
    })
    toggle.className = 'expand'
    function paint() {
      const open = pinned || expanded.has(g)
      toggle.disabled = pinned
      const title = `${pinned ? 'Commented context ·' : open ? 'Hide' : 'Show'} ${n} unchanged line${n === 1 ? '' : 's'}`
      toggle.setAttribute('aria-expanded', open)
      toggle.setAttribute('aria-label',title)
      toggle.title = title
      toggle.replaceChildren(icon(open ? 'up' : i ? 'down' : 'up'), title)
      block.replaceChildren(toggle)
      if (open) chunks(block,g)
      else for (let j = 0; j < n; j++) {
        byLine.delete(`${fileIndex}-old-${g.start+j}`)
        byLine.delete(`${fileIndex}-new-${g.end+j}`)
      }
    }
    paint()
    code.append(block)
  }
  for (const [i, hunk] of file.hunks.entries()) {
    gap(i)
    const head = link('', route(current.id, fileIndex, i), 'hunk')
    head.append(el('b', '', hunk.range || ''), el('span', '', hunk.label.trim()))
    head.title = hunk.originalRange ? `Original range: ${hunk.originalRange}` : `Hunk ${i+1} of ${file.hunks.length}`
    const block = el('div', 'block', head)
    block.id = `h${fileIndex}-${i}`
    code.append(block)
    chunks(block, hunk)
  }
  gap(file.hunks.length)
  body.append(code)
  return body
}
function refreshView() {
  const top = main.scrollTop
  const lines = [...$('viewer').querySelectorAll('.chunk')]
  const index = lines.findIndex(chunk => chunk.getBoundingClientRect().bottom > document.querySelector('.toolbar').getBoundingClientRect().bottom)
  const offset = index < 0 ? 0 : lines[index].getBoundingClientRect().top
  renderCommit()
  const chunk = $('viewer').querySelectorAll('.chunk')[index]
  main.scrollTop = index > 0 ? chunk.getBoundingClientRect().top - offset : top
}
function cell(line, lang, side, col, index) {
  if (!line) return el('div', 'cell blank')
  const {sign, text, marks} = line
  const cell = el('div', 'cell ' + ({'+':'add', '-':'del', '\\':'note'}[sign] || 'context'))
  const edit = (side, number) => {
    const {id, path, subject, blob} = current
    editLine(cell.closest('.line'), {kind:'line',id,path,subject,blob,index,file:files[index].path,side,number,context:text})
  }
  function number(which, n) {
    const gutter = el(n ? 'button' : 'span', 'num', n ?? '')
    if (n) {
      gutter.id = `${index}-${which}-${n}`
      gutter.title = `Comment on ${which} line ${n}`
      gutter.setAttribute('aria-label',gutter.title)
      gutter.onclick = e => { e.stopPropagation(); edit(which,n) }
      cell.onclick = () => { if (getSelection().isCollapsed) edit(which,n) }
    }
    cell.append(gutter)
  }
  if (!current.script && (!side || !col)) number('old',line.old)
  if (!side || col) number('new',line.next)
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
let editor
function closeEditor() {
  editor?.remove()
  editor = null
  main.querySelector('.editing')?.classList.remove('editing')
}
function editLine(row, target) {
  closeEditor()
  const {side, number} = target
  row.classList.add('editing')
  const key = lineURL(target)
  const name = el('input','')
  name.placeholder = 'Public name'
  name.setAttribute('aria-label', name.placeholder)
  name.maxLength = 100
  name.value = $('author').value
  const body = el('textarea','')
  body.placeholder = 'Write a public line comment…'
  body.setAttribute('aria-label','Line comment')
  body.maxLength = 8000
  body.value = drafts.get(key) || ''
  const command = el('textarea','')
  command.readOnly = true
  command.spellcheck = false
  command.setAttribute('aria-label','Line comment Bash command')
  const feedback = el('div','feedback')
  feedback.setAttribute('role','status')
  const clipboard = button('copy','Copy Bash command', () => copy(command,feedback),'Copy Bash command')
  const preview = button('chat','Preview Bash command', () => {
    try {
      command.value = commentCommand({revision, created:new Date().toISOString(), author:name.value, body:body.value, target}, crypto.randomUUID())
      clipboard.hidden = command.hidden = false
      preview.hidden = true
      feedback.textContent = 'Run in opal-integration. Commits this public comment locally.'
      clipboard.scrollIntoView({block:'nearest'})
    } catch (e) { feedback.textContent = e.message }
  }, 'Preview Bash command')
  preview.className = clipboard.className = 'primary'
  clipboard.hidden = command.hidden = true
  name.oninput = body.oninput = () => {
    $('author').value = name.value
    drafts.set(key, body.value)
    clipboard.hidden = command.hidden = true
    preview.hidden = false
    feedback.textContent = ''
  }
  const here = link(`${side} line ${number}`, key, 'source')
  here.append(icon('link'))
  editor = el('div','inline editor',el('div','row',icon('chat'),here,el('span','grow'),button('close','Close editor',closeEditor)),
    name, body, preview, command, feedback, clipboard)
  row.after(editor)
  body.focus({preventScroll:true})
  if (editor.getBoundingClientRect().bottom > innerHeight) row.scrollIntoView({block:'center'})
}
function card(c, inline = false) {
  const {kind, path, id, subject} = c.target
  const node = el('article', '')
  const title = id ? `${id} · ${subject}` : path
  if (c.reason) {
    node.append(el('strong', 'minus', c.reason), el('div', 'context-title', title))
    for (const p of c.candidates || []) node.append(link(`Same content at ${p.id} ↗`, route(p.id), 'source'))
  } else if (!inline && !target) {
    if (id) node.append(link(title, route(id), 'source'))
    else node.append(button('folder', path, () => discuss('Directory', path), path))
  }
  if (kind === 'line') {
    const t = c.target
    const text = `${inline ? '' : t.file + ' · '}${t.side} line ${t.number}`
    if (c.reason) node.append(el('div','was',text),el('code','was',t.context))
    else node.append(link(text,lineURL(t),'source'))
  }
  const original = link(`Original · ${c.revision.slice(0, 9)}`,
    `${repo}/${id ? 'blob' : 'tree'}/${c.revision}/${path}`, 'source')
  original.title = path
  node.append(el('div', 'byline', el('strong', '', c.author), new Date(c.created).toLocaleString()),
    el('div', 'comment-body', c.body),
    el('div', 'row', original, link('JSON ↗', `${repo}/blob/${revision}/${c.file}`, 'source')))
  if (id && (c.reason || threads.patches.get(id).path !== path)) node.append(el('div', 'was', path))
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
    const choose = button('folder','Comment directory',() => folders(directory, path => discuss(scope,path)), directory)
    choose.className = 'directory-choice'
    choose.append(badge(directory),icon('down'))
    thread.append(choose)
  } else if (scope === 'Patch') {
    const {id, path, blob, subject} = patch
    target = {kind:'patch', id, path, blob, subject}
    thread.append(el('div', 'context-title', el('b', 'id', id), '  ', subject))
  } else if (scope === 'Outdated') {
    thread.append(el('p', '', 'Missing directories and patches with changed IDs or content. Review the original before commenting again.'))
  }
  $('compose').hidden = !target
  $('body').value = drafts.get(target?.path) || ''
  thread.append(...lists[scope].map(c => card(c)))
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
    const {moves, command} = plan(entries.filter(p => selected.has(p.path)), $('target').value)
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
  $('pick-move').onclick = () => folders(prefix + $('target').value, path => {
    $('target').value = path.slice(prefix.length)
    preview()
  }, prefix, true)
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
  if (document.querySelector('dialog[open]') || e.ctrlKey || e.altKey || e.metaKey) return
  if (e.key === 'Escape' && editor) { closeEditor(); return }
  if (e.target.matches('input,textarea')) return
  if (e.key === '[' || e.key === ']') $(e.key === '[' ? 'previous' : 'next')?.click()
  if (e.key === '/') {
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
