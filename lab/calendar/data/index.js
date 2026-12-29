import { MOVING, FASTS } from './festivals.js'

// Same date every year. hol = public holiday in Maharashtra. The moving festivals are in festivals.js.
const FIXED = [
  { on: '01-01', n: "New Year's Day" },
  { on: '01-26', n: 'Republic Day', hol: true },
  { on: '02-19', n: 'Shivaji Maharaj Jayanti', hol: true },
  { on: '04-14', n: 'Ambedkar Jayanti', hol: true },
  { on: '05-01', n: 'Maharashtra Day', hol: true },
  { on: '08-15', n: 'Independence Day', hol: true },
  { on: '10-02', n: 'Gandhi Jayanti', hol: true },
  { on: '12-25', n: 'Christmas', hol: true },
]

const inYear = (list, year) => list.flatMap(({ d, ...x }) => d.split(' ').filter((t) => t.startsWith(year)).map((t) => ({ ...x, d: `${t.slice(0, 4)}-${t.slice(4, 6)}-${t.slice(6)}` })))

export function festivalsOf(year) {
  return [...FIXED.map(({ on, ...x }) => ({ ...x, d: `${year}-${on}` })), ...inYear(MOVING, year)].sort((a, b) => a.d.localeCompare(b.d))
}

export function fastsOf(year) {
  return inYear(FASTS, year).sort((a, b) => a.d.localeCompare(b.d))
}

export const festivalsOn = (date) => festivalsOf(date.slice(0, 4)).filter((x) => x.d === date)
export const fastsOn = (date) => fastsOf(date.slice(0, 4)).filter((x) => x.d === date)
