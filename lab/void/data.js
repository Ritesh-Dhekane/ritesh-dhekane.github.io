// Stored and imported data is untrusted: everything goes through here before it is rendered.
// Saved format since v1: void.items = [{u, i}], notes under "void.note:<id>".
export function safeUrl(u) {
  return typeof u === 'string' && u.length <= 2000 && /^(https?:|tel:|sms:|mailto:|note:|whatsapp:|upi:|geo:)[^\s"'<>]*$/i.test(u)
}

export function cleanItems(raw, icons) {
  if (!Array.isArray(raw)) return null
  return raw.slice(0, 200).filter((it) => it && safeUrl(it.u)).map((it) => ({ u: it.u, i: icons.includes(it.i) ? it.i : 'globe' }))
}

export function parseBackup(text, icons) {
  try {
    const data = JSON.parse(text)
    if (data?.app !== 'void') return null
    const items = cleanItems(data.items, icons)
    if (!items) return null
    const notes = Object.fromEntries(Object.entries(data.notes ?? {}).filter(([k, v]) => /^note:\w+$/.test(k) && typeof v === 'string'))
    return { items, notes }
  } catch {
    return null
  }
}
