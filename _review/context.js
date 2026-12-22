import {createHash} from 'node:crypto'
import {execFileSync} from 'node:child_process'

export function blob(text) {
  return createHash('sha1').update(`blob ${Buffer.byteLength(text)}\0`).update(text).digest('hex')
}

// Each gap is unchanged text between two hunks, or at a file boundary.
// Check both coordinate systems, including zero-length insertion ranges.
export function reconstruct(before, file) {
  if (before == null) return
  const lines = before.match(/[^\n]*\n|[^\n]+$/g) || []
  const gaps = [], output = [], positions = []
  let at = 0
  function gap(end) {
    const text = lines.slice(at, end)
    gaps.push({start:at + 1, end:output.length + 1, lines:text.map(s => ' ' + s.replace(/\n$/, ''))})
    for (const line of text) output.push(line)
    at = end
  }
  for (const hunk of file.hunks) {
    const old = hunk.lines.filter(l => /^[- ]/.test(l)).map(l => l.slice(1))
    const fresh = hunk.lines.some(l => /^[+ ]/.test(l))
    let pos = hunk.start - Number(!!old.length)
    const matches = i => i >= at && old.every((text, j) => lines[i + j]?.replace(/\n$/, '') === text)
    if (!matches(pos)) {
      const candidates = []
      for (let i = at; i < lines.length; i++) if (matches(i)) candidates.push(i)
      if (candidates.length !== 1) return
      pos = candidates[0]
    }
    if (pos < at || pos > lines.length) return
    gap(pos)
    positions.push([pos + Number(!!old.length), output.length + Number(fresh)])
    for (const [i, line] of hunk.lines.entries()) {
      if (line.startsWith('\\')) continue
      const text = line.slice(1) + (hunk.lines[i + 1]?.startsWith('\\') ? '' : '\n')
      if (line[0] !== '+' && lines[at++] !== text) return
      if (line[0] !== '-') output.push(text)
    }
  }
  gap(lines.length)
  file.hunks.forEach((h, i) => {
    const [start, end] = positions[i]
    if (h.start === start && h.end === end) return
    h.originalRange = h.range
    h.range = h.range.replace(/-\d+/, `-${start}`).replace(/\+\d+/, `+${end}`)
    Object.assign(h, {start, end})
  })
  return {after:output.join(''), gaps}
}

export function history() {
  const tree = new Map(), vendors = new Map(), imports = new Map()
  const data = execFileSync('python3', ['sources.py'], {maxBuffer:128 * 1024 ** 2, encoding:'utf8'})
  for (const record of data.trimEnd().split('\n')) {
    const [key, text] = JSON.parse(record)
    if (key === null) vendors.set(blob(text), text)
    else if (key.includes(':') || /^[a-f0-9]{64}$|^seedrandom$/.test(key)) imports.set(key, text)
    else tree.set(key, text)
  }
  let verified = 0, missing = 0, expandable = 0
  function patch(entry, files, source) {
    if (entry.script) {
      for (const [digest, path] of [
        ['19f4e0df27775fbac8dde8c6dca8e05b5f1aa2183b6973f8b07f51f0c8918fb6', 'stdlib/js-yaml-3-6-1.js'],
        ['57e7d649edc275baa846f749b31001ba11ac644b6ce70a44845972196409fd9c', 'lib/opal/parser/prism-2.1.0-LICENSE.md']
      ]) if (source.includes(digest)) tree.set(path, imports.get(digest))
      for (const [digest, prefix] of [
        ['9f47622ad4eaa29762b1fd6db4c243f20f4d7ec04569de108cdca6f72fc8fe55', 'irb:'],
        ['0b12a0cd46aeaf0115d49f92edac944bed80b4d663fd808e81df89c9ef0ef6ea', 'gem:']
      ]) if (source.includes(digest)) {
        for (const [key, text] of imports) {
          if (!key.startsWith(prefix)) continue
          const path = key.slice(prefix.length)
          if (prefix === 'irb:' || source.includes('/lib/' + path.slice(7))) tree.set(path, text)
        }
      }
      const wrapper = 'opal/corelib/random/seedrandom.js.rb'
      if (source.includes('f217e14961edb2a61f23b3eaee7477578021f0db15f69941a866e9f55e518544') &&
          blob(tree.get(wrapper) || '') === 'd9ca13c0dd1888b3e62789ea49dbcee9dc519748') {
        const lines = tree.get(wrapper).split('\n')
        lines.splice(7, 11, imports.get('seedrandom').replace(/^(?=.)/gm, '    ').replace(/\n$/, ''))
        tree.set(wrapper, lines.join('\n'))
      }
      return
    }
    // Copies and renames read the tree *before* any change in this patch.
    const changes = new Map(), removed = new Set()
    for (const file of files) {
      const from = file.before || file.path
      if (file.status === 'Deleted' || file.status === 'Renamed') removed.add(from)
      const added = file.status === 'Added'
      let before = added ? '' : changes.has(from) && !file.before ? changes.get(from) : tree.get(from)
      // Hand-edited patches often retain stale index headers. Replay from
      // source, requiring the actual preimage lines at both coordinates.
      if (!added && vendors.has(file.pre)) {
        before = vendors.get(file.pre)
      }
      // Entire deletions and gitlink records already contain every line.
      if (file.status === 'Deleted' || file.hunks[0]?.lines.some(l => /^[+-]Subproject commit [a-f0-9]{40}$/.test(l))) continue
      const result = file.binary || file.invalidEncoding && !added ? null : reconstruct(before, file)
      if (!result) {
        if (file.hunks.length) {
          file.unavailable = true
          missing++
          console.warn(`Unverified context: ${entry.id} ${file.path}`)
        }
        changes.set(file.path, undefined)
        continue
      }
      if (file.hunks.length && !file.invalidEncoding) {
        verified++
        file.preimage = blob(before)
        file.postimage = blob(result.after)
        if (result.gaps.some(g => g.lines.length)) {
          file.gaps = result.gaps
          expandable++
        }
      }
      if (file.status !== 'Deleted') changes.set(file.path, file.invalidEncoding ? undefined : result.after)
    }
    if (!entry.path.startsWith('patches/FOLLOWUP/')) {
      for (const path of removed) tree.delete(path)
      for (const [path, text] of changes) tree.set(path, text)
    }
  }
  return {patch, summary:() => ({verified, missing, expandable})}
}
