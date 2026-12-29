import { TITHI, MARATHI_MONTHS } from './tithi-data.js'

const MARATHI = ['Chaitra', 'Vaishakh', 'Jyeshtha', 'Ashadh', 'Shravan', 'Bhadrapad', 'Ashwin', 'Kartik', 'Margashirsha', 'Paush', 'Magh', 'Phalgun']
const monthStarts = MARATHI_MONTHS.split(' ').map((x) => ({ d: `${x.slice(0, 4)}-${x.slice(4, 6)}-${x.slice(6, 8)}`, name: (x.endsWith('+') ? 'Adhik ' : '') + MARATHI[parseInt(x.slice(9)) - 1] }))

export function tithiOn(date) {
  const letter = TITHI[date.slice(0, 4)]?.[Math.round((Date.parse(date) - Date.parse(date.slice(0, 4))) / 864e5)]
  if (!letter) return null // outside 2000 to 2100
  const code = letter.charCodeAt(0), n = code > 90 ? code - 70 : code - 64
  const count = n > 15 ? n - 15 : n, paksha = n > 15 ? 'Krushna' : 'Shukla', full = { 15: 'Purnima', 30: 'Amavasya' }[n]
  const month = monthStarts.findLast((x) => x.d <= date)
  return { n, count, paksha, full, text: full || `${paksha} ${count}`, month: month.name, first: month.d === date }
}
