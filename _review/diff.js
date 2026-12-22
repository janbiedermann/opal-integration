import {diffWordsWithSpace} from 'diff'
import {createLowlight} from 'lowlight'
import ruby from 'highlight.js/lib/languages/ruby'
import javascript from 'highlight.js/lib/languages/javascript'
import typescript from 'highlight.js/lib/languages/typescript'
import bash from 'highlight.js/lib/languages/bash'
import yaml from 'highlight.js/lib/languages/yaml'
import json from 'highlight.js/lib/languages/json'
import markdown from 'highlight.js/lib/languages/markdown'

const syntax = createLowlight({ruby, javascript, typescript, bash, yaml, json, markdown})
export function language(path) {
  if (/\.(rb|ru|rake|gemspec)$|(^|\/)(Rakefile|Gemfile)$/.test(path)) return 'ruby'
  if (/\.[cm]?js$/.test(path)) return 'javascript'
  return ({__proto__:null, ts:'typescript', sh:'bash', yaml:'yaml', yml:'yaml', md:'markdown', json:'json'})[path.split('.').pop()]
}

// Keep offsets in the original text so word marks can cross syntax boundaries.
export function tokens(text, lang) {
  const result = []
  function walk(node, scope = '') {
    if (node.type === 'text') result.push([node.value, scope])
    else for (const child of node.children) walk(child, node.properties?.className?.join(' ') || scope)
  }
  if (lang && text && text.length <= 1200) walk(syntax.highlight(lang, text))
  else result.push([text, ''])
  return result
}

function changes(left, right) {
  if (left.text.length + right.text.length > 2000) return
  const parts = diffWordsWithSpace(left.text, right.text, {maxEditLength: 100})
  if (!parts) return
  let a = 0, b = 0
  for (const {value, added, removed} of parts) {
    if (added) right.marks.push([b, b + value.length])
    if (removed) left.marks.push([a, a + value.length])
    if (!added) a += value.length
    if (!removed) b += value.length
  }
}

// Prefer similar lines when a replacement block also inserts or drops lines.
// Bound the alignment work for large generated files and whole-file rewrites.
function align(left, right) {
  const pairs = []
  const n = left.length, m = right.length
  if (n * m > 2500 || !n || !m) {
    for (let k = 0; k < Math.max(n, m); k++) pairs.push([left[k], right[k]])
    return pairs
  }
  const words = line => new Set(line.text.slice(0, 500).match(/[\w$]+|[^\s]/g))
  const a = left.map(words), b = right.map(words)
  const dp = Array.from({length: n + 1}, () => new Float64Array(m + 1))
  for (let i = n - 1; i >= 0; i--) {
    for (let j = m - 1; j >= 0; j--) {
      const score = [...a[i]].filter(t => b[j].has(t)).length * 2 / (a[i].size + b[j].size || 1)
      dp[i][j] = Math.max(dp[i+1][j], dp[i][j+1], dp[i+1][j+1] + score + 0.01)
    }
  }
  let i = 0, j = 0
  while (i < n || j < m) {
    if (j === m || (i < n && dp[i][j] === dp[i+1][j])) pairs.push([left[i++], null])
    else if (i === n || dp[i][j] === dp[i][j+1]) pairs.push([null, right[j++]])
    else pairs.push([left[i++], right[j++]])
  }
  return pairs
}

export function rows(hunk, split) {
  let a = hunk.start, b = hunk.end
  const out = [], left = [], right = []
  function flush() {
    const pairs = align(left, right)
    for (const [l, r] of pairs) if (l && r) changes(l, r)
    if (split) out.push(...pairs)
    else for (const line of [...left, ...right]) out.push([line])
    left.length = right.length = 0
  }
  for (const raw of hunk.lines) {
    const sign = raw[0]
    const line = {sign, text: raw.slice(1), marks: []}
    if (sign !== '+' && sign !== '\\') line.old = a++
    if (sign !== '-' && sign !== '\\') line.next = b++
    if (sign === '-') left.push(line)
    else if (sign === '+') right.push(line)
    else {
      if (left.length || right.length) flush()
      out.push(split ? [line, line] : [line])
    }
  }
  flush()
  return out
}
